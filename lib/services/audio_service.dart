import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/sound_settings.dart';

/// Short feedback sounds (bundled, synthesised for Lernzeit).
enum SoundEffect {
  correct('assets/audio/correct.m4a'),
  tryAgain('assets/audio/try_again.m4a'),
  reward('assets/audio/reward.m4a');

  const SoundEffect(this.asset);
  final String asset;
}

/// Plays feedback sounds and the gentle background music, honouring the
/// child's [SoundSettings]. Music plays only where a screen asks for it
/// ([musicWanted]) and pauses while the app is in the background.
class AudioService {
  AudioService({required this._settings});

  static const musicAsset = 'assets/audio/music_loop.m4a';
  static const musicVolume = 0.3;

  final SoundSettings Function() _settings;
  final Map<SoundEffect, AudioPlayer> _effects = {};
  AudioPlayer? _music;
  bool _musicWanted = false;
  bool _suspended = false;

  Future<void> playEffect(SoundEffect effect) async {
    if (!_settings().effects) return;
    try {
      final player = _effects[effect] ??= AudioPlayer();
      if (player.audioSource == null) await player.setAsset(effect.asset);
      await player.seek(Duration.zero);
      await player.play();
    } catch (e) {
      debugPrint('Sound effect unavailable: $e');
    }
  }

  /// Screens that want background music (home) set this to true while visible.
  set musicWanted(bool value) {
    if (_musicWanted == value) return;
    _musicWanted = value;
    refresh();
  }

  bool get musicWanted => _musicWanted;

  /// App went to the background.
  void suspend() {
    _suspended = true;
    refresh();
  }

  /// App came back to the foreground.
  void resume() {
    _suspended = false;
    refresh();
  }

  /// Re-evaluates whether music should play (call after settings change).
  Future<void> refresh() async {
    final shouldPlay = _musicWanted && !_suspended && _settings().music;
    try {
      if (shouldPlay) {
        final player = _music ??= AudioPlayer();
        if (player.audioSource == null) {
          await player.setAsset(musicAsset);
          await player.setLoopMode(LoopMode.one);
          await player.setVolume(musicVolume);
        }
        if (!player.playing) {
          // play() completes when paused, so it is not awaited. Browsers
          // refuse to start audio before the first tap; [userInteracted]
          // retries then.
          player.play().catchError((Object e) => debugPrint('Music blocked: $e'));
        }
      } else {
        await _music?.pause();
      }
    } catch (e) {
      debugPrint('Music unavailable: $e');
    }
  }

  /// Called on every tap: starts music that the browser blocked earlier.
  void userInteracted() {
    final music = _music;
    if (_musicWanted && !_suspended && _settings().music && (music == null || !music.playing)) {
      refresh();
    }
  }

  Future<void> dispose() async {
    for (final p in _effects.values) {
      await p.dispose();
    }
    await _music?.dispose();
  }
}

/// Silent implementation for tests; records what would have played.
class SilentAudioService extends AudioService {
  SilentAudioService({required super.settings});

  final played = <SoundEffect>[];

  @override
  Future<void> playEffect(SoundEffect effect) async {
    if (_settings().effects) played.add(effect);
  }

  @override
  Future<void> refresh() async {}

  @override
  Future<void> dispose() async {}
}
