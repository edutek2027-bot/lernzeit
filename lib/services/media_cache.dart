import 'dart:async';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';

import '../data/database.dart';
import 'media_file_store.dart';

/// Thrown when a download fails; [message] is for logs, not for children.
class MediaDownloadException implements Exception {
  MediaDownloadException(this.message);
  final String message;
  @override
  String toString() => 'MediaDownloadException: $message';
}

/// Downloads story audio (and later images) so they play without internet.
///
/// Files are stored in the app's private support directory; the SQLite table
/// `media_files` remembers which URL maps to which file. On web there is no
/// file system, so [supported] is false and media is streamed instead.
class MediaCache extends ChangeNotifier {
  MediaCache({
    required this._database,
    required this._client,
    required this._store,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Largest file accepted (protects storage on small devices).
  static const maxBytes = 80 * 1024 * 1024;

  final AppDatabase _database;
  final http.Client _client;
  final MediaFileStore? _store;
  final DateTime Function() _clock;

  /// Download progress (0–1) for URLs currently downloading.
  final Map<String, double> _progress = {};

  Database get _db => _database.db;

  bool get supported => _store != null;

  double? progressOf(String url) => _progress[url];

  bool isDownloading(String url) => _progress.containsKey(url);

  /// Local file path for [url], or null when not downloaded.
  Future<String?> localPath(String url) async {
    final store = _store;
    if (store == null) return null;
    final rows = await _db.query('media_files', where: 'url = ?', whereArgs: [url], limit: 1);
    if (rows.isEmpty) return null;
    final name = rows.first['local_path'] as String;
    if (await store.exists(name)) return store.pathFor(name);
    // The OS may have cleared the file; forget the stale entry.
    await _db.delete('media_files', where: 'url = ?', whereArgs: [url]);
    return null;
  }

  Future<bool> isDownloaded(String url) async => await localPath(url) != null;

  /// Downloads [url] (HTTPS only) and returns the local path.
  Future<String> download(String url) async {
    final store = _store;
    if (store == null) throw MediaDownloadException('downloads are not supported here');
    final uri = Uri.parse(url);
    if (uri.scheme != 'https') throw MediaDownloadException('only https is allowed');
    if (_progress.containsKey(url)) throw MediaDownloadException('already downloading');

    final existing = await localPath(url);
    if (existing != null) return existing;

    final name = _fileName(uri);
    _progress[url] = 0;
    notifyListeners();
    try {
      final response = await _client.send(http.Request('GET', uri));
      if (response.statusCode != 200) {
        throw MediaDownloadException('HTTP ${response.statusCode}');
      }
      final total = response.contentLength;
      if (total != null && total > maxBytes) throw MediaDownloadException('file too large');

      var received = 0;
      final counted = response.stream.map((chunk) {
        received += chunk.length;
        if (received > maxBytes) throw MediaDownloadException('file too large');
        if (total != null && total > 0) {
          _progress[url] = received / total;
          notifyListeners();
        }
        return chunk;
      });
      // Written to a temporary name first, so a broken download never looks
      // like a finished file.
      await store.write(name, counted);
      await _db.insert('media_files', {
        'url': url,
        'local_path': name,
        'bytes': received,
        'downloaded_at': _clock().millisecondsSinceEpoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      return store.pathFor(name);
    } on MediaDownloadException {
      await store.delete(name);
      rethrow;
    } catch (e) {
      await store.delete(name);
      throw MediaDownloadException('$e');
    } finally {
      _progress.remove(url);
      notifyListeners();
    }
  }

  Future<void> remove(String url) async {
    final store = _store;
    if (store == null) return;
    final rows = await _db.query('media_files', where: 'url = ?', whereArgs: [url], limit: 1);
    if (rows.isNotEmpty) await store.delete(rows.first['local_path'] as String);
    await _db.delete('media_files', where: 'url = ?', whereArgs: [url]);
    notifyListeners();
  }

  /// Total size of all downloads in bytes.
  Future<int> totalBytes() async {
    final rows = await _db.rawQuery('SELECT COALESCE(SUM(bytes), 0) AS b FROM media_files');
    return (rows.first['b'] as num).toInt();
  }

  /// Deletes every downloaded file.
  Future<void> clear() async {
    final store = _store;
    final rows = await _db.query('media_files', columns: ['local_path']);
    if (store != null) {
      for (final r in rows) {
        await store.delete(r['local_path'] as String);
      }
    }
    await _db.delete('media_files');
    notifyListeners();
  }

  /// Stable, file-system-safe name derived from the URL.
  static String _fileName(Uri uri) {
    final hash = sha1.convert(uri.toString().codeUnits).toString().substring(0, 20);
    final ext = RegExp(r'\.([a-z0-9]{2,4})$').firstMatch(uri.path.toLowerCase())?.group(1);
    return ext == null ? hash : '$hash.$ext';
  }
}
