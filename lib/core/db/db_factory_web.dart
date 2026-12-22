import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Web (Safari, Chrome): SQLite preko WebAssembly-ja, podaci u IndexedDB.
/// Fajlove sqlite3.wasm i sqflite_sw.js u folder web/ dodaje komanda
/// `dart run sqflite_common_ffi_web:setup`.
void configureDatabaseFactory() {
  databaseFactory = databaseFactoryFfiWeb;
}
