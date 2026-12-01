import 'package:sqflite/sqflite.dart';

/// Local SQLite database for content and learning progress.
///
/// Small settings stay in shared_preferences; everything that can grow or
/// needs querying (stories, downloaded media, progress) lives here.
///
/// Schema changes are append-only migrations: never edit an existing entry in
/// [_migrations], add a new one. Each entry upgrades the schema by one version.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const fileName = 'lernzeit.db';

  static final List<List<String>> _migrations = [
    // Version 1 – story library, media cache, progress, sync metadata.
    [
      '''
      CREATE TABLE content_meta (
        key   TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )''',
      '''
      CREATE TABLE stories (
        id         TEXT PRIMARY KEY,
        version    INTEGER NOT NULL,
        language   TEXT NOT NULL,
        json       TEXT NOT NULL,
        source     TEXT NOT NULL,
        deleted    INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL
      )''',
      'CREATE INDEX idx_stories_language ON stories(language)',
      '''
      CREATE TABLE media_files (
        url           TEXT PRIMARY KEY,
        local_path    TEXT NOT NULL,
        bytes         INTEGER NOT NULL,
        downloaded_at INTEGER NOT NULL
      )''',
      '''
      CREATE TABLE progress (
        item_type    TEXT NOT NULL,
        item_id      TEXT NOT NULL,
        stars        INTEGER NOT NULL DEFAULT 0,
        completed_at INTEGER,
        best_time_ms INTEGER,
        attempts     INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (item_type, item_id)
      )''',
    ],
    // Version 2 – memory game word packs and badges.
    [
      '''
      CREATE TABLE word_packs (
        id         TEXT PRIMARY KEY,
        version    INTEGER NOT NULL,
        json       TEXT NOT NULL,
        source     TEXT NOT NULL,
        deleted    INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL
      )''',
      '''
      CREATE TABLE earned_badges (
        badge_id  TEXT PRIMARY KEY,
        earned_at INTEGER NOT NULL
      )''',
    ],
    // Version 3 – curriculum: courses (subject × grade × school year) and
    // weekly topics (Schulwoche / Wochenthema) with Lernmaterial, Übungen and
    // Shorts. Published items only; bundled ones live in assets/content.
    [
      '''
      CREATE TABLE courses (
        id          TEXT PRIMARY KEY,
        version     INTEGER NOT NULL,
        json        TEXT NOT NULL,
        source      TEXT NOT NULL,
        deleted     INTEGER NOT NULL DEFAULT 0,
        updated_at  INTEGER NOT NULL,
        subject     TEXT NOT NULL,
        grade       TEXT NOT NULL,
        school_year TEXT NOT NULL
      )''',
      'CREATE INDEX idx_courses_grade ON courses(grade, subject)',
      '''
      CREATE TABLE week_topics (
        id         TEXT PRIMARY KEY,
        version    INTEGER NOT NULL,
        json       TEXT NOT NULL,
        source     TEXT NOT NULL,
        deleted    INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL,
        course_id  TEXT NOT NULL,
        week       INTEGER NOT NULL
      )''',
      'CREATE INDEX idx_week_topics_course ON week_topics(course_id, week)',
    ],
  ];

  static int get schemaVersion => _migrations.length;

  /// Opens (and creates or migrates) the database.
  ///
  /// [factory] is platform specific: sqflite on Android/iOS, the WebAssembly
  /// build on web, and the FFI build in tests ([inMemoryDatabasePath]).
  ///
  /// [version] is only for tests that check upgrades from older schemas.
  static Future<AppDatabase> open(DatabaseFactory factory, String path, {int? version}) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version ?? schemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) => _migrate(db, 0, version),
        onUpgrade: _migrate,
      ),
    );
    return AppDatabase._(db);
  }

  static Future<void> _migrate(Database db, int from, int to) async {
    for (var v = from; v < to; v++) {
      final batch = db.batch();
      for (final sql in _migrations[v]) {
        batch.execute(sql);
      }
      await batch.commit(noResult: true);
    }
  }

  Future<void> close() => db.close();

  // ------------------------------------------------------------ content meta

  Future<String?> meta(String key) async {
    final rows = await db.query('content_meta', where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> setMeta(String key, String value) => db.insert('content_meta', {
    'key': key,
    'value': value,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}
