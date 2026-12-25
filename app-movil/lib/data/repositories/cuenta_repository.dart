import 'dart:typed_data';
import 'package:sqflite/sqflite.dart';
import '../db/app_database.dart';
import '../models/modelos.dart';

/// Error de negocio con un mensaje para mostrar al usuario.
class RepoException implements Exception {
  final String mensaje;
  const RepoException(this.mensaje);
  @override
  String toString() => mensaje;
}

/// Acceso a los datos del cliente en la base de datos SQLite (CRUD).
class CuentaRepository {
  static const codigoDemo = '123456';
  static const bancos = ['Banco Popular', 'Banreservas', 'BHD', 'Scotiabank',
    'Asociación Cibao'];

  final AppDatabase base;
  CuentaRepository(this.base);

  int? _idContrato; // contrato de la sesión activa
  int get idContrato => _idContrato ?? (throw const RepoException('Sesión no iniciada'));

  // ---------- Sesión ----------
  /// READ: busca el contrato por número (HU-01).
  Future<bool> buscarContrato(String numero) async {
    final db = await base.db;
    final r = await db.query('contratos', columns: ['id_contrato'],
        where: 'UPPER(numero) = ?', whereArgs: [numero.trim().toUpperCase()]);
    if (r.isEmpty) return false;
    _idContrato = r.first['id_contrato'] as int;
    return true;
  }

  void cerrarSesion() => _idContrato = null;

  // ---------- Cuenta ----------
  Future<Contrato> contrato() async {
    final db = await base.db;
    final r = await db.rawQuery('''
      SELECT c.id_contrato, c.numero, c.estado, p.nombre AS plan, p.velocidad_mbps
      FROM contratos c JOIN planes p ON p.id_plan = c.id_plan
      WHERE c.id_contrato = ?''', [idContrato]);
    return Contrato.fromMap(r.first);
  }

  Future<Cliente> cliente() async {
    final db = await base.db;
    final r = await db.rawQuery('''
      SELECT cl.* FROM clientes cl JOIN contratos c ON c.id_cliente = cl.id_cliente
      WHERE c.id_contrato = ?''', [idContrato]);
    return Cliente.fromMap(r.first);
  }

  /// READ: facturas del contrato, la más reciente primero (HU-03).
  Future<List<Factura>> facturas() async {
    final db = await base.db;
    // UPDATE automático: una factura pendiente cuya fecha límite ya pasó queda VENCIDA.
    await db.rawUpdate('''UPDATE facturas SET estado = 'VENCIDA'
        WHERE estado = 'PENDIENTE' AND fecha_vencimiento < date('now','localtime')''');
    final r = await db.query('facturas', where: 'id_contrato = ?',
        whereArgs: [idContrato], orderBy: 'periodo DESC');
    return r.map(Factura.fromMap).toList();
  }

  // ---------- Pagos ----------
  /// READ: pagos de las facturas del contrato (HU-05).
  Future<List<Pago>> pagos() async {
    final db = await base.db;
    final r = await db.rawQuery('''
      SELECT p.* FROM pagos p JOIN facturas f ON f.id_factura = p.id_factura
      WHERE f.id_contrato = ? ORDER BY p.id_pago''', [idContrato]);
    return r.map(Pago.fromMap).toList();
  }

  /// CREATE: registra un pago en estado PENDIENTE (HU-04).
  Future<Pago> crearPago({required int idFactura, required String banco,
      required String referencia, required double monto,
      required Uint8List comprobante}) async {
    final db = await base.db;
    final ref = referencia.trim().toUpperCase();
    final dup = await db.query('pagos', where: 'referencia = ? AND estado <> ?',
        whereArgs: [ref, 'RECHAZADO']);
    if (dup.isNotEmpty) {
      throw const RepoException('Ya existe un pago con esa referencia');
    }
    if (comprobante.isEmpty) throw const RepoException('Adjunte la foto del comprobante');
    if (comprobante.length > 5 * 1024 * 1024) {
      throw const RepoException('La foto pesa más de 5 MB; tome otra con menos calidad');
    }
    final id = await db.insert('pagos', {
      'comprobante': comprobante,
      'id_factura': idFactura, 'monto': monto, 'banco': banco,
      'referencia': ref,
      'ruta_comprobante': 'comprobantes/${DateTime.now().millisecondsSinceEpoch}.jpg',
      'reportado_en': _ahora(),
    });
    final r = await db.query('pagos', where: 'id_pago = ?', whereArgs: [id]);
    return Pago.fromMap(r.first);
  }

