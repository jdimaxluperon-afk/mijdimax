import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Campo de texto con validación, reutilizado en todos los formularios.
class CampoTexto extends StatelessWidget {
  final TextEditingController controller;
  final String etiqueta;
  final IconData? icono;
  final String? Function(String?)? validator;
  final TextInputType teclado;
  final int lineas;
  final int? maxLength;
  final List<TextInputFormatter>? formatos;
  final String? ayuda;
  const CampoTexto({super.key, required this.controller, required this.etiqueta,
      this.icono, this.validator, this.teclado = TextInputType.text,
      this.lineas = 1, this.maxLength, this.formatos, this.ayuda});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: teclado,
        maxLines: lineas,
        maxLength: maxLength,
        inputFormatters: formatos,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(
          labelText: etiqueta,
          helperText: ayuda,
          prefixIcon: icono == null ? null : Icon(icono),
        ),
      ),
    );
  }
}
