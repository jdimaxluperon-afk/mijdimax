import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mijdimax/data/repositories/cuenta_repository.dart';
import 'package:mijdimax/main.dart';
import 'package:mijdimax/viewmodels/auth_viewmodel.dart';
import 'package:mijdimax/viewmodels/averias_viewmodel.dart';
import 'package:mijdimax/viewmodels/cuenta_viewmodel.dart';

void main() {
  testWidgets('Login con contrato + OTP navega al inicio', (t) async {
    final repo = CuentaRepository();
    await t.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider(create: (_) => AuthViewModel(repo)),
      ChangeNotifierProvider(create: (_) => CuentaViewModel(repo)),
      ChangeNotifierProvider(create: (_) => AveriasViewModel(repo)),
    ], child: const MiJdimaxApp()));

    await t.enterText(find.byType(TextFormField).first, 'C-10001');
    await t.tap(find.text('Enviar código'));
    await t.pump(const Duration(seconds: 1));
    await t.enterText(find.byType(TextFormField).last, '123456');
    await t.tap(find.text('Entrar'));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();

    expect(find.text('Balance pendiente'), findsOneWidget);
    expect(find.text('Hola, Ana'), findsOneWidget);
  });
}
