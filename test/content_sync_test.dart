import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lernzeit/data/curriculum_repository.dart';
import 'package:lernzeit/data/database.dart';
import 'package:lernzeit/data/story_repository.dart';
import 'package:lernzeit/data/word_pack_repository.dart';
import 'package:lernzeit/models/profile.dart';
import 'package:lernzeit/models/story.dart';
import 'package:lernzeit/services/content_sync.dart';

import 'helpers.dart';

const base = 'https://cdn.example.org/content/';

/// A fake content server: path (relative to [base]) → JSON body. Starts
/// with the real `content/` folder of the repository.
class FakeServer {
  FakeServer() {
    for (final f in Directory('content').listSync(recursive: true).whereType<File>()) {
      if (f.path.endsWith('.json')) {
        files[f.path.substring('content/'.length)] = f.readAsStringSync();
      }
    }
  }

  final files = <String, String>{};

  /// Number of stories published in the real content folder.
  int get publishedStories => (manifest['stories'] as List).length;
  final requests = <String>[];
  bool offline = false;

  /// path → how many more times to answer "busy" (status, Retry-After).
  final busy = <String, (int, int, String?)>{};

  Map<String, Object?> get manifest => jsonDecode(files['manifest.json']!) as Map<String, Object?>;
  set manifest(Map<String, Object?> m) => files['manifest.json'] = jsonEncode(m);

