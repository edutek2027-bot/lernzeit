import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart' show ConflictAlgorithm, DatabaseExecutor;

import '../data/content_repository.dart';
import '../data/curriculum_repository.dart';
import '../data/database.dart';
import '../data/story_repository.dart';
import '../data/word_pack_repository.dart';
import '../models/curriculum.dart';
import '../models/story.dart';
import '../models/word_pack.dart';

/// Outcome of a content check.
enum SyncOutcome {
  /// New or changed content was installed.
  updated,

  /// Nothing new on the server.
  upToDate,

  /// No internet (or the server could not be reached).
  offline,

  /// The server answered with something unusable.
  failed,

  /// The content needs a newer app version.
  needsAppUpdate,
}

class SyncResult {
  const SyncResult(
    this.outcome, {
    this.storiesAdded = 0,
    this.packsAdded = 0,
    this.coursesAdded = 0,
    this.weeksAdded = 0,
    this.removed = 0,
    this.errors = const [],
  });

  final SyncOutcome outcome;
  final int storiesAdded;
  final int packsAdded;
  final int coursesAdded;

  /// Weekly topics (Wochenthemen) added or updated.
  final int weeksAdded;
  final int removed;

  /// Items that were skipped because they were invalid (for logs).
  final List<String> errors;

  bool get changed => storiesAdded + packsAdded + coursesAdded + weeksAdded + removed > 0;
}

/// Downloads content the founder published (stories, word packs) and
/// installs it into the local database. Bundled content keeps working
/// without it; this only adds or updates.
///
/// Flow: fetch `manifest.json` → stop if its version is not newer than the
/// installed one → fetch every item whose version is newer than the known
/// one → validate with the app's own parsers → apply everything in one
/// transaction (all or nothing) → remember the manifest version.
class ContentSyncService extends ChangeNotifier {
  ContentSyncService({
    required this._database,
    required this._client,
    required this._stories,
    required this._wordPacks,
    required this._courses,
    required this._weeks,
    required String baseUrl,
    required this._supportedSchema,
    DateTime Function()? clock,
    Future<void> Function(Duration)? sleep,
  }) : _base = Uri.parse(baseUrl),
       _clock = clock ?? DateTime.now,
       _sleep = sleep ?? Future<void>.delayed;

  static const _kManifestVersion = 'manifest_version';

  /// Sections the installed manifest version was applied with. An app that
  /// learns a new section (e.g. "weeks") must not trust a version recorded
  /// by an older app that skipped it.
  static const _kManifestSections = 'manifest_sections';
  static const knownSections = ['stories', 'wordPacks', 'courses', 'weeks'];
  static const _kLastSync = 'last_sync_at';
  static const maxManifestBytes = 512 * 1024;
  static const maxItemBytes = 2 * 1024 * 1024;
  static const requestTimeout = Duration(seconds: 20);

  /// Items downloaded at the same time. Keeps the first sync of a large
  /// school year quick without flooding the content host.
  static const parallelDownloads = 4;

  /// A busy host (HTTP 429 or 5xx) is asked again this often, waiting
  /// [Retry-After] or 1 s, 2 s, 4 s in between (at most [maxRetryWait]).
  static const maxRetries = 3;
  static const maxRetryWait = Duration(seconds: 30);
  static const _retryStatus = {429, 500, 502, 503, 504};

  /// After this many failed items the host is treated as down: the rest
  /// waits for the next sync instead of being retried one by one.
  static const maxItemErrors = 20;

  /// Automatic checks happen at most this often.
  static const autoInterval = Duration(hours: 24);

  /// After a failed automatic check, wait this long before trying again.
  static const retryInterval = Duration(hours: 1);

  final AppDatabase _database;
  final http.Client _client;
  final StoryRepository _stories;
  final WordPackRepository _wordPacks;
  final CourseRepository _courses;
  final WeekTopicRepository _weeks;
  final Uri _base;
  final int _supportedSchema;
  final DateTime Function() _clock;
  final Future<void> Function(Duration) _sleep;

  Future<SyncResult>? _running;
  SyncResult? _lastResult;
  DateTime? _lastAttempt;
  DateTime? _lastSuccess;

  bool get isRunning => _running != null;
  SyncResult? get lastResult => _lastResult;

