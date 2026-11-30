import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/story.dart';
import 'media_cache.dart';
import 'speech_service.dart';

/// Playback speeds offered in the player.
const storySpeeds = [0.75, 1.0, 1.25];

/// Common interface of the two ways a story can be played:
/// [TtsStoryEngine] (device voice, sentence by sentence) and
/// [AudioFileStoryEngine] (recorded audio file).
///
/// Listeners are notified whenever any getter may have changed.
abstract class StoryEngine extends ChangeNotifier {
  StoryEngine(this.story);

  final Story story;

  bool get playing;
  bool get completed;
  Duration get position;
  Duration get duration;
  double get speed;

  /// Index of the sentence being read, for highlighting.
  int get segmentIndex;

  /// True when [position]/[duration] are estimates (device voice).
  bool get isEstimated;

  Future<void> play();
  Future<void> pause();
  Future<void> seekBy(Duration offset);
  Future<void> seekToSegment(int index);
  Future<void> setSpeed(double speed);

  Future<void> togglePlay() => playing ? pause() : play();
}

/// Reads a story with the device's text-to-speech, one sentence at a time.
///
/// Seeking by ±10 seconds jumps to the sentence at the estimated time; speed
/// changes restart the current sentence at the new rate.
class TtsStoryEngine extends StoryEngine {
  TtsStoryEngine(super.story, this._speech) : _segmentMs = _estimate(story);

  static const _ttsLanguage = {'de': 'de-DE', 'tr': 'tr-TR', 'en': 'en-US'};

  final SpeechService _speech;

  /// Estimated duration of each sentence at speed 1.0.
  final List<int> _segmentMs;

  int _index = 0;
  bool _playing = false;
  bool _completed = false;
  double _speed = 1.0;
  bool _disposed = false;

  /// Incremented on every pause/seek so a running reading loop stops.
  int _session = 0;

  static List<int> _estimate(Story story) => [
    for (final s in story.segments) s.wordCount * 450 + 350,
  ];

  @override
  bool get playing => _playing;
  @override
  bool get completed => _completed;
  @override
  double get speed => _speed;
  @override
  int get segmentIndex => _index;
  @override
  bool get isEstimated => true;

  @override
  Duration get duration =>
      Duration(milliseconds: (_segmentMs.fold(0, (a, b) => a + b) / _speed).round());

  @override
  Duration get position {
    if (_completed) return duration;
    final ms = _segmentMs.take(_index).fold(0, (a, b) => a + b);
    return Duration(milliseconds: (ms / _speed).round());
  }

  @override
  Future<void> play() async {
    if (_playing) return;
    if (_completed) {
      _completed = false;
      _index = 0;
    }
    _playing = true;
    _notify();
    unawaited(_readFrom(++_session));
  }

  Future<void> _readFrom(int session) async {
    final language = _ttsLanguage[story.language] ?? 'en-US';
    while (session == _session && _index < story.segments.length) {
      await _speech.speakAndWait(
        story.segments[_index].text,
        language: language,
        rate: SpeechService.childRate * _speed,
      );
      if (session != _session || _disposed) return;
      if (_index < story.segments.length - 1) {
        _index++;
        _notify();
      } else {
        _playing = false;
        _completed = true;
        _notify();
        return;
      }
    }
  }

  @override
  Future<void> pause() async {
    if (!_playing) return;
    _playing = false;
    _session++;
    _notify();
    await _speech.stop();
  }

  @override
  Future<void> seekBy(Duration offset) async {
    final targetMs = math.max(0, (position + offset).inMilliseconds) * _speed;
    var elapsed = 0;
    var index = _segmentMs.length - 1;
    for (var i = 0; i < _segmentMs.length; i++) {
      // Land on the sentence that is being read at the target time.
      if (elapsed + _segmentMs[i] > targetMs) {
        index = i;
        break;
      }
      elapsed += _segmentMs[i];
    }
    await seekToSegment(index);
  }

  @override
  Future<void> seekToSegment(int index) async {
    _index = index.clamp(0, story.segments.length - 1);
    _completed = false;
    if (_playing) {
      final session = ++_session;
      await _speech.stop();
      unawaited(_readFrom(session));
    }
    _notify();
  }

  @override
  Future<void> setSpeed(double speed) async {
    if (speed == _speed) return;
    _speed = speed;
    // Restart the current sentence so the new rate is heard immediately.
    await seekToSegment(_index);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _session++;
    _speech.stop();
    super.dispose();
  }
}

/// Plays a recorded story audio file (local download or HTTPS stream).
///
/// Text follows the audio using segment timestamps; without timestamps the
/// current sentence is estimated from word counts.
class AudioFileStoryEngine extends StoryEngine {
  AudioFileStoryEngine._(super.story, this._player);

