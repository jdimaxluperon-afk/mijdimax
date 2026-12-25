import 'package:flutter/foundation.dart';
import '../data/models/modelos.dart';
import '../data/repositories/cuenta_repository.dart';

/// Reporte y seguimiento de averías (HU-06, HU-07).
class AveriasViewModel extends ChangeNotifier {
  final CuentaRepository repo;
  AveriasViewModel(this.repo);

  List<Averia> get averias => List.unmodifiable(repo.averias);
  List<String> get tipos => CuentaRepository.tiposAveria;

  Future<Averia> reportar(String tipo, String descripcion) async {
    await Future.delayed(const Duration(milliseconds: 700));
    final n = 104 + repo.averias.length - 2;
    final averia = Averia(id: n, numeroCaso: 'AV-${n.toString().padLeft(6, '0')}',
        tipo: tipo, descripcion: descripcion.trim(), reportada: DateTime.now());
    repo.averias.insert(0, averia);
    notifyListeners();
    return averia;
  }
}
