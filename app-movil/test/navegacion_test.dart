import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:mijdimax/data/db/app_database.dart';
import 'package:mijdimax/data/repositories/cuenta_repository.dart';
import 'package:mijdimax/main.dart';
import 'package:mijdimax/viewmodels/auth_viewmodel.dart';
import 'package:mijdimax/viewmodels/averias_viewmodel.dart';
import 'package:mijdimax/viewmodels/cuenta_viewmodel.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  testWidgets('Login con contrato + OTP carga el inicio desde la BD', (t) async {
    final repo = CuentaRepository(AppDatabase(rutaPersonalizada: inMemoryDatabasePath));
    await t.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider(create: (_) => AuthViewModel(repo)),
      ChangeNotifierProvider(create: (_) => CuentaViewModel(repo)),
      ChangeNotifierProvider(create: (_) => AveriasViewModel(repo)),
    ], child: const MiJdimaxApp()));

    Future<void> esperar() async {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 400)));
      await t.pump(const Duration(seconds: 1));
    }

    await t.enterText(find.byType(TextFormField).first, 'C-10001');
    await t.tap(find.text('Enviar código'));
    await esperar();
    await t.enterText(find.byType(TextFormField).last, '123456');
    await t.tap(find.text('Entrar'));
    await esperar();
    await esperar();
    await t.pump();

    expect(find.text('Balance pendiente'), findsOneWidget);
    expect(find.text('Hola, Ana'), findsOneWidget);
  });
}
