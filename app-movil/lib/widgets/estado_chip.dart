import 'package:flutter/material.dart';
import '../data/models/modelos.dart';

/// Indicador de estado con color (facturas, pagos, averías y servicio).
class EstadoChip extends StatelessWidget {
  final String texto;
  final Color color;
  const EstadoChip(this.texto, this.color, {super.key});

  factory EstadoChip.factura(EstadoFactura e) => switch (e) {
        EstadoFactura.pendiente => const EstadoChip('Pendiente', Colors.orange),
        EstadoFactura.pagada => const EstadoChip('Pagada', Colors.green),
        EstadoFactura.vencida => const EstadoChip('Vencida', Colors.red),
      };

  factory EstadoChip.pago(EstadoPago e) => switch (e) {
        EstadoPago.pendiente => const EstadoChip('En revisión', Colors.orange),
        EstadoPago.aprobado => const EstadoChip('Aprobado', Colors.green),
        EstadoPago.rechazado => const EstadoChip('Rechazado', Colors.red),
      };

  factory EstadoChip.averia(EstadoAveria e) => switch (e) {
        EstadoAveria.abierta => const EstadoChip('Abierta', Colors.orange),
        EstadoAveria.enProceso => const EstadoChip('En proceso', Colors.blue),
        EstadoAveria.resuelta => const EstadoChip('Resuelta', Colors.green),
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(texto, style: TextStyle(color: color, fontWeight: FontWeight.w600,
          fontSize: 12)),
    );
  }
}
