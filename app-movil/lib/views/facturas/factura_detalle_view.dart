import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formato.dart';
import '../../data/models/modelos.dart';
import '../../viewmodels/cuenta_viewmodel.dart';
import '../../widgets/boton_primario.dart';
import '../../widgets/estado_chip.dart';
import '../pagos/reportar_pago_view.dart';

/// Pantalla 4 – Detalle de una factura y su pago (HU-03, HU-05).
class FacturaDetalleView extends StatelessWidget {
  final Factura factura;
  const FacturaDetalleView({super.key, required this.factura});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CuentaViewModel>();
    final pago = vm.pagoDe(factura);
    final puedePagar = factura.estado != EstadoFactura.pagada &&
        (pago == null || pago.estado == EstadoPago.rechazado);
    return Scaffold(
      appBar: AppBar(title: Text(periodo(factura.periodo))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              _fila('Contrato', vm.contrato.numero),
              _fila('Plan', vm.contrato.plan),
              _fila('Emitida', fecha(factura.emision)),
              _fila('Vence', fecha(factura.vencimiento)),
              const Divider(),
              _fila('Monto', rd(factura.monto), negrita: true),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Estado'), EstadoChip.factura(factura.estado)]),
            ]),
          ),
        ),
        if (pago != null) ...[
          const SizedBox(height: 12),
          const Text('Pago reportado', style: TextStyle(fontWeight: FontWeight.w600)),
          Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text('${pago.banco} · ${pago.referencia}'),
              subtitle: Text('${rd(pago.monto)} · ${fecha(pago.reportado)}'
                  '${pago.motivoRechazo == null ? '' : '\n${pago.motivoRechazo}'}'),
              trailing: EstadoChip.pago(pago.estado),
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (puedePagar)
          BotonPrimario(texto: 'Reportar pago', icono: Icons.upload_file,
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ReportarPagoView(factura: factura)))),
      ]),
    );
  }

  Widget _fila(String a, String b, {bool negrita = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(a, style: TextStyle(color: Colors.grey.shade700)),
          Text(b, style: TextStyle(fontWeight: negrita ? FontWeight.bold : null,
              fontSize: negrita ? 18 : null)),
        ]),
      );
}
