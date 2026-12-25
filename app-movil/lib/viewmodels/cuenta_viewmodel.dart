import 'package:flutter/foundation.dart';
import '../data/models/modelos.dart';
import '../data/repositories/cuenta_repository.dart';

/// Balance, facturas y pagos del cliente (HU-02, HU-03, HU-04, HU-05).
class CuentaViewModel extends ChangeNotifier {
  final CuentaRepository repo;
  CuentaViewModel(this.repo);

  Cliente get cliente => repo.cliente;
  Contrato get contrato => repo.contrato;
  List<Factura> get facturas => repo.facturas;
  List<Pago> get pagos => List.unmodifiable(repo.pagos.reversed);

  double get balance => facturas
      .where((f) => f.estado != EstadoFactura.pagada)
      .fold(0, (s, f) => s + f.monto);

  Factura? get proximaFactura {
    final p = facturas.where((f) => f.estado != EstadoFactura.pagada);
    return p.isEmpty ? null : p.first;
  }

  Pago? pagoDe(Factura f) {
    final l = repo.pagos.where((p) => p.idFactura == f.id);
    return l.isEmpty ? null : l.last;
  }

  /// Registra el pago en estado PENDIENTE; la oficina lo valida desde el panel.
  Future<Pago> reportarPago({required Factura factura, required String banco,
      required String referencia, required double monto}) async {
    await Future.delayed(const Duration(milliseconds: 700));
    final pago = Pago(id: repo.pagos.length + 1, idFactura: factura.id,
        monto: monto, banco: banco, referencia: referencia.trim().toUpperCase(),
        reportado: DateTime.now());
    repo.pagos.add(pago);
    notifyListeners();
    return pago;
  }
}
