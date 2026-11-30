import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernzeit/core/app_state.dart';
import 'package:lernzeit/data/database.dart';
import 'package:lernzeit/data/progress_repository.dart';
import 'package:lernzeit/data/word_pack_repository.dart';
import 'package:lernzeit/models/badge.dart';
import 'package:lernzeit/models/memory_game.dart';
import 'package:lernzeit/models/story.dart';
import 'package:lernzeit/models/subject.dart';
import 'package:lernzeit/models/word_pack.dart';
import 'package:lernzeit/services/badge_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers.dart';

List<WordPack> bundledPacks() {
  final manifest = jsonDecode(File('assets/content/manifest.json').readAsStringSync()) as Map;
  return [
    for (final e in manifest['wordPacks'] as List)
      WordPack.fromJson(jsonDecode(File('assets/content/${e['url']}').readAsStringSync())),
  ];
}

Map<String, Object?> packJson({int words = 8}) => {
  'id': 'test-pack',
  'title': {'tr': 'Test', 'de': 'Test', 'en': 'Test'},
  'words': [
    for (var i = 0; i < words; i++)
      {
        'id': 'w$i',
        'emoji': String.fromCharCode(0x1F600 + i),
        'text': {'de': 'Wort $i', 'tr': 'kelime $i', 'en': 'word $i'},
      },
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('word packs', () {
    test('bundled packs are valid and big enough for every board', () {
      final packs = bundledPacks();
      expect(
        packs.map((p) => p.category),
        containsAll(['animals', 'school', 'verbs', 'daily_life']),
      );
      for (final p in packs) {
        expect(p.words.length, greaterThanOrEqualTo(MemoryGrid.large.pairs), reason: p.id);
        for (final lang in wordLanguages) {
          final texts = p.words.map((w) => w.inLanguage(lang)).toSet();
          expect(texts, hasLength(p.words.length), reason: '${p.id} $lang has duplicates');
        }
      }
    });

    test('validation rejects incomplete or unsafe packs', () {
      expect(WordPack.fromJson(packJson()).words, hasLength(8));
      expect(() => WordPack.fromJson(packJson(words: 5)), throwsA(isA<ContentFormatException>()));
      final missing = packJson();
      ((missing['words'] as List).first as Map)['text'] = {'de': 'Hund', 'en': 'dog'};
      expect(() => WordPack.fromJson(missing), throwsA(isA<ContentFormatException>()));
      final http = packJson();
      ((http['words'] as List).first as Map)['audio'] = {'de': 'http://x.org/a.mp3'};
      expect(() => WordPack.fromJson(http), throwsA(isA<ContentFormatException>()));
    });

    test('round-trips through JSON', () {
      final pack = bundledPacks().first;
      final again = WordPack.fromJson(jsonDecode(jsonEncode(pack.toJson())));
      expect(again.words.map((w) => w.id), pack.words.map((w) => w.id));
      expect(again.color, pack.color);
      expect(again.title.de, pack.title.de);
    });
  });

  group('MemoryGame', () {
    final words = WordPack.fromJson(packJson(words: 10)).words;

    test('boards have picture/word pairs of the right size', () {
      for (final grid in MemoryGrid.values) {
        final game = MemoryGame(words: words, grid: grid, random: Random(1));
        expect(game.cards, hasLength(grid.cardCount));
        final byPair = <String, List<MemoryFace>>{};
        for (final c in game.cards) {
          byPair.putIfAbsent(c.pairId, () => []).add(c.face);
        }
        expect(byPair, hasLength(grid.pairs));
        for (final faces in byPair.values) {
          expect(faces, unorderedEquals([MemoryFace.picture, MemoryFace.word]));
        }
      }
    });

    test('flip rules: first, match, mismatch, waiting, hide', () {
      final game = MemoryGame(words: words, grid: MemoryGrid.small, random: Random(2));
      final cards = game.cards;
      final a = 0;
      final partner = cards.indexWhere((c) => c.pairId == cards[a].pairId && c != cards[a]);
      final other = cards.indexWhere((c) => c.pairId != cards[a].pairId);

      expect(game.flip(a), FlipResult.first);
      expect(game.flip(a), FlipResult.ignored, reason: 'already open');
      expect(game.flip(other), FlipResult.mismatch);
      expect(game.waitingToHide, isTrue);
      expect(game.flip(partner), FlipResult.ignored, reason: 'must wait for hide');
      game.hideMismatch();
      expect(cards[a].faceUp, isFalse);
      expect(cards[other].faceUp, isFalse);

      expect(game.flip(a), FlipResult.first);
      expect(game.flip(partner), FlipResult.match);
      expect(game.matchedPairs, 1);
      expect(game.flip(partner), FlipResult.ignored, reason: 'matched cards stay');
      expect(game.moves, 2);
    });

    test('a perfect game earns three stars, a messy one fewer', () {
      MemoryGame play({required int extraMismatches}) {
        final game = MemoryGame(words: words, grid: MemoryGrid.medium, random: Random(3));
        for (var i = 0; i < extraMismatches; i++) {
          final c = game.cards;
          final a = c.indexWhere((x) => !x.matched);
          final b = c.indexWhere((x) => !x.matched && x.pairId != c[a].pairId);
          game
            ..flip(a)
            ..flip(b)
            ..hideMismatch();
        }
        while (!game.isComplete) {
          final c = game.cards;
          final a = c.indexWhere((x) => !x.matched);
          final b = c.indexWhere((x) => !x.matched && x.pairId == c[a].pairId && x != c[a]);
          game
            ..flip(a)
            ..flip(b);
        }
        return game;
      }

      expect(play(extraMismatches: 0).stars, 3);
      expect(play(extraMismatches: 6).stars, 2);
      expect(play(extraMismatches: 20).stars, 1);
    });
  });

  group('database', () {
    test('upgrades a version 1 database to the current schema', () async {
      sqfliteFfiInit();
      final dir = await Directory.systemTemp.createTemp('lernzeit_upgrade_');
      addTearDown(() => dir.delete(recursive: true));
      final path = '${dir.path}/old.db';
      final v1 = await AppDatabase.open(databaseFactoryFfiNoIsolate, path, version: 1);
      await v1.db.insert('progress', {'item_type': 'story', 'item_id': 'x', 'stars': 1});
      await v1.close();

      final current = await AppDatabase.open(databaseFactoryFfiNoIsolate, path);
      addTearDown(current.close);
      final tables = await current.db.rawQuery("SELECT name FROM sqlite_master WHERE type='table'");
      expect(tables.map((t) => t['name']), containsAll(['word_packs', 'earned_badges']));
      final rows = await current.db.query('progress');
      expect(rows, hasLength(1), reason: 'existing progress survives the upgrade');
    });

    test('word pack repository merges bundled and published packs', () async {
      final (db, _) = await openTestDatabase();
      final repo = WordPackRepository(db);
      final packs = await repo.packs();
      expect(packs, hasLength(bundledPacks().length));

      await repo.upsertRemote(db.db, WordPack.fromJson(packJson()));
      expect((await repo.byId('test-pack'))?.source, StorySource.remote);
      await repo.markRemoved(db.db, 'animals');
      expect(await repo.byId('animals'), isNull);
    });
  });

  group('BadgeService', () {
    test('awards badges once, from all activity types', () async {
      SharedPreferences.setMockInitialValues({});
      final state = await AppState.load(await SharedPreferences.getInstance());
      final (db, _) = await openTestDatabase();
      final progress = ProgressRepository(db);
      final badges = BadgeService(database: db, progress: progress, state: () => state);

      expect(await badges.evaluate(), isEmpty);

      await progress.recordCompletion(ProgressType.story, 'de-a', stars: 1);
      expect((await badges.evaluate()).map((b) => b.id), ['first-story']);
      expect(await badges.evaluate(), isEmpty, reason: 'never awarded twice');

      for (final pack in ['animals', 'school', 'verbs', 'daily-life']) {
        await progress.recordCompletion(ProgressType.wordPack, '$pack:small', stars: 3);
      }
      final fresh = (await badges.evaluate()).map((b) => b.id);
      expect(fresh, containsAll(['first-memory', 'memory-star', 'word-explorer']));

      for (var level = 1; level <= 5; level++) {
        await state.recordResult(Subject.math, level, 3);
      }
      // 15 quiz stars + 13 from stories and memory = 28 ≥ 25.
      expect(
        (await badges.evaluate()).map((b) => b.id),
        containsAll(['quiz-champion', 'stars-25']),
      );

      final stats = await badges.stats();
      expect(stats.packsCompleted, 4);
      expect(stats.totalStars, 28);
      expect((await badges.earned()).keys, hasLength(6));
      expect(badgeDefinitions.map((b) => b.id).toSet(), hasLength(badgeDefinitions.length));
    });
  });
}
