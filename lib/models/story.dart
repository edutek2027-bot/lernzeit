import 'package:material_ui/material_ui.dart';

import 'profile.dart';

/// Thrown when content JSON (stories, word packs; bundled or downloaded) is invalid.
class ContentFormatException implements Exception {
  ContentFormatException(this.message);
  final String message;
  @override
  String toString() => 'ContentFormatException: $message';
}

/// Languages stories can be written in. German comes first: it is the main
/// learning language of Lernzeit.
const storyLanguages = ['de', 'tr', 'en'];

/// One sentence (or short line) of a story. With a recorded audio file,
/// [startMs]/[endMs] mark where it is spoken so the text can follow along.
@immutable
class StorySegment {
  const StorySegment({required this.text, this.startMs, this.endMs, this.newParagraph = false});

  final String text;
  final int? startMs;
  final int? endMs;
  final bool newParagraph;

  int get wordCount => text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  Map<String, Object?> toJson() => {
    'text': text,
    if (startMs != null) 'startMs': startMs,
    if (endMs != null) 'endMs': endMs,
    if (newParagraph) 'newParagraph': true,
  };

  factory StorySegment.fromJson(Object? json) {
    if (json is! Map) throw ContentFormatException('segment must be an object');
    final text = json['text'];
    if (text is! String || text.trim().isEmpty) {
      throw ContentFormatException('segment text missing');
    }
    int? ms(Object? v) => v is int && v >= 0 ? v : null;
    return StorySegment(
      text: text.trim(),
      startMs: ms(json['startMs']),
      endMs: ms(json['endMs']),
      newParagraph: json['newParagraph'] == true,
    );
  }
}

/// A story in the audio library.
///
/// Stories without [audioUrl] are read aloud with the device's built-in
/// text-to-speech, so they always work offline. When the founder publishes a
/// recorded audio file, the player uses it (and it can be downloaded).
@immutable
class Story {
  const Story({
    required this.id,
    required this.version,
    required this.language,
    required this.levels,
    required this.minAge,
    required this.maxAge,
    required this.title,
    required this.coverEmoji,
    required this.coverColor,
    required this.segments,
    this.coverUrl,
    this.audioUrl,
    this.durationMs,
    this.category,
    this.source = StorySource.bundled,
  });

  /// Category of the Religious Education subject's prophet stories.
  static const prophetsCategory = 'prophets';

  static const maxSegments = 400;
  static const maxTextLength = 600;

  final String id;
  final int version;

  /// Language the story is written (and read) in: "de", "tr" or "en".
  final String language;
  final List<AgeLevel> levels;
  final int minAge;
  final int maxAge;
  final String title;
  final String coverEmoji;
  final Color coverColor;
  final String? coverUrl;
  final String? audioUrl;
  final int? durationMs;
  final List<StorySegment> segments;

  /// Where the story belongs. Null: the general story library. Other values
  /// put it in a subject area, e.g. [prophetsCategory] in Religious Education.
  final String? category;
  final StorySource source;

  bool get hasAudioFile => audioUrl != null;

  /// Every segment carries timestamps, so text can follow a recording.
  bool get hasTimings => segments.every((s) => s.startMs != null);

  int get wordCount => segments.fold(0, (sum, s) => sum + s.wordCount);

  /// Duration of the recording, or an estimate for text-to-speech reading
  /// (about 2.2 words per second for children, plus short pauses).
  Duration get estimatedDuration {
    if (durationMs != null) return Duration(milliseconds: durationMs!);
    return Duration(milliseconds: wordCount * 450 + segments.length * 350);
  }

  Story copyWith({StorySource? source}) => Story(
    id: id,
    version: version,
    language: language,
    levels: levels,
    minAge: minAge,
    maxAge: maxAge,
    title: title,
    coverEmoji: coverEmoji,
    coverColor: coverColor,
    coverUrl: coverUrl,
    audioUrl: audioUrl,
    durationMs: durationMs,
    segments: segments,
    category: category,
    source: source ?? this.source,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'version': version,
    'language': language,
    'levels': [for (final l in levels) l.name],
    'minAge': minAge,
    'maxAge': maxAge,
    'title': title,
    'cover': {'emoji': coverEmoji, 'color': _hex(coverColor)},
    'coverUrl': coverUrl,
    'audioUrl': audioUrl,
    'durationMs': durationMs,
    'segments': [for (final s in segments) s.toJson()],
    if (category != null) 'category': category,
  };

  /// Parses and validates story JSON. Anything that could break the UI
  /// (missing text, unknown language, huge payloads, non-HTTPS media) is
  /// rejected with a [ContentFormatException].
  factory Story.fromJson(Object? json, {StorySource source = StorySource.bundled}) {
    if (json is! Map) throw ContentFormatException('story must be an object');
    String str(String key, {int max = 120}) {
      final v = json[key];
      if (v is! String || v.trim().isEmpty || v.length > max) {
        throw ContentFormatException('"$key" must be a non-empty string');
      }
      return v.trim();
    }

    int integer(String key, int fallback) => json[key] is int ? json[key] as int : fallback;

    final id = str('id', max: 80);
    if (!RegExp(r'^[a-z0-9-]+$').hasMatch(id)) {
      throw ContentFormatException('id "$id" may only use a-z, 0-9 and -');
    }
    final language = str('language', max: 5);
    if (!storyLanguages.contains(language)) {
      throw ContentFormatException('unsupported language "$language"');
    }
    final rawSegments = json['segments'];
    if (rawSegments is! List || rawSegments.isEmpty || rawSegments.length > maxSegments) {
      throw ContentFormatException('segments must be a non-empty list');
    }
    final segments = [for (final s in rawSegments) StorySegment.fromJson(s)];
    if (segments.any((s) => s.text.length > maxTextLength)) {
      throw ContentFormatException('segment text too long');
    }
    final levels = [
      for (final l in (json['levels'] is List ? json['levels'] as List : const ['primary']))
        ...AgeLevel.values.where((v) => v.name == l),
    ];
    final cover = json['cover'] is Map ? json['cover'] as Map : const {};
    final category = json['category'];
    if (category != null &&
        (category is! String || !RegExp(r'^[a-z0-9_-]{1,40}$').hasMatch(category))) {
      throw ContentFormatException('invalid category "$category"');
    }
    return Story(
      id: id,
      version: integer('version', 1),
      language: language,
      levels: levels.isEmpty ? const [AgeLevel.primary] : levels,
      minAge: integer('minAge', 6),
      maxAge: integer('maxAge', 10),
      title: str('title'),
      coverEmoji: cover['emoji'] is String ? cover['emoji'] as String : '📖',
      coverColor: _parseColor(cover['color']) ?? const Color(0xFF5B5BD6),
      coverUrl: _httpsUrl(json['coverUrl']),
      audioUrl: _httpsUrl(json['audioUrl']),
      durationMs: json['durationMs'] is int ? json['durationMs'] as int : null,
      segments: segments,
      category: category as String?,
      source: source,
    );
  }

  static String? _httpsUrl(Object? v) {
    if (v is! String || v.isEmpty) return null;
    final uri = Uri.tryParse(v);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw ContentFormatException('media URLs must use https: $v');
    }
    return v;
  }

  static Color? _parseColor(Object? v) {
    if (v is! String) return null;
    final m = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(v);
    return m == null ? null : Color(0xFF000000 | int.parse(m.group(1)!, radix: 16));
  }

  static String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// Where a story came from.
enum StorySource {
  /// Shipped inside the app (assets/content).
  bundled,

  /// Published later by the founder and synced from the content server.
  remote,
}
