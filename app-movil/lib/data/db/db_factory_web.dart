import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// En la versión web (demo) SQLite corre en WebAssembly y guarda en IndexedDB.
Future<void> configurarFabricaBD() async {
  databaseFactory = databaseFactoryFfiWeb;
}
