import 'package:flutter/foundation.dart';

import 'story.dart' show ContentFormatException;

/// Curriculum text in one or more languages.
///
/// German is required: lessons in Austria are taught in German. Turkish and
/// English are optional helps; when a language is missing, German is shown.
@immutable
class LangText {
  const LangText(this.values) : assert(values.length > 0);

  /// Language code → text. Always contains 'de'.
  final Map<String, String> values;

  static const supported = ['de', 'tr', 'en'];
  static const fallback = 'de';

  String get de => values[fallback]!;

  /// Text in [language], or German if there is no translation.
  String resolve(String language) => values[language] ?? de;

  bool has(String language) => values.containsKey(language);

  Map<String, String> toJson() => Map.of(values);

  /// Parses `{"de": "…", "tr": "…"}`. A plain string is accepted as German.
  factory LangText.fromJson(Object? json, {required String field, int maxLength = 600}) {
    if (json is String) json = {'de': json};
    if (json is! Map) throw ContentFormatException('"$field" must be text');
    final values = <String, String>{};
    json.forEach((key, value) {
      if (key is String && supported.contains(key) && value is String) {
        final v = value.trim();
        if (v.isEmpty) return;
        if (v.length > maxLength) throw ContentFormatException('"$field" ($key) is too long');
        values[key] = v;
      }
    });
    if (!values.containsKey(fallback)) {
      throw ContentFormatException('"$field" needs a German ("de") text');
    }
    return LangText(values);
  }

  static LangText? optional(Object? json, {required String field, int maxLength = 600}) =>
      json == null ? null : LangText.fromJson(json, field: field, maxLength: maxLength);

  @override
  bool operator ==(Object other) => other is LangText && mapEquals(other.values, values);

  @override
  int get hashCode => Object.hashAll(values.entries.map((e) => Object.hash(e.key, e.value)));
}