  http.Client get client => MockClient((request) async {
    if (offline) throw const SocketException('no network');
    final url = request.url.toString();
    requests.add(url);
    if (!url.startsWith(base)) return http.Response('not found', 404);
    final path = url.substring(base.length);
    if (busy[path] case (final times, final status, final retryAfter) when times > 0) {
      busy[path] = (times - 1, status, retryAfter);
      return http.Response('busy', status, headers: {'retry-after': ?retryAfter});
    }
    final body = files[path];
    return body == null
        ? http.Response('not found', 404)
        : http.Response.bytes(utf8.encode(body), 200);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late StoryRepository stories;
  late WordPackRepository packs;
  late WeekTopicRepository weeks;
  late FakeServer server;
  late DateTime now;
  late List<Duration> waits;

  ContentSyncService service({int schema = 1}) => ContentSyncService(
    database: db,
    client: server.client,
    stories: stories,
    wordPacks: packs,
    courses: CourseRepository(db),
    weeks: weeks,
    baseUrl: base,
    supportedSchema: schema,
    clock: () => now,
    sleep: (d) async => waits.add(d),
  );

  setUp(() async {
    (db, _) = await openTestDatabase();
    stories = StoryRepository(db);
    packs = WordPackRepository(db);
    weeks = WeekTopicRepository(db);
    server = FakeServer();
    now = DateTime(2026, 12, 1, 9);
    waits = [];
  });

  test('installs published stories and word packs once', () async {
    final sync = service();
    final result = await sync.sync();
    expect(result.outcome, SyncOutcome.updated);
    expect(result.storiesAdded, server.publishedStories);
    expect(result.packsAdded, 1);
    expect(result.errors, isEmpty);

    final story = await stories.byId('de-der-kleine-drache-fridolin');
    expect(story?.source, StorySource.remote);
    expect((await packs.byId('food'))?.words, hasLength(16));
    expect(result.weeksAdded, (server.manifest['weeks'] as List).length);
    final allWeeks = await weeks.weeksOf('religion-islam-vs2-2026-27');
    expect(allWeeks.map((w) => w.week), [
      for (var i = 1; i <= 39; i++) i,
    ], reason: 'bundled weeks 1–3, 12 plus the published rest of the school year');
    expect(await sync.installedManifestVersion(), server.manifest['version']);
    expect(await sync.lastSuccessfulSync(), now);

    server.requests.clear();
    expect((await sync.sync()).outcome, SyncOutcome.upToDate);
    expect(server.requests, ['${base}manifest.json'], reason: 'nothing else is downloaded');
  });

  test('prophet stories live in Religious Education, per school stage', () async {
    await service().sync();
    Future<List<String>> shelf(AgeLevel level) async => [
      for (final s in await stories.stories(category: Story.prophetsCategory, level: level)) s.id,
    ];
    final primary = await shelf(AgeLevel.primary);
    final secondary = await shelf(AgeLevel.secondary);
    final library = [for (final s in await stories.stories(language: 'tr')) s.id];
    expect(
      library.where((id) => id.startsWith('tr-kissa-')),
      isEmpty,
      reason: 'not in the general story library',
    );
    expect(primary, contains('tr-kissa-nuh-ilkokul'));
    expect(primary, isNot(contains('tr-kissa-nuh-ortaokul')));
    expect(secondary, contains('tr-kissa-nuh-ortaokul'));
    expect(secondary, isNot(contains('tr-kissa-nuh-ilkokul')));
    expect(primary.where((id) => id.startsWith('tr-kissa-')), hasLength(8));
    expect(primary.first, 'tr-kissa-adem-ilkokul', reason: 'historical order');
    expect(primary.last, 'tr-kissa-muhammed-ilkokul');
    expect(secondary.where((id) => id.startsWith('tr-kissa-')), hasLength(8));
  });

  test('a version recorded by an older app (fewer sections) is not trusted', () async {
    // An older app saw manifest version 4 but did not know "weeks".
    await db.setMeta('manifest_version', '${server.manifest['version']}');
    final result = await service().sync();
    expect(result.outcome, SyncOutcome.updated);
    expect(result.weeksAdded, (server.manifest['weeks'] as List).length);
    expect(await service().installedManifestVersion(), server.manifest['version']);
  });

  test('updates changed items and hides removed ones', () async {
    final sync = service();
    await sync.sync();

    final story = jsonDecode(server.files['stories/de-der-kleine-drache-fridolin.json']!) as Map;
    story['version'] = 2;
    story['title'] = 'Fridolin, der Seifenblasendrache';
    server.files['stories/de-der-kleine-drache-fridolin.json'] = jsonEncode(story);
    final m = server.manifest;
    m['version'] = (m['version'] as int) + 1;
    (m['stories'] as List).first['version'] = 2;
    m['removed'] = {
      'stories': ['de-lina-und-der-rote-ball'],
      'wordPacks': ['verbs'],
    };
    server.manifest = m;

    final result = await sync.sync();
    expect(result.outcome, SyncOutcome.updated);
    expect(result.storiesAdded, 1);
    expect(result.removed, 2);
    expect((await stories.byId('de-der-kleine-drache-fridolin'))?.title, contains('Seifenblasen'));
    expect(await stories.byId('de-lina-und-der-rote-ball'), isNull);
    expect(await packs.byId('verbs'), isNull);
    expect(await sync.installedManifestVersion(), m['version']);
  });

  test('a broken item is skipped, the rest installs, and it is retried later', () async {
    server.files['word_packs/food.json'] = '{"id": "food", "words": []}';
    final sync = service();
    final result = await sync.sync();
    expect(result.outcome, SyncOutcome.updated);
    expect(result.storiesAdded, server.publishedStories);
    expect(result.packsAdded, 0);
    expect(result.errors, hasLength(1));
    expect(await sync.installedManifestVersion(), 0, reason: 'retry next time');

    server.files['word_packs/food.json'] = File('content/word_packs/food.json').readAsStringSync();
    final retry = await sync.sync();
    expect(retry.packsAdded, 1);
    expect(retry.storiesAdded, 0, reason: 'already installed');
    expect(await sync.installedManifestVersion(), server.manifest['version']);
  });

  test('a busy host is asked again; Retry-After is respected', () async {
    final entries = (server.manifest['weeks'] as List).cast<Map>();
    final slow = entries[0]['url'] as String;
    final down = entries[1]['url'] as String;
    server.busy[slow] = (2, 429, '5'); // twice "too many requests", then fine
    server.busy[down] = (99, 503, null); // stays unavailable

    final result = await service().sync();

    expect(result.errors.single, contains('${entries[1]['id']}'));
    expect(result.errors.single, contains('HTTP 503'));
    expect(result.weeksAdded, entries.length - 1, reason: 'the slow week arrives after retrying');
    expect(server.requests.where((u) => u.endsWith(slow)), hasLength(3));
    expect(
      server.requests.where((u) => u.endsWith(down)),
      hasLength(1 + ContentSyncService.maxRetries),
    );
    expect(
      waits,
      unorderedEquals([
        const Duration(seconds: 5),
        const Duration(seconds: 5),
        const Duration(seconds: 1),
        const Duration(seconds: 2),
        const Duration(seconds: 4),
      ]),
    );
    expect(await service().installedManifestVersion(), 0, reason: 'retried on the next sync');
  });

  test('a host that keeps failing stops the sync early', () async {
    final entries = (server.manifest['weeks'] as List).cast<Map>();
    for (final e in entries) {
      server.busy[e['url'] as String] = (99, 503, null);
    }

    final result = await service().sync();

    expect(result.errors, contains(contains('stopped after')));
    final weekRequests = server.requests.where((u) => u.contains('/weeks/')).length;
    expect(
      weekRequests,
      lessThanOrEqualTo(
        (ContentSyncService.maxItemErrors + ContentSyncService.parallelDownloads) *
            (1 + ContentSyncService.maxRetries),
      ),
    );
    expect(weekRequests, lessThan(entries.length * (1 + ContentSyncService.maxRetries)));
  });

  test('items whose id or version do not match the manifest are rejected', () async {
    final m = server.manifest;
    (m['stories'] as List).first['id'] = 'something-else';
    server.manifest = m;
    final result = await service().sync();
    expect(result.storiesAdded, server.publishedStories - 1);
    expect(result.errors.single, contains('does not match'));
  });

  test('manifest cannot point to another host', () async {
    final m = server.manifest;
    (m['stories'] as List).first['url'] = 'https://evil.example.com/story.json';
    server.manifest = m;
    final result = await service().sync();
    expect(result.storiesAdded, server.publishedStories - 1);
    expect(server.requests.any((r) => r.contains('evil')), isFalse);
  });

  test('offline keeps everything as it is', () async {
    server.offline = true;
    final sync = service();
    final result = await sync.sync();
    expect(result.outcome, SyncOutcome.offline);
    expect(await stories.byId('de-der-kleine-drache-fridolin'), isNull);
    expect(await sync.lastSuccessfulSync(), isNull);
    expect((await stories.stories()).length, 12, reason: 'bundled stories still work');
  });

  test('newer content schema waits for an app update', () async {
    final m = server.manifest;
    m['schema'] = 2;
    server.manifest = m;
    expect((await service().sync()).outcome, SyncOutcome.needsAppUpdate);
    expect(await packs.byId('food'), isNull);
  });

  test('automatic checks run at most once a day and back off after failures', () async {
    final sync = service();
    expect(await sync.syncIfDue(), isNotNull);
    expect(await sync.syncIfDue(), isNull, reason: 'checked just now');
    now = now.add(const Duration(hours: 25));
    expect(await sync.syncIfDue(), isNotNull);

    server.offline = true;
    now = now.add(const Duration(hours: 25));
    expect((await sync.syncIfDue())?.outcome, SyncOutcome.offline);
    now = now.add(const Duration(minutes: 30));
    expect(await sync.syncIfDue(), isNull, reason: 'wait an hour after a failure');
    now = now.add(const Duration(minutes: 31));
    expect(await sync.syncIfDue(), isNotNull);
  });

  test('parallel calls share one run', () async {
    final sync = service();
    final a = sync.sync();
    final b = sync.sync();
    expect(identical(a, b), isTrue);
    await a;
    expect(server.requests.where((r) => r.endsWith('manifest.json')), hasLength(1));
  });
}
