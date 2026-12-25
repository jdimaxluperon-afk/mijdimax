import 'package:flutter/foundation.dart';
import '../data/repositories/cuenta_repository.dart';

/// Lógica del inicio de sesión con número de contrato + código OTP (HU-01).
class AuthViewModel extends ChangeNotifier {
  final CuentaRepository repo;
  AuthViewModel(this.repo);

  bool codigoEnviado = false;
  bool cargando = false;
  bool autenticado = false;
  String? error;
  int intentos = 0;

  static final _formatoContrato = RegExp(r'^C-\d{5}$', caseSensitive: false);

  String? validarContrato(String? v) {
    if (v == null || v.trim().isEmpty) return 'Ingrese su número de contrato';
    if (!_formatoContrato.hasMatch(v.trim())) return 'Formato: C-12345';
    return null;
  }

  String? validarCodigo(String? v) {
    if (v == null || v.trim().length != 6) return 'El código tiene 6 dígitos';
    if (int.tryParse(v.trim()) == null) return 'Solo números';
    return null;
  }

  Future<void> enviarCodigo(String contrato) async {
    error = null;
    cargando = true;
    notifyListeners();
    try {
      if (await repo.buscarContrato(contrato)) {
        codigoEnviado = true;
      } else {
        error = 'No encontramos ese contrato';
      }
    } catch (e) {
      error = 'No se pudo consultar la base de datos. Intente de nuevo.';
    }
    cargando = false;
    notifyListeners();
  }

  Future<bool> verificar(String codigo) async {
    cargando = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600));
    cargando = false;
    if (codigo.trim() == CuentaRepository.codigoDemo) {
      autenticado = true;
      error = null;
    } else {
      intentos++;
      error = intentos >= 3
          ? 'Demasiados intentos. Espere 15 minutos.'
          : 'Código incorrecto (${3 - intentos} intentos restantes)';
    }
    notifyListeners();
    return autenticado;
  }

  void cerrarSesion() {
    repo.cerrarSesion();
    codigoEnviado = false;
    autenticado = false;
    intentos = 0;
    error = null;
    notifyListeners();
  }
}
