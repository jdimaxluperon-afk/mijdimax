import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/rutas.dart';
import '../../core/utils/formato.dart';
import '../../data/models/modelos.dart';
import '../../viewmodels/averias_viewmodel.dart';
import '../../widgets/estado_chip.dart';
import '../../widgets/tarjeta_item.dart';

/// Pantalla 6 – Mis averías y su seguimiento (HU-07).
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
      body: vm.averias.isEmpty
          ? const Center(child: Text('No tienes averías reportadas'))
          : ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), children: [
              for (final a in vm.averias)
                TarjetaItem(
                  icono: Icons.build_outlined,
                  titulo: '${a.numeroCaso} · ${a.tipo}',
                  subtitulo: '${a.descripcion}\nReportada ${fecha(a.reportada)}',
                  trailing: EstadoChip.averia(a.estado),
                  onTap: () => _detalle(context, a),
                ),
            ]),
    );
  }

  void _detalle(BuildContext context, Averia a) {
    showModalBottomSheet(context: context, showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Caso ${a.numeroCaso}', style: const TextStyle(fontSize: 18,
              fontWeight: FontWeight.bold)),
          Text(a.descripcion),
          const SizedBox(height: 12),
          if (a.seguimientos.isEmpty)
            const Text('Tu caso fue recibido. Pronto un agente lo atenderá.'),
          for (final s in a.seguimientos)
            ListTile(contentPadding: EdgeInsets.zero,
                leading: EstadoChip.averia(s.estado),
                title: Text(s.nota), subtitle: Text(fecha(s.fecha))),
        ]),
      ),
    );
  }
}