  final AudioPlayer _player;
  final _subscriptions = <StreamSubscription<Object?>>[];

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _playing = false;
  bool _completed = false;
  int _index = 0;
  bool _disposed = false;

  /// Loads the audio from [localPath] if given, otherwise streams [Story.audioUrl].
  /// Throws if the source cannot be loaded (e.g. offline and not downloaded).
  static Future<AudioFileStoryEngine> load(
    Story story, {
    String? localPath,
    AudioPlayer? player,
  }) async {
    final p = player ?? AudioPlayer();
    final engine = AudioFileStoryEngine._(story, p);
    try {
      final d = localPath != null
          ? await p.setFilePath(localPath)
          : await p.setUrl(story.audioUrl!);
      engine._duration = d ?? story.estimatedDuration;
    } catch (_) {
      await p.dispose();
      rethrow;
    }
    engine._listen();
    return engine;
  }

  void _listen() {
    _subscriptions
      ..add(
        _player.positionStream.listen((pos) {
          _position = pos;
          _index = _segmentAt(pos);
          _notify();
        }),
      )
      ..add(
        _player.durationStream.listen((d) {
          if (d != null) {
            _duration = d;
            _notify();
          }
        }),
      )
      ..add(
        _player.playerStateStream.listen((state) {
          final done = state.processingState == ProcessingState.completed;
          _completed = done;
          _playing = state.playing && !done;
          if (done) _index = story.segments.length - 1;
          _notify();
        }),
      );
  }

  int _segmentAt(Duration pos) {
    final ms = pos.inMilliseconds;
    final segments = story.segments;
    if (story.hasTimings) {
      var index = 0;
      for (var i = 0; i < segments.length; i++) {
        if (segments[i].startMs! <= ms) index = i;
      }
      return index;
    }
    // No timestamps: assume reading speed is proportional to word count.
    final total = math.max(1, _duration.inMilliseconds);
    final words = story.wordCount;
    var seen = 0;
    for (var i = 0; i < segments.length; i++) {
      seen += segments[i].wordCount;
      if (seen / words * total > ms) return i;
    }
    return segments.length - 1;
  }

  @override
  bool get playing => _playing;
  @override
  bool get completed => _completed;
  @override
  Duration get position => _position;
  @override
  Duration get duration => _duration;
  @override
  double get speed => _player.speed;
  @override
  int get segmentIndex => _index;
  @override
  bool get isEstimated => false;

  @override
  Future<void> play() async {
    if (_completed) await _player.seek(Duration.zero);
    // play() completes only when playback pauses, so don't await it.
    _player.play().catchError((Object e) => debugPrint('Story audio failed: $e'));
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seekBy(Duration offset) {
    final target = _position + offset;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (target > _duration ? _duration : target);
    return _player.seek(clamped);
  }

  @override
  Future<void> seekToSegment(int index) {
    final i = index.clamp(0, story.segments.length - 1);
    final segment = story.segments[i];
    if (segment.startMs != null) return _player.seek(Duration(milliseconds: segment.startMs!));
    final wordsBefore = story.segments.take(i).fold(0, (a, s) => a + s.wordCount);
    return _player.seek(_duration * (wordsBefore / math.max(1, story.wordCount)));
  }

  @override
  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subscriptions) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}

/// Result of [StoryEngineFactory.create].
class StoryEngineResult {
  const StoryEngineResult(this.engine, {this.fellBackToVoice = false});

  final StoryEngine engine;

  /// The story has a recording, but it could not be loaded (offline and not
  /// downloaded), so the device voice reads it instead.
  final bool fellBackToVoice;
}

/// Chooses how to play a story. The order guarantees offline playback:
/// downloaded recording → streamed recording → device voice.
class StoryEngineFactory {
  StoryEngineFactory({required this.speech, required this.media});

  final SpeechService speech;
  final MediaCache media;

  Future<StoryEngineResult> create(Story story) async {
    final url = story.audioUrl;
    if (url == null) return StoryEngineResult(TtsStoryEngine(story, speech));
    try {
      final local = await media.localPath(url);
      final engine = await AudioFileStoryEngine.load(story, localPath: local);
      return StoryEngineResult(engine);
    } catch (e) {
      debugPrint('Story audio unavailable, using device voice: $e');
      return StoryEngineResult(TtsStoryEngine(story, speech), fellBackToVoice: true);
    }
  }
}

/// Test double that always uses the device-voice engine.
class VoiceOnlyStoryEngineFactory extends StoryEngineFactory {
  VoiceOnlyStoryEngineFactory({required super.speech, required super.media});

  @override
  Future<StoryEngineResult> create(Story story) async =>
      StoryEngineResult(TtsStoryEngine(story, speech));
}
