import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Reads the content that ships inside the app (assets/content), described
/// by assets/content/manifest.json – the same format the content server
/// publishes, so bundled and remote content share one parser.
class ContentBundle {
  ContentBundle({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const manifestPath = 'assets/content/manifest.json';
  static const root = 'assets/content/';

  final AssetBundle _bundle;
  Map<String, Object?>? _manifest;

  /// Loads and parses every entry listed under [section] ("stories",
  /// "wordPacks"). Invalid entries are skipped (and logged) so one broken
  /// file cannot break the app.
  Future<List<T>> load<T>(String section, T Function(Object? json) parse) async {
    final result = <T>[];
    try {
      // cache: false — the parsed result is cached by the repositories.
      final manifest = _manifest ??=
          jsonDecode(await _bundle.loadString(manifestPath, cache: false)) as Map<String, Object?>;
      for (final entry in (manifest[section] as List? ?? const [])) {
        final path = (entry as Map)['url'] as String;
        try {
          result.add(parse(jsonDecode(await _bundle.loadString('$root$path', cache: false))));
        } on Object catch (e) {
          debugPrint('Skipping invalid bundled content $path: $e');
        }
      }
    } on Object catch (e) {
      debugPrint('Bundled content manifest unavailable: $e');
    }
    return result;
  }
}
