/// Where downloaded media files live. Implemented with `dart:io` on mobile
/// (see media_file_store_io.dart); there is no implementation on web.
abstract class MediaFileStore {
  /// Absolute path of a stored file, for the audio player.
  String pathFor(String name);

  Future<bool> exists(String name);

  /// Writes [bytes] to [name] atomically (temporary file, then rename).
  Future<void> write(String name, Stream<List<int>> bytes);

  Future<void> delete(String name);
}
