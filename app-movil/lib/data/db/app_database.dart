import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'db_factory.dart';

/// Base de datos local SQLite de la app (mismo modelo que PostgreSQL, Semana 4).
/// Las tablas del personal (roles, usuarios) viven solo en el servidor/panel web.
class AppDatabase {
  static const nombre = 'mijdimax.db';
  static const version = 2; // v2: foto del comprobante guardada en la BD
  Database? _db;

  /// Permite inyectar otra ruta (por ejemplo, ":memory:" en las pruebas).
  final String? rutaPersonalizada;
  AppDatabase({this.rutaPersonalizada});

  Future<Database> get db async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    await configurarFabricaBD();
    final ruta = rutaPersonalizada ??
        p.join(await databaseFactory.getDatabasesPath(), nombre);
    return databaseFactory.openDatabase(ruta,
        options: OpenDatabaseOptions(
          version: version,
          onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: (db, _) async {
            final b = db.batch();
            for (final s in _esquema) {
              b.execute(s);
            }
            for (final s in _datosSemilla) {
              b.execute(s);
            }
            await b.commit(noResult: true);
          },
          // Quien ya tenía la v1 instalada conserva sus datos: solo se agrega la columna.
          onUpgrade: (db, anterior, nueva) async {
            if (anterior < 2) {
              await db.execute('ALTER TABLE pagos ADD COLUMN comprobante BLOB');
            }
          },
        ));
  }

  Future<void> cerrar() async {
    await _db?.close();
    _db = null;
  }

  static const _esquema = [
    '''CREATE TABLE planes (
      id_plan INTEGER PRIMARY KEY AUTOINCREMENT,
      nombre TEXT NOT NULL UNIQUE,
      velocidad_mbps INTEGER NOT NULL CHECK (velocidad_mbps > 0),
      precio_mensual REAL NOT NULL CHECK (precio_mensual > 0))''',
    '''CREATE TABLE clientes (
      id_cliente INTEGER PRIMARY KEY AUTOINCREMENT,
      cedula TEXT NOT NULL UNIQUE,
      nombre TEXT NOT NULL,
      telefono TEXT NOT NULL,
      correo TEXT,
      direccion TEXT NOT NULL,
      creado_en TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)''',
    '''CREATE TABLE contratos (
      id_contrato INTEGER PRIMARY KEY AUTOINCREMENT,
      numero TEXT NOT NULL UNIQUE,
      id_cliente INTEGER NOT NULL REFERENCES clientes(id_cliente),
      id_plan INTEGER NOT NULL REFERENCES planes(id_plan),
      fecha_inicio TEXT NOT NULL,
      estado TEXT NOT NULL DEFAULT 'ACTIVO'
        CHECK (estado IN ('ACTIVO','SUSPENDIDO','CANCELADO')))''',
    '''CREATE TABLE facturas (
      id_factura INTEGER PRIMARY KEY AUTOINCREMENT,
      id_contrato INTEGER NOT NULL REFERENCES contratos(id_contrato),
      periodo TEXT NOT NULL,
      monto REAL NOT NULL CHECK (monto >= 0),
      fecha_emision TEXT NOT NULL,
      fecha_vencimiento TEXT NOT NULL,
      estado TEXT NOT NULL DEFAULT 'PENDIENTE'
        CHECK (estado IN ('PENDIENTE','PAGADA','VENCIDA')),
      UNIQUE (id_contrato, periodo))''',
    '''CREATE TABLE pagos (
      id_pago INTEGER PRIMARY KEY AUTOINCREMENT,
      id_factura INTEGER NOT NULL REFERENCES facturas(id_factura),
      monto REAL NOT NULL CHECK (monto > 0),
      banco TEXT NOT NULL,
      referencia TEXT NOT NULL CHECK (length(referencia) BETWEEN 4 AND 40),
      ruta_comprobante TEXT NOT NULL,
      comprobante BLOB,
      estado TEXT NOT NULL DEFAULT 'PENDIENTE'
        CHECK (estado IN ('PENDIENTE','APROBADO','RECHAZADO')),
      motivo_rechazo TEXT,
      reportado_en TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)''',
    '''CREATE TABLE tipos_averia (
      id_tipo INTEGER PRIMARY KEY AUTOINCREMENT,
      nombre TEXT NOT NULL UNIQUE)''',
    '''CREATE TABLE averias (
      id_averia INTEGER PRIMARY KEY AUTOINCREMENT,
      numero_caso TEXT NOT NULL UNIQUE,
      id_contrato INTEGER NOT NULL REFERENCES contratos(id_contrato),
      id_tipo INTEGER NOT NULL REFERENCES tipos_averia(id_tipo),
      descripcion TEXT NOT NULL CHECK (length(descripcion) BETWEEN 10 AND 500),
      estado TEXT NOT NULL DEFAULT 'ABIERTA'
        CHECK (estado IN ('ABIERTA','EN_PROCESO','RESUELTA')),
      reportada_en TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)''',
    '''CREATE TABLE seguimientos_averia (
      id_seguimiento INTEGER PRIMARY KEY AUTOINCREMENT,
      id_averia INTEGER NOT NULL REFERENCES averias(id_averia) ON DELETE CASCADE,
      estado TEXT NOT NULL CHECK (estado IN ('ABIERTA','EN_PROCESO','RESUELTA')),
      nota TEXT,
      registrado_en TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)''',
  ];

  static const _datosSemilla = [
    "INSERT INTO planes (nombre, velocidad_mbps, precio_mensual) VALUES "
        "('Hogar 50',50,1200),('Hogar 100',100,1650),('Hogar 200',200,2200)",
    "INSERT INTO clientes (cedula, nombre, telefono, correo, direccion) VALUES "
        "('031-0000001-1','Ana Martínez','809-555-0101','ana.m@correo.test','C/ Principal #12, Santiago'),"
        "('031-0000002-2','Pedro Gómez','829-555-0102',NULL,'Av. Central #45, Santiago'),"
        "('031-0000003-3','Rosa Jiménez','849-555-0103','rosa.j@correo.test','C/ 5 #8, Luperón')",
    "INSERT INTO contratos (numero, id_cliente, id_plan, fecha_inicio, estado) VALUES "
        "('C-10001',1,2,'2025-03-01','ACTIVO'),('C-10002',2,1,'2025-07-15','SUSPENDIDO'),"
        "('C-10003',3,3,'2026-01-10','ACTIVO')",
    "INSERT INTO facturas (id_contrato, periodo, monto, fecha_emision, fecha_vencimiento, estado) VALUES "
        "(1,'2026-10',1650,'2026-10-01','2026-10-15','PAGADA'),"
        "(1,'2026-11',1650,'2026-11-01','2026-11-15','PAGADA'),"
        "(1,'2026-12',1650,'2026-12-01','2026-12-15','PENDIENTE'),"
        "(2,'2026-11',1200,'2026-11-01','2026-11-15','VENCIDA'),"
        "(3,'2026-12',2200,'2026-12-01','2026-12-15','PENDIENTE')",
    "INSERT INTO pagos (id_factura, monto, banco, referencia, ruta_comprobante, estado, motivo_rechazo, reportado_en) VALUES "
        "(2,1650,'Banco Popular','TRX-884512','comprobantes/c10001-2026-11.jpg','APROBADO',NULL,'2026-11-09 10:00'),"
        "(4,1200,'BHD','TRX-771203','comprobantes/c10002-2026-11.jpg','RECHAZADO','La foto no se lee; vuelva a subirla','2026-11-19 09:30'),"
        "(5,2200,'Banreservas','TRX-552310','comprobantes/c10003-2026-12.jpg','PENDIENTE',NULL,'2026-12-10 16:45')",
    "INSERT INTO tipos_averia (nombre) VALUES ('Sin internet'),('Internet lento'),"
        "('Conexión intermitente'),('Otro')",
    "INSERT INTO averias (numero_caso, id_contrato, id_tipo, descripcion, estado, reportada_en) VALUES "
        "('AV-000101',1,2,'La velocidad baja mucho en la noche','RESUELTA','2026-11-02 19:10'),"
        "('AV-000102',3,1,'No tengo internet desde ayer, la luz roja del equipo parpadea','EN_PROCESO','2026-12-18 08:20'),"
        "('AV-000103',1,3,'Se desconecta cada cierto tiempo','ABIERTA','2026-12-20 14:05')",
    "INSERT INTO seguimientos_averia (id_averia, estado, nota, registrado_en) VALUES "
        "(1,'EN_PROCESO','Se revisó la señal; se programó visita','2026-11-03 09:00'),"
        "(1,'RESUELTA','Se cambió el conector de fibra','2026-11-04 15:30'),"
        "(2,'EN_PROCESO','Técnico asignado para hoy en la tarde','2026-12-18 10:00')",
  ];
}
