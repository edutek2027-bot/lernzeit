/// Text available in all supported languages (Turkish, German, English).
class LocalizedText {
  const LocalizedText({required this.tr, required this.de, required this.en});

  final String tr;
  final String de;
  final String en;

  /// The text in [languageCode]; English for unknown codes.
  String resolve(String languageCode) => switch (languageCode) {
    'tr' => tr,
    'de' => de,
    _ => en,
  };

  Iterable<String> get all => [tr, de, en];

  Map<String, String> toJson() => {'tr': tr, 'de': de, 'en': en};

  /// Parses `{"tr": …, "de": …, "en": …}`; returns null if any is missing.
  static LocalizedText? fromJson(Object? json, {int maxLength = 200}) {
    if (json is! Map) return null;
    String? read(String key) {
      final v = json[key];
      return v is String && v.trim().isNotEmpty && v.length <= maxLength ? v.trim() : null;
    }

    final tr = read('tr'), de = read('de'), en = read('en');
    if (tr == null || de == null || en == null) return null;
    return LocalizedText(tr: tr, de: de, en: en);
  }
}
