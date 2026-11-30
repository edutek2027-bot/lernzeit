import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../data/database.dart';
import '../services/media_file_store.dart';

/// Web: SQLite compiled to WebAssembly (stored in IndexedDB). There is no
/// file system, so story audio is streamed instead of downloaded.
Future<(AppDatabase, MediaFileStore?)> openPlatformStorage() async {
  final database = await AppDatabase.open(databaseFactoryFfiWeb, AppDatabase.fileName);
  return (database, null);
}
