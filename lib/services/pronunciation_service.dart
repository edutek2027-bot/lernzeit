import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/word_pack.dart';
import 'media_cache.dart';
import 'speech_service.dart';

/// Pronounces a word: a recorded file when the founder published one (from
/// the device if downloaded), otherwise the device's text-to-speech, which
/// works offline.
class PronunciationService {
  PronunciationService({required this._speech, required this._media});

  static const _ttsLanguage = {'de': 'de-DE', 'tr': 'tr-TR', 'en': 'en-US'};

  final SpeechService _speech;
  final MediaCache _media;
  AudioPlayer? _player;

  Future<void> say(WordCard word, String language) async {
    final url = word.audioUrls[language];
    if (url != null) {
      try {
        final player = _player ??= AudioPlayer();
        final local = await _media.localPath(url);
        if (local != null) {
          await player.setFilePath(local);
        } else {
          await player.setUrl(url);
        }
        await player.play();
        return;
      } catch (e) {
        debugPrint('Recorded pronunciation unavailable, using device voice: $e');
      }
    }
    await _speech.speak(word.inLanguage(language), language: _ttsLanguage[language] ?? 'en-US');
  }

  Future<void> stop() async {
    await _speech.stop();
    try {
      await _player?.stop();
    } catch (_) {}
  }
}
