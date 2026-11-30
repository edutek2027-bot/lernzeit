import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Reads text aloud with the device's built-in (offline) text-to-speech.
///
/// Failures are swallowed: missing voices must never break a learning round.
class SpeechService {
  SpeechService([this._tts]);

  FlutterTts? _tts;

  Future<void> speak(String text, {required String language}) async {
    try {
      final tts = _tts ??= FlutterTts();
      await tts.stop();
      await tts.setLanguage(language);
      await tts.setSpeechRate(0.45); // slower for young learners
      await tts.speak(text);
    } catch (e) {
      debugPrint('TTS unavailable: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}

/// A silent implementation for tests.
class SilentSpeechService extends SpeechService {
  final spoken = <String>[];

  @override
  Future<void> speak(String text, {required String language}) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
}
