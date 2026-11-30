import 'dart:io';

import 'package:path/path.dart' as p;

import 'media_file_store.dart';

/// Stores media in a private directory on the device.
class IoMediaFileStore implements MediaFileStore {
  IoMediaFileStore(this.directory);

  final Directory directory;

  @override
  String pathFor(String name) => p.join(directory.path, p.basename(name));

  @override
  Future<bool> exists(String name) => File(pathFor(name)).exists();

  @override
  Future<void> write(String name, Stream<List<int>> bytes) async {
    await directory.create(recursive: true);
    final target = File(pathFor(name));
    final temp = File('${target.path}.part');
    final sink = temp.openWrite();
    try {
      await sink.addStream(bytes);
      await sink.close();
    } catch (_) {
      await sink.close();
      if (await temp.exists()) await temp.delete();
      rethrow;
    }
    await temp.rename(target.path);
  }

  @override
  Future<void> delete(String name) async {
    for (final f in [File(pathFor(name)), File('${pathFor(name)}.part')]) {
      if (await f.exists()) await f.delete();
    }
  }
}
