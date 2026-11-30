// Checks the founder's published content in `content/` before it goes
// live. Run on its own with:  flutter test test/content_folder_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/core/config.dart';
import 'package:lernzeit/models/story.dart';
import 'package:lernzeit/models/word_pack.dart';

void main() {
  final manifest = jsonDecode(File('content/manifest.json').readAsStringSync()) as Map;
  final bundled = jsonDecode(File('assets/content/manifest.json').readAsStringSync()) as Map;

  Map<String, int> versions(Map m, String section) => {
    for (final e in (m[section] as List? ?? const [])) e['id'] as String: e['version'] as int,
  };

  test('manifest header', () {
    expect(manifest['schema'], isA<int>());
    expect(manifest['schema'], lessThanOrEqualTo(AppConfig.supportedContentSchema));
    expect(manifest['version'], isA<int>());
    expect(manifest['version'], greaterThanOrEqualTo(1));
  });

  for (final (section, parse) in [
    ('stories', (Object? j) => (Story.fromJson(j).id, Story.fromJson(j).version)),
    ('wordPacks', (Object? j) => (WordPack.fromJson(j).id, WordPack.fromJson(j).version)),
  ]) {
    test('$section: every entry exists, is valid and matches the manifest', () {
      final entries = manifest[section] as List? ?? const [];
      final ids = <String>{};
      for (final e in entries) {
        final file = File('content/${e['url']}');
        expect(file.existsSync(), isTrue, reason: '${e['url']} is missing');
        final (id, version) = parse(jsonDecode(file.readAsStringSync()));
        expect(id, e['id'], reason: 'id in ${e['url']}');
        expect(version, e['version'], reason: 'version in ${e['url']}');
        expect(ids.add(id), isTrue, reason: 'duplicate id $id');
        // Replacing something that ships with the app needs a higher version.
        final shipped = versions(bundled, section)[id];
        if (shipped != null) expect(version, greaterThan(shipped), reason: id);
      }
    });
  }
}
