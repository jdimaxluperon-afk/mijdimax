import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/rutas.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/boton_primario.dart';
import '../../widgets/campo_texto.dart';

/// Pantalla 1 – Inicio de sesión con contrato + código OTP (formulario).
class LoginView extends StatefulWidget {
  const LoginView({super.key});
  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _form = GlobalKey<FormState>();
  final _contrato = TextEditingController();
  final _codigo = TextEditingController();

  @override
  void dispose() {
    _contrato.dispose();
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _continuar(AuthViewModel vm) async {
    if (!_form.currentState!.validate()) return;
    if (!vm.codigoEnviado) {
      await vm.enviarCodigo(_contrato.text);
    } else if (await vm.verificar(_codigo.text) && mounted) {
      Navigator.pushReplacementNamed(context, Rutas.inicio);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(children: [
                const Icon(Icons.wifi_rounded, size: 72, color: AppTheme.primario),
                const SizedBox(height: 8),
                const Text('MiJDIMAX', style: TextStyle(fontSize: 30,
                    fontWeight: FontWeight.bold, color: AppTheme.primario)),
                const Text('Gestiona tu servicio de internet'),
                const SizedBox(height: 32),
                CampoTexto(controller: _contrato, etiqueta: 'Número de contrato',
                    icono: Icons.badge_outlined, validator: vm.validarContrato,
                    ayuda: 'Lo encuentras en tu factura (ej. C-10001)'),
                if (vm.codigoEnviado) ...[
                  Text('Enviamos un código por SMS al 809-***-0101 (demo: 123456)',
                      style: TextStyle(color: Colors.grey.shade700)),
                  const SizedBox(height: 12),
                  CampoTexto(controller: _codigo, etiqueta: 'Código de verificación',
                      icono: Icons.lock_outline, teclado: TextInputType.number,
                      maxLength: 6, validator: vm.validarCodigo,
                      formatos: [FilteringTextInputFormatter.digitsOnly]),
                ],
                if (vm.error != null)
                  Padding(padding: const EdgeInsets.only(bottom: 12),
                      child: Text(vm.error!, style: const TextStyle(color: Colors.red))),
                BotonPrimario(
                  texto: vm.codigoEnviado ? 'Entrar' : 'Enviar código',
                  icono: vm.codigoEnviado ? Icons.login : Icons.sms_outlined,
                  cargando: vm.cargando,
                  onPressed: vm.intentos >= 3 ? null : () => _continuar(vm),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
