import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/rutas.dart';
import 'core/theme/app_theme.dart';
import 'data/db/app_database.dart';
import 'data/repositories/cuenta_repository.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/averias_viewmodel.dart';
import 'viewmodels/cuenta_viewmodel.dart';
import 'views/auth/login_view.dart';
import 'views/inicio/home_shell.dart';
import 'views/averias/nueva_averia_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = CuentaRepository(AppDatabase());
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthViewModel(repo)),
      ChangeNotifierProvider(create: (_) => CuentaViewModel(repo)),
      ChangeNotifierProvider(create: (_) => AveriasViewModel(repo)),
    ],
    child: const MiJdimaxApp(),
  ));
}

class MiJdimaxApp extends StatelessWidget {
  const MiJdimaxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MiJDIMAX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      initialRoute: Rutas.login,
      // Al abrir (o recargar en web) siempre se empieza por el inicio de sesión,
      // aunque la URL apunte a otra ruta: sin sesión no hay contrato que consultar.
      onGenerateInitialRoutes: (_) => [
        MaterialPageRoute(builder: (_) => const LoginView(),
            settings: const RouteSettings(name: Rutas.login)),
      ],
      routes: {
        Rutas.login: (_) => const LoginView(),
        Rutas.inicio: (_) => const HomeShell(),
        Rutas.nuevaAveria: (_) => const NuevaAveriaView(),
      },
    );
  }
}
