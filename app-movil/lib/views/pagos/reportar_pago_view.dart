import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formato.dart';
import '../../data/models/modelos.dart';
import '../../data/repositories/cuenta_repository.dart';
import '../../viewmodels/cuenta_viewmodel.dart';
import '../../widgets/boton_primario.dart';
import '../../widgets/campo_texto.dart';

/// Pantalla 5 – Formulario para reportar un pago con comprobante (HU-04).
class ReportarPagoView extends StatefulWidget {
  final Factura factura;
  const ReportarPagoView({super.key, required this.factura});
  @override
  State<ReportarPagoView> createState() => _ReportarPagoViewState();
}

class _ReportarPagoViewState extends State<ReportarPagoView> {
  final _form = GlobalKey<FormState>();
  final _referencia = TextEditingController();
  late final _monto =
      TextEditingController(text: widget.factura.monto.toStringAsFixed(2));
  String? _banco;
  bool _comprobante = false, _enviando = false, _faltaFoto = false;

  @override
  void dispose() {
    _referencia.dispose();
    _monto.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final ok = _form.currentState!.validate();
    setState(() => _faltaFoto = !_comprobante);
    if (!ok || !_comprobante) return;
    setState(() => _enviando = true);
    final Pago pago;
    try {
      // CREATE: inserta el pago en la tabla pagos de la BD.
      pago = await context.read<CuentaViewModel>().reportarPago(
          factura: widget.factura, banco: _banco!, referencia: _referencia.text,
          monto: double.parse(_monto.text));
    } catch (e) {
      if (!mounted) return;
      setState(() => _enviando = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(e is RepoException ? e.mensaje : 'No se pudo guardar el pago')));
      return;
    }
    if (!mounted) return;
    setState(() => _enviando = false);
    await showDialog(context: context, builder: (_) => AlertDialog(
      icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
      title: const Text('Pago reportado'),
      content: Text('Tu pago ${pago.referencia} por ${rd(pago.monto)} quedó en '
          'revisión. Te avisaremos cuando la oficina lo valide.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context),
          child: const Text('Aceptar'))],
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportar pago')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text('Factura ${periodo(widget.factura.periodo)} · '
              '${rd(widget.factura.monto)}',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: DropdownButtonFormField<String>(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              initialValue: _banco,
              decoration: const InputDecoration(labelText: 'Banco',
                  prefixIcon: Icon(Icons.account_balance)),
              items: [for (final b in CuentaRepository.bancos)
                DropdownMenuItem(value: b, child: Text(b))],
              onChanged: (v) => setState(() => _banco = v),
              validator: (v) => v == null ? 'Seleccione el banco' : null,
            ),
          ),
          CampoTexto(controller: _referencia, etiqueta: 'Número de referencia',
              icono: Icons.tag, maxLength: 40,
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.length < 4) return 'Mínimo 4 caracteres';
                if (!RegExp(r'^[A-Za-z0-9-]+$').hasMatch(t)) {
                  return 'Solo letras, números y guiones';
                }
                return null;
              }),
          CampoTexto(controller: _monto, etiqueta: 'Monto pagado (RD\$)',
              icono: Icons.attach_money,
              teclado: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final m = double.tryParse(v ?? '');
                if (m == null || m <= 0) return 'Ingrese un monto válido';
                if (m > widget.factura.monto) return 'No puede ser mayor que la factura';
                return null;
              }),
          OutlinedButton.icon(
            onPressed: () => setState(() { _comprobante = true; _faltaFoto = false; }),
            icon: Icon(_comprobante ? Icons.check_circle : Icons.photo_camera_outlined,
                color: _comprobante ? Colors.green : null),
            label: Text(_comprobante ? 'comprobante.jpg adjuntado'
                : 'Tomar foto del comprobante'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          ),
          if (_faltaFoto)
            const Padding(padding: EdgeInsets.only(top: 6),
                child: Text('Adjunte la foto del comprobante',
                    style: TextStyle(color: Colors.red, fontSize: 12))),
          const SizedBox(height: 24),
          BotonPrimario(texto: 'Enviar pago', icono: Icons.send,
              cargando: _enviando, onPressed: _enviar),
        ]),
      ),
    );
  }
}
