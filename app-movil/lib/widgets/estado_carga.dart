import 'package:flutter/material.dart';

/// Muestra carga, error (con botón para reintentar) o lista vacía,
/// para que la app nunca quede en blanco ni se cierre ante un fallo de la BD.
class EstadoCarga extends StatelessWidget {
  final bool cargando;
  final String? error;
  final bool vacio;
  final String mensajeVacio;
  final IconData iconoVacio;
  final VoidCallback onReintentar;
  final Widget child;
  const EstadoCarga({super.key, required this.cargando, required this.error,
      required this.vacio, required this.mensajeVacio, required this.onReintentar,
      required this.child, this.iconoVacio = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) {
    if (cargando && vacio) return const Center(child: CircularProgressIndicator());
    if (error != null) {
      return _centro(Icons.cloud_off, error!, boton: true);
    }
    if (vacio) return _centro(iconoVacio, mensajeVacio);
    return child;
  }

  Widget _centro(IconData i, String t, {bool boton = false}) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(i, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(t, textAlign: TextAlign.center),
            if (boton) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(onPressed: onReintentar,
                  icon: const Icon(Icons.refresh), label: const Text('Reintentar')),
            ],
          ]),
        ),
      );
}
