import 'package:sqflite/sqflite.dart';

import '../core/app_state.dart';
import '../data/database.dart';
import '../data/progress_repository.dart';
import '../models/badge.dart';

/// Counters that badge rules are checked against.
class BadgeStats {
  const BadgeStats({
    required this.storiesCompleted,
    required this.memoryGames,
    required this.memoryThreeStars,
    required this.packsCompleted,
    required this.quizLevels,
    required this.totalStars,
  });

  final int storiesCompleted;
  final int memoryGames;
  final int memoryThreeStars;
  final int packsCompleted;
  final int quizLevels;
  final int totalStars;

  int valueFor(BadgeRule rule) => switch (rule) {
    BadgeRule.storiesCompleted => storiesCompleted,
    BadgeRule.memoryGames => memoryGames,
    BadgeRule.memoryThreeStars => memoryThreeStars,
    BadgeRule.packsCompleted => packsCompleted,
    BadgeRule.quizLevels => quizLevels,
    BadgeRule.totalStars => totalStars,
  };
}

/// Awards badges. Call [evaluate] after any finished activity; it returns
/// the badges earned just now so the UI can celebrate them.
class BadgeService {
  BadgeService({
    required this._database,
    required this._progress,
    required this._state,
    this._definitions = badgeDefinitions,
  });

  final AppDatabase _database;
  final ProgressRepository _progress;
  final AppState Function() _state;
  final List<BadgeDefinition> _definitions;

  Database get _db => _database.db;

  Future<BadgeStats> stats() async {
    final stories = await _progress.all(ProgressType.story);
    final games = await _progress.all(ProgressType.wordPack);
    final state = _state();
    return BadgeStats(
      storiesCompleted: stories.values.where((e) => e.completed).length,
      memoryGames: games.length,
      memoryThreeStars: games.values.where((e) => e.stars >= 3).length,
      // Memory item ids are "<pack>:<board>"; count distinct packs.
      packsCompleted: games.keys.map((k) => k.split(':').first).toSet().length,
      quizLevels: state.quizLevelsWithStars,
      totalStars: state.totalStars + await _progress.totalStars(),
    );
  }

  /// Badge id → when it was earned.
  Future<Map<String, DateTime>> earned() async => {
    for (final r in await _db.query('earned_badges'))
      r['badge_id'] as String: DateTime.fromMillisecondsSinceEpoch(r['earned_at'] as int),
  };

  /// Awards every badge whose rule is now met; returns the new ones.
  Future<List<BadgeDefinition>> evaluate({DateTime? now}) async {
    final s = await stats();
    final have = await earned();
    final fresh = [
      for (final b in _definitions)
        if (!have.containsKey(b.id) && s.valueFor(b.rule) >= b.threshold) b,
    ];
    if (fresh.isEmpty) return fresh;
    final at = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final batch = _db.batch();
    for (final b in fresh) {
      batch.insert('earned_badges', {
        'badge_id': b.id,
        'earned_at': at,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
    return fresh;
  }

  Future<void> clear() => _db.delete('earned_badges');
}
