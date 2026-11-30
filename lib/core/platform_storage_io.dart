import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../data/database.dart';
import '../services/media_file_store.dart';
import '../services/media_file_store_io.dart';

/// Android / iOS: native SQLite and a private media folder.
Future<(AppDatabase, MediaFileStore?)> openPlatformStorage() async {
  final dbPath = p.join(await getDatabasesPath(), AppDatabase.fileName);
  final database = await AppDatabase.open(databaseFactory, dbPath);
  final support = await getApplicationSupportDirectory();
  final store = IoMediaFileStore(Directory(p.join(support.path, 'media')));
  return (database, store);
}
