import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../models/profile.dart';
import '../models/story.dart';
import 'database.dart';

/// Provides the story library: stories bundled with the app plus stories the
/// founder published later (stored in SQLite by the content sync).
///
/// A remote story with the same id and a higher version replaces the bundled
/// one; a remote "deleted" marker hides it.
class StoryRepository {
  StoryRepository(this._database, {AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const bundledManifest = 'assets/content/manifest.json';
  static const bundledRoot = 'assets/content/';

  final AppDatabase _database;
  final AssetBundle _bundle;
  List<Story>? _bundledCache;

  Database get _db => _database.db;

  /// All visible stories, optionally filtered by language and school stage,
  /// sorted by minimum age and title.
  Future<List<Story>> stories({String? language, AgeLevel? level}) async {
    final byId = <String, Story>{for (final s in await _bundledStories()) s.id: s};

    final rows = await _db.query('stories');
    for (final row in rows) {
      final id = row['id'] as String;
      if (row['deleted'] == 1) {
        byId.remove(id);
        continue;
      }
      try {
        final story = Story.fromJson(jsonDecode(row['json'] as String), source: StorySource.remote);
        final existing = byId[id];
        if (existing == null || story.version >= existing.version) byId[id] = story;
      } on Object catch (e) {
        debugPrint('Skipping invalid stored story $id: $e');
      }
    }

    final list =
        byId.values
            .where((s) => language == null || s.language == language)
            .where((s) => level == null || s.levels.contains(level))
            .toList()
          ..sort((a, b) {
            final age = a.minAge.compareTo(b.minAge);
            return age != 0 ? age : a.title.compareTo(b.title);
          });
    return list;
  }

  Future<Story?> byId(String id) async {
    final all = await stories();
    return all.where((s) => s.id == id).firstOrNull;
  }

  /// Stores (or replaces) a story published by the founder. Used by the
  /// content sync inside its transaction.
  static Future<void> upsertRemote(DatabaseExecutor db, Story story, {DateTime? now}) {
    return db.insert('stories', {
      'id': story.id,
      'version': story.version,
      'language': story.language,
      'json': jsonEncode(story.toJson()),
      'source': StorySource.remote.name,
      'deleted': 0,
      'updated_at': (now ?? DateTime.now()).millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Hides a story (bundled or remote) that the founder removed.
  static Future<void> markRemoved(DatabaseExecutor db, String id, {DateTime? now}) {
    return db.insert('stories', {
      'id': id,
      'version': 0,
      'language': '',
      'json': '{}',
      'source': StorySource.remote.name,
      'deleted': 1,
      'updated_at': (now ?? DateTime.now()).millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Versions of all known stories (bundled and stored), for the sync to
  /// decide what to download.
  Future<Map<String, int>> knownVersions() async {
    final versions = {for (final s in await _bundledStories()) s.id: s.version};
    for (final row in await _db.query('stories', columns: ['id', 'version', 'deleted'])) {
      if (row['deleted'] == 1) continue;
      final id = row['id'] as String;
      final v = row['version'] as int;
      if (v > (versions[id] ?? 0)) versions[id] = v;
    }
    return versions;
  }

  Future<List<Story>> _bundledStories() async {
    final cached = _bundledCache;
    if (cached != null) return cached;
    final stories = <Story>[];
    try {
      final manifest = jsonDecode(await _bundle.loadString(bundledManifest, cache: false)) as Map;
      for (final entry in (manifest['stories'] as List? ?? const [])) {
        final path = (entry as Map)['url'] as String;
        try {
          final json = jsonDecode(await _bundle.loadString('$bundledRoot$path', cache: false));
          stories.add(Story.fromJson(json));
        } on Object catch (e) {
          debugPrint('Skipping invalid bundled story $path: $e');
        }
      }
    } on Object catch (e) {
      debugPrint('Bundled story manifest unavailable: $e');
    }
    return _bundledCache = stories;
  }
}
