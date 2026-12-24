import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'database.dart';

/// Kinds of activities whose progress is tracked.
enum ProgressType {
  story,
  wordPack,
  quiz,

  /// A Lernmaterial was opened/read; item id `weekId:materialId`.
  material,

  /// The Übungen of a week were finished; item id is the week id.
  weekExercises,

  /// A single exercise answered right at least once; item id `weekId:exerciseId`.
  exercise,

  /// A phase of the Wochenplan (learn, practice, quiz, check) was finished;
  /// item id `weekId:phase`.
  weekPhase,

  /// A station of a letter island (Buchstabenreise); item id `letterId:station`.
  letterStation,

  /// The child's own rating in the Lernstandsheft ("Das kann ich schon"):
  /// 1 = not yet, 2 = almost, 3 = I can do it; item id `letterId:station`.
  /// Not counted as stars.
  letterSelfCheck,
}

/// A stored result for one activity.
class ProgressEntry {
  const ProgressEntry({
    required this.type,
    required this.itemId,
    required this.stars,
    required this.attempts,
    this.completedAt,
    this.bestTimeMs,
  });

  final ProgressType type;
  final String itemId;
  final int stars;
  final int attempts;
  final DateTime? completedAt;
  final int? bestTimeMs;

  bool get completed => completedAt != null;
}

/// Reads and writes learning progress (stars, completions, best times).
///
/// Notifies listeners after every change, and keeps [cachedTotalStars] up to
/// date so screens can show it without waiting for the database.
class ProgressRepository extends ChangeNotifier {
  ProgressRepository(this._database);

  final AppDatabase _database;
  Database get _db => _database.db;

  int _cachedTotalStars = 0;

  /// Stars from stories and memory games (quiz stars live in AppState).
  int get cachedTotalStars => _cachedTotalStars;

  /// Reloads [cachedTotalStars]; call once at start-up.
  Future<void> refresh() async {
    _cachedTotalStars = await totalStars();
    notifyListeners();
  }

  Future<ProgressEntry?> get(ProgressType type, String itemId) async {
    final rows = await _db.query(
      'progress',
      where: 'item_type = ? AND item_id = ?',
      whereArgs: [type.name, itemId],
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  Future<Map<String, ProgressEntry>> all(ProgressType type) async {
    final rows = await _db.query('progress', where: 'item_type = ?', whereArgs: [type.name]);
    return {for (final r in rows) r['item_id'] as String: _fromRow(r)};
  }

  /// Records a finished attempt, keeping the best stars and time.
  Future<ProgressEntry> recordCompletion(
    ProgressType type,
    String itemId, {
    required int stars,
    int? timeMs,
    DateTime? at,
  }) async {
    return _db
        .transaction((txn) async {
          final rows = await txn.query(
            'progress',
            where: 'item_type = ? AND item_id = ?',
            whereArgs: [type.name, itemId],
            limit: 1,
          );
          final old = rows.isEmpty ? null : _fromRow(rows.first);
          final bestTime = switch ((old?.bestTimeMs, timeMs)) {
            (final a?, final b?) => a < b ? a : b,
            (final a, final b) => a ?? b,
          };
          final entry = ProgressEntry(
            type: type,
            itemId: itemId,
            stars: (old?.stars ?? 0) > stars ? old!.stars : stars.clamp(0, 3),
            attempts: (old?.attempts ?? 0) + 1,
            completedAt: old?.completedAt ?? (at ?? DateTime.now()),
            bestTimeMs: bestTime,
          );
          await txn.insert('progress', {
            'item_type': type.name,
            'item_id': itemId,
            'stars': entry.stars,
            'attempts': entry.attempts,
            'completed_at': entry.completedAt!.millisecondsSinceEpoch,
            'best_time_ms': entry.bestTimeMs,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
          return entry;
        })
        .whenComplete(refresh);
  }

  /// Stores a value that may go up or down (a self-rating), replacing the
  /// old one. Kept in the stars column but left out of [totalStars].
  Future<void> recordRating(ProgressType type, String itemId, int value) async {
    await _db.insert('progress', {
      'item_type': type.name,
      'item_id': itemId,
      'stars': value.clamp(0, 3),
      'attempts': 1,
      'completed_at': DateTime.now().millisecondsSinceEpoch,
      'best_time_ms': null,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    notifyListeners();
  }

  Future<int> totalStars() async {
    final rows = await _db.rawQuery(
      'SELECT COALESCE(SUM(stars), 0) AS s FROM progress WHERE item_type != ?',
      [ProgressType.letterSelfCheck.name],
    );
    return (rows.first['s'] as num).toInt();
  }

  Future<void> clear() async {
    await _db.delete('progress');
    await refresh();
  }

  static ProgressEntry _fromRow(Map<String, Object?> r) => ProgressEntry(
    type: ProgressType.values.byName(r['item_type'] as String),
    itemId: r['item_id'] as String,
    stars: r['stars'] as int,
    attempts: r['attempts'] as int,
    completedAt: r['completed_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(r['completed_at'] as int),
    bestTimeMs: r['best_time_ms'] as int?,
  );
}
