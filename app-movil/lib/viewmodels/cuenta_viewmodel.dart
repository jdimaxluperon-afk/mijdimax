import 'package:flutter/foundation.dart';
import '../data/models/modelos.dart';
import '../data/repositories/cuenta_repository.dart';

/// Balance, facturas y pagos del cliente leídos de la BD (HU-02 a HU-05).
class CuentaViewModel extends ChangeNotifier {
  final CuentaRepository repo;
  CuentaViewModel(this.repo);

  Cliente? cliente;
  Contrato? contrato;
  List<Factura> facturas = [];
  List<Pago> pagos = [];
  bool cargando = false;
  String? error;

  /// READ: carga los datos de la cuenta desde la base de datos.
  Future<void> cargar() async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      cliente = await repo.cliente();
      contrato = await repo.contrato();
      facturas = await repo.facturas();
      pagos = await repo.pagos();
    } catch (e) {
      error = 'No se pudieron cargar tus datos. Desliza hacia abajo para reintentar.';
    }
    cargando = false;
    notifyListeners();
  }

  double get balance => facturas
      .where((f) => f.estado != EstadoFactura.pagada)
      .fold(0, (s, f) => s + f.monto);

  Factura? get proximaFactura {
    final p = facturas.where((f) => f.estado != EstadoFactura.pagada);
    return p.isEmpty ? null : p.last;
  }

  Pago? pagoDe(Factura f) {
    final l = pagos.where((p) => p.idFactura == f.id);
    return l.isEmpty ? null : l.last;
  }

  /// CREATE: guarda el pago en la BD y recarga la información.
  Future<Pago> reportarPago({required Factura factura, required String banco,
      required String referencia, required double monto,
      required Uint8List comprobante}) async {
    final pago = await repo.crearPago(idFactura: factura.id, banco: banco,
        referencia: referencia, monto: monto, comprobante: comprobante);
    await cargar();
    return pago;
  }

  /// DELETE: cancela un pago que aún está en revisión.
  Future<void> cancelarPago(Pago pago) async {
    await repo.cancelarPago(pago.id);
    await cargar();
  }
}