  /// When content was last checked successfully (from the database).
  Future<DateTime?> lastSuccessfulSync() async {
    if (_lastSuccess != null) return _lastSuccess;
    final raw = await _database.meta(_kLastSync);
    final ms = raw == null ? null : int.tryParse(raw);
    return _lastSuccess = ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<int> installedManifestVersion() async {
    final recordedSections = await _database.meta(_kManifestSections);
    if (recordedSections != knownSections.join(',')) return 0;
    return int.tryParse(await _database.meta(_kManifestVersion) ?? '') ?? 0;
  }

  /// Checks in the background if the last successful check is older than
  /// [autoInterval]. Errors are silent: the child keeps using what exists.
  Future<SyncResult?> syncIfDue() async {
    final now = _clock();
    final last = await lastSuccessfulSync();
    if (last != null && now.difference(last) < autoInterval) return null;
    final attempt = _lastAttempt;
    if (attempt != null && now.difference(attempt) < retryInterval) return null;
    return sync();
  }

  /// Checks for new content now. Concurrent calls share one run.
  Future<SyncResult> sync() {
    return _running ??= _run().whenComplete(() {
      _running = null;
      notifyListeners();
    });
  }

  Future<SyncResult> _run() async {
    _lastAttempt = _clock();
    notifyListeners();
    final result = await _sync().catchError((Object e) {
      debugPrint('Content sync failed: $e');
      return SyncResult(e is _Offline ? SyncOutcome.offline : SyncOutcome.failed, errors: ['$e']);
    });
    _lastResult = result;
    return result;
  }

  Future<SyncResult> _sync() async {
    final manifest = await _fetchJson(_base.resolve('manifest.json'), maxManifestBytes);
    if (manifest is! Map) throw const FormatException('manifest is not an object');
    final schema = manifest['schema'];
    final version = manifest['version'];
    if (schema is! int || version is! int) {
      throw const FormatException('manifest needs integer "schema" and "version"');
    }
    if (schema > _supportedSchema) return const SyncResult(SyncOutcome.needsAppUpdate);

    final installed = await installedManifestVersion();
    if (version <= installed) {
      await _markSuccess();
      return const SyncResult(SyncOutcome.upToDate);
    }

    final errors = <String>[];
    // Every content type is synced the same way; the order matters only for
    // readability (courses before their weeks).
    final sections = <_Section<Object>>[
      _Section<Story>(
        'stories',
        'story',
        _stories,
        (j) => Story.fromJson(j, source: StorySource.remote),
      ),
      _Section<WordPack>(
        'wordPacks',
        'word pack',
        _wordPacks,
        (j) => WordPack.fromJson(j, source: StorySource.remote),
      ),
      _Section<Course>(
        'courses',
        'course',
        _courses,
        (j) => Course.fromJson(j, source: StorySource.remote),
      ),
      _Section<WeekTopic>(
        'weeks',
        'week',
        _weeks,
        (j) => WeekTopic.fromJson(j, source: StorySource.remote),
      ),
    ];
    assert(sections.map((s) => s.key).join(',') == knownSections.join(','));
    final removed = manifest['removed'] is Map ? manifest['removed'] as Map : const {};
    for (final section in sections) {
      await section.fetch(
        manifest[section.key],
        removed[section.key],
        errors,
        (url) async => _fetchJson(_itemUri(url), maxItemBytes),
        parallel: parallelDownloads,
      );
    }

    final now = _clock();
    await _database.db.transaction((txn) async {
      for (final section in sections) {
        await section.apply(txn, now);
      }
      // Remember the manifest only when every item worked, so failed
      // items are retried next time.
      if (errors.isEmpty) {
        await txn.insert('content_meta', {
          'key': _kManifestVersion,
          'value': '$version',
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        await txn.insert('content_meta', {
          'key': _kManifestSections,
          'value': knownSections.join(','),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
    await _markSuccess();

    for (final e in errors) {
      debugPrint('Content sync skipped $e');
    }
    int added(String key) => sections.firstWhere((s) => s.key == key).fresh.length;
    final result = SyncResult(
      SyncOutcome.updated,
      storiesAdded: added('stories'),
      packsAdded: added('wordPacks'),
      coursesAdded: added('courses'),
      weeksAdded: added('weeks'),
      removed: sections.fold(0, (sum, s) => sum + s.removed.length),
      errors: errors,
    );
    return result.changed || errors.isNotEmpty
        ? result
        : SyncResult(SyncOutcome.upToDate, errors: errors);
  }

  Future<void> _markSuccess() async {
    final now = _clock();
    _lastSuccess = now;
    await _database.setMeta(_kLastSync, '${now.millisecondsSinceEpoch}');
  }

  /// Item URLs are relative to the manifest and must stay on the same
  /// HTTPS host, so a manifest can never point the app somewhere else.
  Uri _itemUri(String url) {
    final uri = _base.resolve(url);
    if (uri.scheme != 'https' || uri.host != _base.host) {
      throw FormatException('item URL not allowed: $url');
    }
    return uri;
  }

  Future<Object?> _fetchJson(Uri uri, int maxBytes) async {
    http.Response response;
    for (var attempt = 0; ; attempt++) {
      try {
        response = await _client.get(uri).timeout(requestTimeout);
      } on TimeoutException {
        throw const _Offline('timeout');
      } catch (e) {
        // Socket and DNS errors: no usable connection.
        throw _Offline('$e');
      }
      if (!_retryStatus.contains(response.statusCode) || attempt == maxRetries) break;
      await _sleep(_retryDelay(response, attempt));
    }
    if (response.statusCode != 200) throw FormatException('HTTP ${response.statusCode} for $uri');
    if (response.bodyBytes.length > maxBytes) throw FormatException('$uri is too large');
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  /// Wait before asking a busy host again: its Retry-After (seconds) if
  /// given, otherwise 1 s, 2 s, 4 s …; never longer than [maxRetryWait].
  static Duration _retryDelay(http.Response response, int attempt) {
    final seconds = int.tryParse(response.headers['retry-after'] ?? '');
    final wait = seconds != null && seconds >= 0
        ? Duration(seconds: seconds)
        : Duration(seconds: 1 << attempt);
    return wait > maxRetryWait ? maxRetryWait : wait;
  }

  static void _checkEntry(_Entry entry, String id, int version) {
    if (id != entry.id) throw FormatException('id "$id" does not match manifest "${entry.id}"');
    if (version != entry.version) {
      throw FormatException('version $version does not match manifest ${entry.version}');
    }
  }

  static List<_Entry> _entries(Object? list, List<String> errors) {
    if (list == null) return const [];
    if (list is! List) {
      errors.add('manifest list is not a list');
      return const [];
    }
    final result = <_Entry>[];
    for (final e in list) {
      if (e is Map && e['id'] is String && e['version'] is int && e['url'] is String) {
        result.add(_Entry(e['id'] as String, e['version'] as int, e['url'] as String));
      } else {
        errors.add('invalid manifest entry $e');
      }
    }
    return result;
  }

  static List<String> _ids(Object? list) => [
    if (list is List)
      for (final id in list)
        if (id is String) id,
  ];
}

/// One content type in the manifest ("stories", "weeks", …) and the changes
/// found for it during a sync.
class _Section<T extends Object> {
  _Section(this.key, this.label, this.repository, this.parse);

  final String key;
  final String label;
  final ContentRepository<T> repository;
  final T Function(Object? json) parse;

  final List<T> fresh = [];
  final List<String> removed = [];

  /// Downloads and validates every entry newer than what is known, up to
  /// [parallel] at a time. Losing the connection stops the whole sync.
  Future<void> fetch(
    Object? entries,
    Object? removedIds,
    List<String> errors,
    Future<Object?> Function(String url) download, {
    int parallel = 1,
  }) async {
    final known = await repository.knownVersions();
    final todo = [
      for (final entry in ContentSyncService._entries(entries, errors))
        if (entry.version > (known[entry.id] ?? 0)) entry,
    ];
    final items = List<T?>.filled(todo.length, null);
    var next = 0;
    _Offline? offline;
    Future<void> worker() async {
      while (offline == null && next < todo.length) {
        if (errors.length >= ContentSyncService.maxItemErrors) {
          errors.add(
            '$label: stopped after ${errors.length} errors, the rest waits for the next sync',
          );
          next = todo.length;
          break;
        }
        final i = next++;
        final entry = todo[i];
        try {
          final item = parse(await download(entry.url));
          ContentSyncService._checkEntry(entry, repository.idOf(item), repository.versionOf(item));
          items[i] = item;
        } on _Offline catch (e) {
          offline ??= e;
        } catch (e) {
          errors.add('$label ${entry.id}: $e');
        }
      }
    }

    final workers = parallel < todo.length ? parallel : todo.length;
    await Future.wait([for (var w = 0; w < workers; w++) worker()]);
    if (offline case final e?) throw e;
    fresh.addAll(items.whereType<T>()); // manifest order
    removed.addAll(ContentSyncService._ids(removedIds).where(known.containsKey));
  }

  /// Writes the changes; runs inside the sync transaction.
  Future<void> apply(DatabaseExecutor txn, DateTime now) async {
    for (final item in fresh) {
      await repository.upsertRemote(txn, item, now: now);
    }
    for (final id in removed) {
      await repository.markRemoved(txn, id, now: now);
    }
  }
}

class _Entry {
  const _Entry(this.id, this.version, this.url);
  final String id;
  final int version;
  final String url;
}

class _Offline implements Exception {
  const _Offline(this.reason);
  final String reason;
  @override
  String toString() => 'offline: $reason';
}
