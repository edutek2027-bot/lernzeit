import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lernzeit/data/database.dart';
import 'package:lernzeit/data/progress_repository.dart';
import 'package:lernzeit/data/story_repository.dart';
import 'package:lernzeit/models/profile.dart';
import 'package:lernzeit/models/story.dart';
import 'package:lernzeit/services/media_cache.dart';
import 'package:lernzeit/services/media_file_store_io.dart';
import 'package:lernzeit/services/speech_service.dart';
import 'package:lernzeit/services/story_player.dart';

import 'helpers.dart';

Story sampleStory({String id = 'test-story', int version = 1, String language = 'de'}) =>
    Story.fromJson({
      'id': id,
      'version': version,
      'language': language,
      'title': 'Test $id',
      'segments': [
        {'text': 'Eins zwei drei vier fünf.'},
        {'text': 'Sechs sieben acht neun zehn.'},
        {'text': 'Elf zwölf dreizehn vierzehn fünfzehn.', 'newParagraph': true},
      ],
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Story model', () {
    test('every bundled story is valid', () async {
      final manifest = jsonDecode(File('assets/content/manifest.json').readAsStringSync()) as Map;
      final entries = manifest['stories'] as List;
      final stories = [
        for (final e in entries)
          Story.fromJson(jsonDecode(File('assets/content/${e['url']}').readAsStringSync())),
      ];
      expect(stories.map((s) => s.id).toSet(), hasLength(stories.length));
      // German is the priority language; Turkish and English are offered too.
      final byLanguage = <String, int>{};
      for (final s in stories) {
        byLanguage[s.language] = (byLanguage[s.language] ?? 0) + 1;
        expect(s.segments.length, greaterThanOrEqualTo(8), reason: s.id);
        expect(s.hasAudioFile, isFalse, reason: 'bundled stories use the device voice');
      }
      expect(byLanguage['de'], greaterThanOrEqualTo(6));
      expect(byLanguage['tr'], greaterThanOrEqualTo(3));
      expect(byLanguage['en'], greaterThanOrEqualTo(3));
    });

    test('round-trips through JSON', () {
      final story = sampleStory();
      final again = Story.fromJson(jsonDecode(jsonEncode(story.toJson())));
      expect(again.id, story.id);
      expect(again.segments.map((s) => s.text), story.segments.map((s) => s.text));
      expect(again.segments[2].newParagraph, isTrue);
      expect(again.coverColor, story.coverColor);
    });

    test('rejects unsafe or broken content', () {
      Map<String, Object?> base() => sampleStory().toJson();
      expect(
        () => Story.fromJson({...base(), 'id': 'Bad Id'}),
        throwsA(isA<StoryFormatException>()),
      );
      expect(
        () => Story.fromJson({...base(), 'language': 'fr'}),
        throwsA(isA<StoryFormatException>()),
      );
      expect(
        () => Story.fromJson({...base(), 'segments': []}),
        throwsA(isA<StoryFormatException>()),
      );
      expect(
        () => Story.fromJson({...base(), 'audioUrl': 'http://example.com/a.mp3'}),
        throwsA(isA<StoryFormatException>()),
      );
      expect(() => Story.fromJson('nope'), throwsA(isA<StoryFormatException>()));
    });

    test('estimates a reading duration without a recording', () {
      final d = sampleStory().estimatedDuration;
      expect(d.inSeconds, inInclusiveRange(5, 15));
    });
  });

  group('StoryRepository', () {
    test('loads bundled stories and filters by language and level', () async {
      final (db, _) = await openTestDatabase();
      final repo = StoryRepository(db);
      final german = await repo.stories(language: 'de');
      expect(german, isNotEmpty);
      expect(german.every((s) => s.language == 'de'), isTrue);
      expect(await repo.stories(language: 'de', level: AgeLevel.secondary), isEmpty);
    });

    test('remote stories are added, upgraded and removed', () async {
      final (db, _) = await openTestDatabase();
      final repo = StoryRepository(db);
      final bundled = (await repo.stories(language: 'de')).first;

      await StoryRepository.upsertRemote(db.db, sampleStory(id: 'brand-new'));
      expect((await repo.byId('brand-new'))?.source, StorySource.remote);

      // A newer remote version of a bundled story replaces it.
      final upgraded = Story.fromJson({
        ...bundled.toJson(),
        'version': bundled.version + 1,
        'title': 'Neuer Titel',
      });
      await StoryRepository.upsertRemote(db.db, upgraded);
      expect((await repo.byId(bundled.id))?.title, 'Neuer Titel');
      expect((await repo.knownVersions())[bundled.id], bundled.version + 1);

      await StoryRepository.markRemoved(db.db, bundled.id);
      expect(await repo.byId(bundled.id), isNull);
    });
  });

  group('ProgressRepository', () {
    test('keeps the best stars and counts attempts', () async {
      final (db, _) = await openTestDatabase();
      final repo = ProgressRepository(db);
      await repo.recordCompletion(ProgressType.story, 'a', stars: 1, timeMs: 5000);
      final second = await repo.recordCompletion(ProgressType.story, 'a', stars: 0, timeMs: 4000);
      expect(second.stars, 1);
      expect(second.attempts, 2);
      expect(second.bestTimeMs, 4000);
      expect(second.completed, isTrue);
      await repo.recordCompletion(ProgressType.wordPack, 'b', stars: 3);
      expect(await repo.totalStars(), 4);
      expect((await repo.all(ProgressType.story)).keys, ['a']);
      await repo.clear();
      expect(await repo.totalStars(), 0);
    });
  });

  group('MediaCache', () {
    const url = 'https://cdn.example.com/audio/flo.mp3';

    Future<(MediaCache, List<Uri>)> cache(http.Response Function(http.Request) handler) async {
      final (db, dir) = await openTestDatabase();
      final requests = <Uri>[];
      final client = MockClient((r) async {
        requests.add(r.url);
        return handler(r);
      });
      final media = MediaCache(
        database: db,
        client: client,
        store: IoMediaFileStore(Directory('${dir.path}/media')),
      );
      return (media, requests);
    }

    test('downloads once, plays from disk, and removes', () async {
      final bytes = List<int>.generate(5000, (i) => i % 256);
      final (media, requests) = await cache((_) => http.Response.bytes(bytes, 200));
      final path = await media.download(url);
      expect(File(path).readAsBytesSync(), bytes);
      expect(await media.localPath(url), path);
      expect(await media.totalBytes(), 5000);
      await media.download(url); // already there: no second request
      expect(requests, hasLength(1));
      await media.remove(url);
      expect(await media.isDownloaded(url), isFalse);
      expect(File(path).existsSync(), isFalse);
    });

    test('failed downloads leave nothing behind', () async {
      final (media, _) = await cache((_) => http.Response('missing', 404));
      await expectLater(media.download(url), throwsA(isA<MediaDownloadException>()));
      expect(await media.isDownloaded(url), isFalse);
      expect(media.isDownloading(url), isFalse);
    });

    test('only https is allowed', () async {
      final (media, requests) = await cache((_) => http.Response('x', 200));
      await expectLater(
        media.download('http://cdn.example.com/a.mp3'),
        throwsA(isA<MediaDownloadException>()),
      );
      expect(requests, isEmpty);
    });

    test('forgets files the system deleted', () async {
      final (media, _) = await cache((_) => http.Response.bytes([1, 2, 3], 200));
      final path = await media.download(url);
      File(path).deleteSync();
      expect(await media.localPath(url), isNull);
    });
  });

  group('TtsStoryEngine', () {
    test('reads sentence by sentence, pauses, seeks and finishes', () async {
      final speech = SilentSpeechService(holdUtterances: true);
      final engine = TtsStoryEngine(sampleStory(), speech);
      addTearDown(engine.dispose);

      await engine.play();
      await Future<void>.delayed(Duration.zero);
      expect(engine.playing, isTrue);
      expect(speech.spoken.last, startsWith('Eins'));

      await speech.finishCurrent();
      expect(engine.segmentIndex, 1);
      expect(speech.spoken.last, startsWith('Sechs'));

      await engine.pause();
      expect(engine.playing, isFalse);
      final spokenBefore = speech.spoken.length;
      await Future<void>.delayed(Duration.zero);
      expect(speech.spoken.length, spokenBefore, reason: 'nothing is read while paused');

      await engine.seekBy(const Duration(seconds: -10));
      expect(engine.segmentIndex, 0);
      await engine.seekBy(const Duration(seconds: 10));
      expect(engine.segmentIndex, 2);

      await engine.play();
      await Future<void>.delayed(Duration.zero);
      expect(speech.spoken.last, startsWith('Elf'));
      await speech.finishCurrent();
      expect(engine.completed, isTrue);
      expect(engine.playing, isFalse);
      expect(engine.position, engine.duration);

      // Playing again starts from the beginning.
      await engine.play();
      await Future<void>.delayed(Duration.zero);
      expect(engine.segmentIndex, 0);
    });

    test('speed changes the speech rate and the time estimate', () async {
      final speech = SilentSpeechService(holdUtterances: true);
      final engine = TtsStoryEngine(sampleStory(), speech);
      addTearDown(engine.dispose);
      final normal = engine.duration;
      await engine.play();
      await Future<void>.delayed(Duration.zero);
      await engine.setSpeed(1.25);
      await Future<void>.delayed(Duration.zero);
      expect(engine.speed, 1.25);
      expect(speech.rates.last, closeTo(SpeechService.childRate * 1.25, 0.001));
      expect(engine.duration, lessThan(normal));
      expect(engine.segmentIndex, 0, reason: 'the current sentence restarts');
    });
  });

  test('database schema version matches migrations', () async {
    final (db, _) = await openTestDatabase();
    final rows = await db.db.rawQuery('PRAGMA user_version');
    expect(rows.first.values.first, AppDatabase.schemaVersion);
    await db.setMeta('manifest_version', '3');
    expect(await db.meta('manifest_version'), '3');
  });
}
