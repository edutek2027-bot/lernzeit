import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Reads text aloud with the device's built-in (offline) text-to-speech.
///
/// Failures are swallowed: missing voices must never break a learning round.
class SpeechService {
  SpeechService([this._tts]);

  FlutterTts? _tts;

  /// Speech rate for young learners (flutter_tts scale, 0.5 ≈ normal).
  static const childRate = 0.45;

  FlutterTts get _engine => _tts ??= FlutterTts();

  /// Starts speaking and returns immediately.
  Future<void> speak(String text, {required String language, double rate = childRate}) async {
    try {
      final tts = _engine;
      await tts.awaitSpeakCompletion(false);
      await tts.stop();
      await tts.setLanguage(language);
      await tts.setSpeechRate(rate);
      await tts.speak(text);
    } catch (e) {
      debugPrint('TTS unavailable: $e');
    }
  }

  /// Speaks [text] and completes when the utterance has finished (or was
  /// stopped). Used by the story reader to go sentence by sentence.
  Future<void> speakAndWait(
    String text, {
    required String language,
    double rate = childRate,
  }) async {
    try {
      final tts = _engine;
      await tts.setLanguage(language);
      await tts.setSpeechRate(rate);
      await tts.awaitSpeakCompletion(true);
      // Some engines never report the end of an utterance (e.g. no voice
      // installed). Never let a story get stuck on one sentence.
      final words = text.split(RegExp(r'\s+')).length;
      final limit = Duration(milliseconds: 4000 + (words * 1200 / (rate / childRate)).round());
      await tts.speak(text).timeout(limit, onTimeout: () => tts.stop());
    } catch (e) {
      debugPrint('TTS unavailable: $e');
      // Without a voice, wait roughly as long as reading would take so the
      // highlighted text still moves at a readable pace.
      final words = text.split(RegExp(r'\s+')).length;
      await Future<void>.delayed(
        Duration(milliseconds: (words * 400 / (rate / childRate)).round()),
      );
    }
  }

  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}

/// A silent implementation for tests.
///
/// [speakAndWait] completes immediately unless [holdUtterances] is true; then
/// each utterance waits until [finishCurrent] or [stop] is called.
class SilentSpeechService extends SpeechService {
  SilentSpeechService({this.holdUtterances = false});

  final bool holdUtterances;
  final spoken = <String>[];
  final rates = <double>[];
  Completer<void>? _current;
  int stops = 0;

  @override
  Future<void> speak(String text, {required String language, double rate = 0}) async {
    spoken.add(text);
  }

  @override
  Future<void> speakAndWait(String text, {required String language, double rate = 0}) async {
    spoken.add(text);
    rates.add(rate);
    if (!holdUtterances) return;
    final done = _current = Completer<void>();
    await done.future;
  }

  /// Whether an utterance is currently waiting to finish.
  bool get speaking => _current != null;

  /// Finishes the utterance currently being "spoken".
  Future<void> finishCurrent() async {
    final current = _current;
    if (current == null) return;
    _current = null;
    current.complete();
    // Let the reader react before the test continues.
    await Future<void>.delayed(Duration.zero);
  }

  @override
  Future<void> stop() async {
    stops++;
    await finishCurrent();
  }
}
