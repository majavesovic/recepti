// Bira implementaciju SQLite baze: na webu WebAssembly, na mobilnom nativna.
export 'db_factory_stub.dart' if (dart.library.js_interop) 'db_factory_web.dart';
