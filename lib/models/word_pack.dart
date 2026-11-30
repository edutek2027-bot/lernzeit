import 'package:material_ui/material_ui.dart';

import 'localized_text.dart';
import 'profile.dart';
import 'story.dart' show ContentFormatException, StorySource, storyLanguages;

/// Languages a child can learn words in (German first).
const wordLanguages = storyLanguages;

/// One word with a picture and its spelling in every language, so a pack can
/// be played to learn German, Turkish or English.
@immutable
class WordCard {
  const WordCard({
    required this.id,
    required this.text,
    this.emoji,
    this.imageUrl,
    this.audioUrls = const {},
  });

  final String id;

  /// Spelling per language. German nouns include their article.
  final LocalizedText text;

  /// Picture shown on the card (used when there is no [imageUrl]).
  final String? emoji;
  final String? imageUrl;

  /// Optional recorded pronunciation per language (https). Without it the
  /// device's text-to-speech pronounces the word.
  final Map<String, String> audioUrls;

  String inLanguage(String code) => text.resolve(code);

  Map<String, Object?> toJson() => {
    'id': id,
    'text': text.toJson(),
    if (emoji != null) 'emoji': emoji,
    if (imageUrl != null) 'imageUrl': imageUrl,
    if (audioUrls.isNotEmpty) 'audio': audioUrls,
  };

  factory WordCard.fromJson(Object? json) {
    if (json is! Map) throw ContentFormatException('word must be an object');
    final id = json['id'];
    if (id is! String || !RegExp(r'^[a-z0-9-]{1,80}$').hasMatch(id)) {
      throw ContentFormatException('invalid word id "$id"');
    }
    final text = LocalizedText.fromJson(json['text'], maxLength: 60);
    if (text == null) throw ContentFormatException('word $id needs text in tr, de and en');
    final emoji = json['emoji'] is String ? json['emoji'] as String : null;
    final imageUrl = _https(json['imageUrl']);
    if (emoji == null && imageUrl == null) {
      throw ContentFormatException('word $id needs an emoji or imageUrl');
    }
    final audio = <String, String>{};
    if (json['audio'] is Map) {
      (json['audio'] as Map).forEach((k, v) {
        final url = _https(v);
        if (k is String && wordLanguages.contains(k) && url != null) audio[k] = url;
      });
    }
    return WordCard(id: id, text: text, emoji: emoji, imageUrl: imageUrl, audioUrls: audio);
  }

  static String? _https(Object? v) {
    if (v is! String || v.isEmpty) return null;
    final uri = Uri.tryParse(v);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw ContentFormatException('media URLs must use https: $v');
    }
    return v;
  }
}

/// A themed set of words (animals, school things, verbs, everyday life …).
@immutable
class WordPack {
  const WordPack({
    required this.id,
    required this.version,
    required this.category,
    required this.title,
    required this.levels,
    required this.iconEmoji,
    required this.color,
    required this.words,
    this.source = StorySource.bundled,
  });

  /// A pack needs enough words for the largest board (8 pairs).
  static const minWords = 8;
  static const maxWords = 200;

  final String id;
  final int version;
  final String category;
  final LocalizedText title;
  final List<AgeLevel> levels;
  final String iconEmoji;
  final Color color;
  final List<WordCard> words;
  final StorySource source;

  Map<String, Object?> toJson() => {
    'id': id,
    'version': version,
    'category': category,
    'levels': [for (final l in levels) l.name],
    'title': title.toJson(),
    'icon': {
      'emoji': iconEmoji,
      'color': '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
    },
    'words': [for (final w in words) w.toJson()],
  };

  factory WordPack.fromJson(Object? json, {StorySource source = StorySource.bundled}) {
    if (json is! Map) throw ContentFormatException('word pack must be an object');
    final id = json['id'];
    if (id is! String || !RegExp(r'^[a-z0-9-]{1,80}$').hasMatch(id)) {
      throw ContentFormatException('invalid pack id "$id"');
    }
    final title = LocalizedText.fromJson(json['title'], maxLength: 60);
    if (title == null) throw ContentFormatException('pack $id needs a title in tr, de and en');
    final rawWords = json['words'];
    if (rawWords is! List || rawWords.length < minWords || rawWords.length > maxWords) {
      throw ContentFormatException('pack $id needs $minWords–$maxWords words');
    }
    final words = [for (final w in rawWords) WordCard.fromJson(w)];
    if (words.map((w) => w.id).toSet().length != words.length) {
      throw ContentFormatException('pack $id has duplicate word ids');
    }
    final icon = json['icon'] is Map ? json['icon'] as Map : const {};
    final colorMatch = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch('${icon['color']}');
    final levels = [
      for (final l in (json['levels'] is List ? json['levels'] as List : const ['primary']))
        ...AgeLevel.values.where((v) => v.name == l),
    ];
    return WordPack(
      id: id,
      version: json['version'] is int ? json['version'] as int : 1,
      category: json['category'] is String ? json['category'] as String : 'general',
      title: title,
      levels: levels.isEmpty ? const [AgeLevel.primary] : levels,
      iconEmoji: icon['emoji'] is String ? icon['emoji'] as String : '🃏',
      color: colorMatch == null
          ? const Color(0xFF5B5BD6)
          : Color(0xFF000000 | int.parse(colorMatch.group(1)!, radix: 16)),
      words: words,
      source: source,
    );
  }
}
