import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/modelos.dart';
import '../../data/repositories/cuenta_repository.dart';
import '../../viewmodels/averias_viewmodel.dart';
import '../../widgets/boton_primario.dart';
import '../../widgets/campo_texto.dart';

/// Pantalla 7 – Formulario para reportar (CREATE) o editar (UPDATE) una avería.
class NuevaAveriaView extends StatefulWidget {
  final Averia? existente;
  const NuevaAveriaView({super.key, this.existente});
  @override
  State<NuevaAveriaView> createState() => _NuevaAveriaViewState();
}

class _NuevaAveriaViewState extends State<NuevaAveriaView> {
  final _form = GlobalKey<FormState>();
  late final _descripcion =
      TextEditingController(text: widget.existente?.descripcion ?? '');
  late int? _idTipo = widget.existente?.idTipo;
  bool _enviando = false;
  bool get _editando => widget.existente != null;

  @override
  void dispose() {
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _enviando = true);
    final vm = context.read<AveriasViewModel>();
    final msg = ScaffoldMessenger.of(context);
    try {
      if (_editando) {
        await vm.actualizar(widget.existente!, _idTipo!, _descripcion.text);
        msg.showSnackBar(SnackBar(
            content: Text('Caso ${widget.existente!.numeroCaso} actualizado')));
      } else {
        final a = await vm.reportar(_idTipo!, _descripcion.text);
        msg.showSnackBar(SnackBar(
            content: Text('Avería registrada. Tu número de caso es ${a.numeroCaso}')));
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _enviando = false);
      msg.showSnackBar(SnackBar(backgroundColor: Colors.red.shade700,
          content: Text(e is RepoException ? e.mensaje : 'No se pudo guardar la avería')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AveriasViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar avería' : 'Reportar avería')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text(_editando
              ? 'Caso ${widget.existente!.numeroCaso}: puedes corregirlo mientras esté abierto'
              : 'Cuéntanos qué está pasando con tu servicio'),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: DropdownButtonFormField<int>(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              initialValue: _idTipo,
              decoration: const InputDecoration(labelText: 'Tipo de problema',
                  prefixIcon: Icon(Icons.wifi_off)),
              items: [for (final t in vm.tipos)
                DropdownMenuItem(value: t.id, child: Text(t.nombre))],
              onChanged: (v) => setState(() => _idTipo = v),
              validator: (v) => v == null ? 'Seleccione el tipo de problema' : null,
            ),
          ),
          CampoTexto(controller: _descripcion, etiqueta: 'Descripción',
              icono: Icons.notes, lineas: 4, maxLength: 500,
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Describa el problema (mínimo 10 caracteres)' : null),
          const SizedBox(height: 12),
          BotonPrimario(texto: _editando ? 'Guardar cambios' : 'Enviar reporte',
              icono: _editando ? Icons.save_outlined : Icons.send,
              cargando: _enviando, onPressed: _enviar),
        ]),
      ),
    );
  }
}
