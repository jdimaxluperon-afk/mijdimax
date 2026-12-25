import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formato.dart';
import '../../viewmodels/cuenta_viewmodel.dart';
import '../../widgets/estado_carga.dart';
import '../../widgets/estado_chip.dart';
import '../../widgets/tarjeta_item.dart';
import 'factura_detalle_view.dart';

/// Pantalla 3 – Lista de facturas del contrato (HU-03).
class FacturasView extends StatelessWidget {
  const FacturasView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CuentaViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Mis facturas')),
      body: EstadoCarga(
        cargando: vm.cargando, error: vm.error, vacio: vm.facturas.isEmpty,
        mensajeVacio: 'No tienes facturas registradas', onReintentar: vm.cargar,
        child: RefreshIndicator(
          onRefresh: vm.cargar,
          child: ListView(padding: const EdgeInsets.all(16), children: [
        for (final f in vm.facturas)
          TarjetaItem(
            icono: Icons.receipt_long,
            titulo: periodo(f.periodo),
            subtitulo: '${rd(f.monto)} · vence ${fecha(f.vencimiento)}',
            trailing: EstadoChip.factura(f.estado),
            onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => FacturaDetalleView(factura: f))),
          ),
      ]))),
    );
  }
}
