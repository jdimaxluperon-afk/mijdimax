import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/rutas.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/cuenta_viewmodel.dart';

/// Pantalla 8 – Perfil del cliente y cierre de sesión.
class PerfilView extends StatelessWidget {
  const PerfilView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CuentaViewModel>();
    final c = vm.cliente;
    if (c == null) {
      return Scaffold(appBar: AppBar(title: const Text('Mi perfil')),
          body: const Center(child: CircularProgressIndicator()));
    }
    final contrato = vm.contrato!;
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(child: CircleAvatar(radius: 40,
            child: Text(c.nombre[0], style: const TextStyle(fontSize: 32)))),
        const SizedBox(height: 8),
        Center(child: Text(c.nombre, style: const TextStyle(fontSize: 20,
            fontWeight: FontWeight.bold))),
        const SizedBox(height: 16),
        Card(color: Colors.white, child: Column(children: [
          _dato(Icons.badge_outlined, 'Cédula', c.cedula),
          _dato(Icons.phone_outlined, 'Teléfono', c.telefono),
          _dato(Icons.email_outlined, 'Correo', c.correo ?? '—'),
          _dato(Icons.home_outlined, 'Dirección', c.direccion),
          _dato(Icons.description_outlined, 'Contrato',
              '${contrato.numero} · ${contrato.plan}'),
        ])),
        const SizedBox(height: 8),
        const Text('Para cambiar tus datos llama al 809-571-8368.',
            textAlign: TextAlign.center),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () {
            context.read<AuthViewModel>().cerrarSesion();
            Navigator.pushNamedAndRemoveUntil(context, Rutas.login, (_) => false);
          },
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
      ]),
    );
  }

  Widget _dato(IconData i, String t, String v) =>
      ListTile(leading: Icon(i), title: Text(t), subtitle: Text(v));
}
