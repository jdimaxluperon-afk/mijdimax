import 'package:flutter/material.dart';

/// Tarjeta para cada elemento de una lista (factura, avería, pago).
class TarjetaItem extends StatelessWidget {
  final IconData icono;
  final String titulo, subtitulo;
  final Widget? trailing;
  final VoidCallback? onTap;
  const TarjetaItem({super.key, required this.icono, required this.titulo,
      required this.subtitulo, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade300)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(backgroundColor: c.primaryContainer,
            child: Icon(icono, color: c.primary)),
        title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitulo),
        trailing: trailing,
      ),
    );
  }
}
