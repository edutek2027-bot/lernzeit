// Checks the founder's published content in `content/` before it goes
// live. Run on its own with:  flutter test test/content_folder_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/core/config.dart';
import 'package:lernzeit/models/curriculum.dart';
import 'package:lernzeit/models/story.dart';
import 'package:lernzeit/models/word_pack.dart';

Map<String, dynamic> _read(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final manifest = _read('content/manifest.json');
  final bundled = _read('assets/content/manifest.json');

  Map<String, int> versions(Map m, String section) => {
    for (final e in (m[section] as List? ?? const [])) e['id'] as String: e['version'] as int,
  };

  test('manifest header', () {
    expect(manifest['schema'], isA<int>());
    expect(manifest['schema'], lessThanOrEqualTo(AppConfig.supportedContentSchema));
    expect(manifest['version'], isA<int>());
    expect(manifest['version'], greaterThanOrEqualTo(1));
  });

  (String, int) idVersion(String section, Object? json) => switch (section) {
    'stories' => (Story.fromJson(json).id, Story.fromJson(json).version),
    'wordPacks' => (WordPack.fromJson(json).id, WordPack.fromJson(json).version),
    'courses' => (Course.fromJson(json).id, Course.fromJson(json).version),
    _ => (WeekTopic.fromJson(json).id, WeekTopic.fromJson(json).version),
  };

  for (final section in ['stories', 'wordPacks', 'courses', 'weeks']) {
    test('$section: every entry exists, is valid and matches the manifest', () {
      final entries = manifest[section] as List? ?? const [];
      final ids = <String>{};
      for (final e in entries) {
        final file = File('content/${e['url']}');
        expect(file.existsSync(), isTrue, reason: '${e['url']} is missing');
        final (id, version) = idVersion(section, jsonDecode(file.readAsStringSync()));
        expect(id, e['id'], reason: 'id in ${e['url']}');
        expect(version, e['version'], reason: 'version in ${e['url']}');
        expect(ids.add(id), isTrue, reason: 'duplicate id $id');
        // Replacing something that ships with the app needs a higher version.
        final shipped = versions(bundled, section)[id];
        if (shipped != null) expect(version, greaterThan(shipped), reason: id);
      }
    });
  }

  test('weeks belong to a known course and link to existing stories and packs', () {
    final courseIds = {...versions(bundled, 'courses').keys, ...versions(manifest, 'courses').keys};
    final storyIds = {...versions(bundled, 'stories').keys, ...versions(manifest, 'stories').keys};
    final packIds = {
      ...versions(bundled, 'wordPacks').keys,
      ...versions(manifest, 'wordPacks').keys,
    };
    final weeksPerCourse = <String, Set<int>>{};
    for (final e in manifest['weeks'] as List? ?? const []) {
      final w = WeekTopic.fromJson(jsonDecode(File('content/${e['url']}').readAsStringSync()));
      expect(courseIds, contains(w.courseId), reason: w.id);
      expect(
        weeksPerCourse.putIfAbsent(w.courseId, () => {}).add(w.week),
        isTrue,
        reason: 'two topics for week ${w.week} in ${w.courseId}',
      );
      for (final m in w.materials) {
        if (m is StoryLink) expect(storyIds, contains(m.storyId), reason: '${w.id}/${m.id}');
        if (m is MemoryLink) expect(packIds, contains(m.packId), reason: '${w.id}/${m.id}');
      }
    }
  });

  // Editorial guidelines (see content/README.md): the religion material is
  // written for children in Austrian schools. No war or extremism vocabulary,
  // no politically charged topics, and no headscarf images or emojis.
  test('content follows the editorial guidelines', () {
    const banned = [
      'dschihad',
      'cihad',
      'jihad',
      'krieg',
      'savaş',
      'scharia',
      'şeriat',
      'terror',
      'extremis',
      'kerbela',
      'nahost',
      'ortadoğu',
      'waffe',
      'kopftuch',
      'başörtü',
      'hidschab',
      'hijab',
      'tesettür',
      '🧕',
    ];
    final files = [
      for (final dir in ['content', 'assets/content'])
        ...Directory(dir)
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.json')),
    ];
    expect(files, isNotEmpty);
    for (final f in files) {
      final text = f.readAsStringSync().toLowerCase();
      for (final word in banned) {
        expect(text.contains(word), isFalse, reason: '"$word" in ${f.path}');
      }
    }
  });
}
