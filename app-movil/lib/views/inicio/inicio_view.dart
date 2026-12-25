import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formato.dart';
import '../../data/models/modelos.dart';
import '../../viewmodels/cuenta_viewmodel.dart';
import '../../widgets/estado_carga.dart';
import '../../widgets/estado_chip.dart';
import '../facturas/factura_detalle_view.dart';

/// Pantalla 2 – Inicio: balance, estado del servicio y accesos rápidos (HU-02).
class InicioView extends StatelessWidget {
  final void Function(int) onIrA;
  const InicioView({super.key, required this.onIrA});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CuentaViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('MiJDIMAX')),
      body: EstadoCarga(
        cargando: vm.cargando, error: vm.error, vacio: vm.cliente == null,
        mensajeVacio: 'Cargando tu cuenta…', onReintentar: vm.cargar,
        child: vm.cliente == null ? const SizedBox() : RefreshIndicator(
          onRefresh: vm.cargar, child: _contenido(context, vm)),
      ),
    );
  }

  Widget _contenido(BuildContext context, CuentaViewModel vm) {
    final c = vm.contrato!;
    final activo = c.estado == EstadoContrato.activo;
    final prox = vm.proximaFactura;
    return ListView(padding: const EdgeInsets.all(16), children: [
        Text('Hola, ${vm.cliente!.nombre.split(' ').first}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text('Contrato ${c.numero} · ${c.plan} (${c.velocidadMbps} Mbps)'),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppTheme.primario, AppTheme.secundario]),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Balance pendiente', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 4),
            Text(rd(vm.balance), style: const TextStyle(color: Colors.white,
                fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(prox == null ? 'Estás al día'
                : prox.estado == EstadoFactura.vencida
                    ? 'Venció el ${fecha(prox.vencimiento)} – paga para evitar la suspensión'
                    : 'Vence el ${fecha(prox.vencimiento)}',
                style: const TextStyle(color: Colors.white)),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          const Text('Estado del servicio: '),
          activo ? const EstadoChip('Activo', Colors.green)
                 : const EstadoChip('Suspendido', Colors.red),
        ]),
        const SizedBox(height: 20),
        const Text('¿Qué deseas hacer?', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, mainAxisSpacing: 10,
          crossAxisSpacing: 10, childAspectRatio: 1.6,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _Acceso(Icons.payments_outlined, 'Reportar pago', prox == null ? null :
                () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => FacturaDetalleView(factura: prox)))),
            _Acceso(Icons.receipt_long, 'Mis facturas', () => onIrA(1)),
            _Acceso(Icons.report_problem_outlined, 'Reportar avería', () => onIrA(2)),
            _Acceso(Icons.person_outline, 'Mi perfil', () => onIrA(3)),
          ],
        ),
      ]);
  }
}

class _Acceso extends StatelessWidget {
  final IconData icono;
  final String texto;
  final VoidCallback? onTap;
  const _Acceso(this.icono, this.texto, this.onTap);

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icono, size: 30, color: AppTheme.primario),
            const SizedBox(height: 6),
            Text(texto, style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
        ),
      );
}
