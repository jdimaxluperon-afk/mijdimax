import 'package:flutter/foundation.dart';
import '../data/models/modelos.dart';
import '../data/repositories/cuenta_repository.dart';

/// CRUD de averías contra la base de datos (HU-06, HU-07).
class AveriasViewModel extends ChangeNotifier {
  final CuentaRepository repo;
  AveriasViewModel(this.repo);

  List<Averia> averias = [];
  List<TipoAveria> tipos = [];
  bool cargando = false;
  String? error;

  /// READ
  Future<void> cargar() async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      tipos = await repo.tiposAveria();
      averias = await repo.averias();
    } catch (e) {
      error = 'No se pudieron cargar tus averías.';
    }
    cargando = false;
    notifyListeners();
  }

  /// CREATE
  Future<Averia> reportar(int idTipo, String descripcion) async {
    final a = await repo.crearAveria(idTipo, descripcion);
    await cargar();
    return a;
  }

  /// UPDATE
  Future<void> actualizar(Averia a, int idTipo, String descripcion) async {
    await repo.actualizarAveria(a.id, idTipo, descripcion);
    await cargar();
  }

  /// DELETE
  Future<void> eliminar(Averia a) async {
    await repo.eliminarAveria(a.id);
    await cargar();
  }
}
