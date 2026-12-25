import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mijdimax/data/db/app_database.dart';
import 'package:mijdimax/data/models/modelos.dart';
import 'package:mijdimax/data/repositories/cuenta_repository.dart';

/// Pruebas de extremo a extremo de la capa de datos contra SQLite real.
void main() {
  late CuentaRepository repo;
  late AppDatabase base;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  setUp(() async {
    base = AppDatabase(rutaPersonalizada: inMemoryDatabasePath);
    repo = CuentaRepository(base);
    expect(await repo.buscarContrato('c-10001'), isTrue);
  });

  tearDown(() => base.cerrar());

  test('READ: datos de la cuenta y facturas desde la BD', () async {
    expect((await repo.cliente()).nombre, 'Ana Martínez');
    expect((await repo.contrato()).plan, 'Hogar 100');
    final f = await repo.facturas();
    expect(f.length, 3);
    expect(f.first.periodo, '2026-12');
  });

  test('Una factura pendiente con fecha vencida pasa a VENCIDA', () async {
    final f = await repo.facturas();
    final dic = f.firstWhere((x) => x.periodo == '2026-12');
    final vencio = dic.vencimiento.isBefore(DateTime.now());
    expect(dic.estado, vencio ? EstadoFactura.vencida : EstadoFactura.pendiente);
  });

  test('Contrato inexistente no inicia sesión', () async {
    expect(await repo.buscarContrato('C-99999'), isFalse);
  });

  test('CRUD completo de averías', () async {
    final tipos = await repo.tiposAveria();
    final antes = (await repo.averias()).length;
    // CREATE
    final a = await repo.crearAveria(tipos.first.id, 'No hay internet en toda la casa');
    expect(a.numeroCaso, startsWith('AV-'));
    expect((await repo.averias()).length, antes + 1);
    // UPDATE
    await repo.actualizarAveria(a.id, tipos[1].id, 'Ahora funciona pero muy lento');
    final editada = (await repo.averias()).firstWhere((x) => x.id == a.id);
    expect(editada.tipo, tipos[1].nombre);
    // DELETE
    await repo.eliminarAveria(a.id);
    expect((await repo.averias()).any((x) => x.id == a.id), isFalse);
  });

  test('No se puede editar ni eliminar una avería ya atendida', () async {
    final resuelta = (await repo.averias())
        .firstWhere((x) => x.estado == EstadoAveria.resuelta);
    expect(() => repo.eliminarAveria(resuelta.id), throwsA(isA<RepoException>()));
  });

  test('CREATE y DELETE de pagos con validación de referencia duplicada', () async {
    final pendiente = (await repo.facturas())
        .firstWhere((f) => f.estado != EstadoFactura.pagada);
    final foto = Uint8List.fromList(List.filled(2048, 7));
    final p = await repo.crearPago(idFactura: pendiente.id, banco: 'BHD',
        referencia: 'trx-123456', monto: 1650, comprobante: foto);
    expect(p.comprobante?.length, 2048); // la foto quedó guardada en la BD
    expect(p.estado, EstadoPago.pendiente);
    expect(p.referencia, 'TRX-123456');
    expect(() => repo.crearPago(idFactura: pendiente.id, banco: 'BHD',
        referencia: 'TRX-123456', monto: 1650, comprobante: foto),
        throwsA(isA<RepoException>()));
    expect(() => repo.crearPago(idFactura: pendiente.id, banco: 'BHD',
        referencia: 'TRX-999999', monto: 1650, comprobante: Uint8List(0)),
        throwsA(isA<RepoException>()));
    await repo.cancelarPago(p.id);
    expect((await repo.pagos()).any((x) => x.id == p.id), isFalse);
  });
}