  /// DELETE: el cliente cancela un pago que todavía no se ha validado.
  Future<void> cancelarPago(int idPago) async {
    final db = await base.db;
    final n = await db.delete('pagos', where: 'id_pago = ? AND estado = ?',
        whereArgs: [idPago, 'PENDIENTE']);
    if (n == 0) throw const RepoException('Solo se pueden cancelar pagos en revisión');
  }

  // ---------- Averías ----------
  Future<List<TipoAveria>> tiposAveria() async {
    final db = await base.db;
    final r = await db.query('tipos_averia', orderBy: 'id_tipo');
    return [for (final m in r) TipoAveria(m['id_tipo'] as int, m['nombre'] as String)];
  }

  /// READ: averías del contrato con su historial (HU-07).
  Future<List<Averia>> averias() async {
    final db = await base.db;
    final r = await db.rawQuery('''
      SELECT a.*, t.nombre AS tipo FROM averias a
      JOIN tipos_averia t ON t.id_tipo = a.id_tipo
      WHERE a.id_contrato = ? ORDER BY a.reportada_en DESC''', [idContrato]);
    final lista = <Averia>[];
    for (final m in r) {
      final s = await db.query('seguimientos_averia', where: 'id_averia = ?',
          whereArgs: [m['id_averia']], orderBy: 'registrado_en');
      lista.add(Averia(
        id: m['id_averia'] as int, idTipo: m['id_tipo'] as int,
        numeroCaso: m['numero_caso'] as String, tipo: m['tipo'] as String,
        descripcion: m['descripcion'] as String,
        reportada: DateTime.parse((m['reportada_en'] as String).replaceFirst(' ', 'T')),
        estado: estadoAveria(m['estado'] as String),
        seguimientos: [for (final x in s) Seguimiento(
            DateTime.parse((x['registrado_en'] as String).replaceFirst(' ', 'T')),
            estadoAveria(x['estado'] as String), (x['nota'] as String?) ?? '')],
      ));
    }
    return lista;
  }

  /// CREATE: registra una avería nueva con número de caso consecutivo (HU-06).
  Future<Averia> crearAveria(int idTipo, String descripcion) async {
    final db = await base.db;
    final id = await db.transaction((txn) async {
      final max = Sqflite.firstIntValue(
              await txn.rawQuery('SELECT COALESCE(MAX(id_averia),0) FROM averias')) ?? 0;
      final caso = 'AV-${(101 + max).toString().padLeft(6, '0')}';
      return txn.insert('averias', {
        'numero_caso': caso, 'id_contrato': idContrato, 'id_tipo': idTipo,
        'descripcion': descripcion.trim(), 'reportada_en': _ahora(),
      });
    });
    return (await averias()).firstWhere((a) => a.id == id);
  }

  /// UPDATE: corrige el tipo o la descripción mientras esté ABIERTA.
  Future<void> actualizarAveria(int id, int idTipo, String descripcion) async {
    final db = await base.db;
    final n = await db.update('averias',
        {'id_tipo': idTipo, 'descripcion': descripcion.trim()},
        where: 'id_averia = ? AND estado = ?', whereArgs: [id, 'ABIERTA']);
    if (n == 0) throw const RepoException('La avería ya está siendo atendida');
  }

  /// DELETE: el cliente elimina una avería que reportó por error (solo ABIERTA).
  Future<void> eliminarAveria(int id) async {
    final db = await base.db;
    final n = await db.delete('averias', where: 'id_averia = ? AND estado = ?',
        whereArgs: [id, 'ABIERTA']);
    if (n == 0) throw const RepoException('La avería ya está siendo atendida');
  }

  String _ahora() => DateTime.now().toIso8601String().substring(0, 19).replaceFirst('T', ' ');
}
