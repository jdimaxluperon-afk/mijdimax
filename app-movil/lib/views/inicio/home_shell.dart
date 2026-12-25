import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/rutas.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/averias_viewmodel.dart';
import '../../viewmodels/cuenta_viewmodel.dart';
import '../averias/averias_view.dart';
import '../facturas/facturas_view.dart';
import '../perfil/perfil_view.dart';
import 'inicio_view.dart';

/// Contenedor con barra de navegación inferior (Tabs).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _indice = 0;

  @override
  void initState() {
    super.initState();
    // READ inicial: al entrar se cargan los datos del cliente desde la BD.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.read<AuthViewModel>().autenticado) {
        Navigator.pushReplacementNamed(context, Rutas.login);
        return;
      }
      context.read<CuentaViewModel>().cargar();
      context.read<AveriasViewModel>().cargar();
    });
  }

  void irA(int i) => setState(() => _indice = i);

  @override
  Widget build(BuildContext context) {
    final paginas = [
      InicioView(onIrA: irA),
      const FacturasView(),
      const AveriasView(),
      const PerfilView(),
    ];
    return Scaffold(
      body: IndexedStack(index: _indice, children: paginas),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: irA,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long), label: 'Facturas'),
          NavigationDestination(icon: Icon(Icons.build_outlined),
              selectedIcon: Icon(Icons.build), label: 'Averías'),
          NavigationDestination(icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
