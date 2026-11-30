// Picks the right database and file storage for the platform at compile time.
export 'platform_storage_io.dart' if (dart.library.js_interop) 'platform_storage_web.dart';
