import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../models/story.dart' show StorySource;
import 'content_bundle.dart';
import 'database.dart';

/// Shared logic for versioned content (stories, word packs): items bundled
/// with the app plus items the founder published later, which the content
/// sync stores in SQLite.
///
/// A published item with the same id and a higher (or equal) version
/// replaces the bundled one; a "deleted" marker hides it.
abstract class ContentRepository<T> {
  ContentRepository(this.database, this.bundle, {required this.table, required this.section});

  final AppDatabase database;
  final ContentBundle bundle;

  /// SQLite table holding published items.
  final String table;

  /// Section of the content manifest ("stories", "wordPacks").
  final String section;

  List<T>? _bundledCache;

  T parse(Object? json, StorySource source);
  String idOf(T item);
  int versionOf(T item);
  Map<String, Object?> toJson(T item);

  /// Extra indexed columns for [table] besides the common ones.
  Map<String, Object?> extraColumns(T? item) => const {};

  Database get _db => database.db;

  /// All visible items (bundled merged with published), unsorted.
  Future<List<T>> allItems() async {
    final byId = <String, T>{for (final item in await bundled()) idOf(item): item};
    for (final row in await _db.query(table)) {
      final id = row['id'] as String;
      if (row['deleted'] == 1) {
        byId.remove(id);
        continue;
      }
      try {
        final item = parse(jsonDecode(row['json'] as String), StorySource.remote);
        final existing = byId[id];
        if (existing == null || versionOf(item) >= versionOf(existing)) byId[id] = item;
      } on Object catch (e) {
        debugPrint('Skipping invalid stored $table row $id: $e');
      }
    }
    return byId.values.toList();
  }

  Future<List<T>> bundled() async =>
      _bundledCache ??= await bundle.load(section, (json) => parse(json, StorySource.bundled));

  /// Stores (or replaces) a published item; used inside the sync transaction.
  Future<void> upsertRemote(DatabaseExecutor db, T item, {DateTime? now}) {
    return db.insert(table, {
      'id': idOf(item),
      'version': versionOf(item),
      'json': jsonEncode(toJson(item)),
      'source': StorySource.remote.name,
      'deleted': 0,
      'updated_at': (now ?? DateTime.now()).millisecondsSinceEpoch,
      ...extraColumns(item),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Hides an item (bundled or published) that the founder removed.
  Future<void> markRemoved(DatabaseExecutor db, String id, {DateTime? now}) {
    return db.insert(table, {
      'id': id,
      'version': 0,
      'json': '{}',
      'source': StorySource.remote.name,
      'deleted': 1,
      'updated_at': (now ?? DateTime.now()).millisecondsSinceEpoch,
      ...extraColumns(null),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Highest known version of each item, for the sync to decide what to fetch.
  Future<Map<String, int>> knownVersions() async {
    final versions = {for (final item in await bundled()) idOf(item): versionOf(item)};
    for (final row in await _db.query(table, columns: ['id', 'version', 'deleted'])) {
      if (row['deleted'] == 1) continue;
      final id = row['id'] as String;
      final v = row['version'] as int;
      if (v > (versions[id] ?? 0)) versions[id] = v;
    }
    return versions;
  }
}
