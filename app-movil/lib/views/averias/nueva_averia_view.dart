import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/averias_viewmodel.dart';
import '../../widgets/boton_primario.dart';
import '../../widgets/campo_texto.dart';

/// Pantalla 7 – Formulario para reportar una avería (HU-06).
class NuevaAveriaView extends StatefulWidget {
  const NuevaAveriaView({super.key});
  @override
  State<NuevaAveriaView> createState() => _NuevaAveriaViewState();
}

class _NuevaAveriaViewState extends State<NuevaAveriaView> {
  final _form = GlobalKey<FormState>();
  final _descripcion = TextEditingController();
  String? _tipo;
  bool _enviando = false;

  @override
  void dispose() {
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _enviando = true);
    final a = await context.read<AveriasViewModel>().reportar(_tipo!, _descripcion.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Avería registrada. Tu número de caso es ${a.numeroCaso}')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<AveriasViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Reportar avería')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('Cuéntanos qué está pasando con tu servicio'),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: DropdownButtonFormField<String>(
              initialValue: _tipo,
              decoration: const InputDecoration(labelText: 'Tipo de problema',
                  prefixIcon: Icon(Icons.wifi_off)),
              items: [for (final t in vm.tipos)
                DropdownMenuItem(value: t, child: Text(t))],
              onChanged: (v) => setState(() => _tipo = v),
              validator: (v) => v == null ? 'Seleccione el tipo de problema' : null,
            ),
          ),
          CampoTexto(controller: _descripcion, etiqueta: 'Descripción',
              icono: Icons.notes, lineas: 4, maxLength: 500,
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Describa el problema (mínimo 10 caracteres)' : null),
          const SizedBox(height: 12),
          BotonPrimario(texto: 'Enviar reporte', icono: Icons.send,
              cargando: _enviando, onPressed: _enviar),
        ]),
      ),
    );
  }
}
