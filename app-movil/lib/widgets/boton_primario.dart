import 'package:flutter/material.dart';

/// Botón principal de las pantallas; muestra un indicador mientras carga.
class BotonPrimario extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final bool cargando;
  final IconData? icono;
  const BotonPrimario({super.key, required this.texto, this.onPressed,
      this.cargando = false, this.icono});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton.icon(
        onPressed: cargando ? null : onPressed,
        icon: cargando
            ? const SizedBox(width: 18, height: 18,
                child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(icono ?? Icons.check),
        label: Text(texto, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
