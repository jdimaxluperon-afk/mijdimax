// Selecciona la implementación de SQLite según la plataforma:
// Android/iOS usan sqflite nativo; la versión web usa SQLite en WebAssembly.
export 'db_factory_stub.dart' if (dart.library.js_interop) 'db_factory_web.dart';
