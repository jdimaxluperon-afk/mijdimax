import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/rutas.dart';
import '../../core/utils/formato.dart';
import '../../data/models/modelos.dart';
import '../../viewmodels/averias_viewmodel.dart';
import '../../widgets/estado_carga.dart';
import '../../widgets/estado_chip.dart';
import '../../widgets/tarjeta_item.dart';
import 'nueva_averia_view.dart';

/// Pantalla 6 – Mis averías: lista leída de la BD, con editar y eliminar (HU-07).
class AveriasView extends StatelessWidget {
  const AveriasView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AveriasViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Mis averías')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, Rutas.nuevaAveria),
        icon: const Icon(Icons.add),
        label: const Text('Reportar avería'),
      ),
      body: EstadoCarga(
        cargando: vm.cargando, error: vm.error, vacio: vm.averias.isEmpty,
        mensajeVacio: 'No tienes averías reportadas.\nSi algo falla, toca «Reportar avería».',
        iconoVacio: Icons.check_circle_outline, onReintentar: vm.cargar,
        child: RefreshIndicator(
          onRefresh: vm.cargar,
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), children: [
            for (final a in vm.averias)
              TarjetaItem(
                icono: Icons.build_outlined,
                titulo: '${a.numeroCaso} · ${a.tipo}',
                subtitulo: '${a.descripcion}\nReportada ${fecha(a.reportada)}',
                trailing: EstadoChip.averia(a.estado),
                onTap: () => _detalle(context, vm, a),
              ),
          ]),
        ),
      ),
    );
  }

  void _detalle(BuildContext context, AveriasViewModel vm, Averia a) {
    showModalBottomSheet(context: context, showDragHandle: true,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('Caso ${a.numeroCaso}', style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold))),
            EstadoChip.averia(a.estado),
          ]),
          Text('${a.tipo} · ${fecha(a.reportada)}',
              style: TextStyle(color: Colors.grey.shade700)),
          const SizedBox(height: 8),
          Text(a.descripcion),
          const SizedBox(height: 12),
          if (a.seguimientos.isEmpty)
            const Text('Tu caso fue recibido. Pronto un agente lo atenderá.'),
          for (final s in a.seguimientos)
            ListTile(contentPadding: EdgeInsets.zero,
                leading: EstadoChip.averia(s.estado),
                title: Text(s.nota), subtitle: Text(fecha(s.fecha))),
          if (a.editable) ...[
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(sheet);
                  Navigator.push(context, MaterialPageRoute(
                      builder: (_) => NuevaAveriaView(existente: a)));
                },
                icon: const Icon(Icons.edit_outlined), label: const Text('Editar'))),
              const SizedBox(width: 12),
              Expanded(child: OutlinedButton.icon(
                onPressed: () async {
                  Navigator.pop(sheet);
                  await _eliminar(context, vm, a);
                },
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                icon: const Icon(Icons.delete_outline), label: const Text('Eliminar'))),
            ]),
          ],
        ]),
      ),
    );
  }

  /// DELETE con confirmación.
  Future<void> _eliminar(BuildContext context, AveriasViewModel vm, Averia a) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('¿Eliminar avería?'),
      content: Text('Se eliminará el caso ${a.numeroCaso}. Esta acción no se puede deshacer.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('No')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Eliminar')),
      ],
    ));
    if (ok != true || !context.mounted) return;
    final msg = ScaffoldMessenger.of(context);
    try {
      await vm.eliminar(a);
      msg.showSnackBar(SnackBar(content: Text('Caso ${a.numeroCaso} eliminado')));
    } catch (e) {
      msg.showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}
