import 'dart:typed_data';

// Modelos que reflejan las tablas de la base de datos (ver data/db/app_database.dart).

DateTime _f(Object? v) => DateTime.parse(v.toString().replaceFirst(' ', 'T'));

class Cliente {
  final int id;
  final String cedula, nombre, telefono, direccion;
  final String? correo;
  const Cliente({required this.id, required this.cedula, required this.nombre,
      required this.telefono, required this.direccion, this.correo});
  factory Cliente.fromMap(Map<String, Object?> m) => Cliente(
      id: m['id_cliente'] as int, cedula: m['cedula'] as String,
      nombre: m['nombre'] as String, telefono: m['telefono'] as String,
      direccion: m['direccion'] as String, correo: m['correo'] as String?);
}

enum EstadoContrato { activo, suspendido, cancelado }

class Contrato {
  final int id;
  final String numero, plan;
  final int velocidadMbps;
  final EstadoContrato estado;
  const Contrato({required this.id, required this.numero, required this.plan,
      required this.velocidadMbps, required this.estado});
  factory Contrato.fromMap(Map<String, Object?> m) => Contrato(
      id: m['id_contrato'] as int, numero: m['numero'] as String,
      plan: m['plan'] as String, velocidadMbps: m['velocidad_mbps'] as int,
      estado: EstadoContrato.values.byName((m['estado'] as String).toLowerCase()));
}

enum EstadoFactura { pendiente, pagada, vencida }

class Factura {
  final int id;
  final String periodo; // AAAA-MM
  final double monto;
  final DateTime emision, vencimiento;
  final EstadoFactura estado;
  const Factura({required this.id, required this.periodo, required this.monto,
      required this.emision, required this.vencimiento, required this.estado});
  factory Factura.fromMap(Map<String, Object?> m) => Factura(
      id: m['id_factura'] as int, periodo: m['periodo'] as String,
      monto: (m['monto'] as num).toDouble(), emision: _f(m['fecha_emision']),
      vencimiento: _f(m['fecha_vencimiento']),
      estado: EstadoFactura.values.byName((m['estado'] as String).toLowerCase()));
}

enum EstadoPago { pendiente, aprobado, rechazado }

class Pago {
  final int id, idFactura;
  final double monto;
  final String banco, referencia;
  final DateTime reportado;
  final EstadoPago estado;
  final String? motivoRechazo;
  final Uint8List? comprobante; // foto guardada en la BD
  const Pago({required this.id, required this.idFactura, required this.monto,
      required this.banco, required this.referencia, required this.reportado,
      this.estado = EstadoPago.pendiente, this.motivoRechazo, this.comprobante});
  factory Pago.fromMap(Map<String, Object?> m) => Pago(
      id: m['id_pago'] as int, idFactura: m['id_factura'] as int,
      monto: (m['monto'] as num).toDouble(), banco: m['banco'] as String,
      referencia: m['referencia'] as String, reportado: _f(m['reportado_en']),
      estado: EstadoPago.values.byName((m['estado'] as String).toLowerCase()),
      motivoRechazo: m['motivo_rechazo'] as String?,
      comprobante: m['comprobante'] as Uint8List?);
}

enum EstadoAveria { abierta, enProceso, resuelta }

EstadoAveria estadoAveria(String s) => switch (s) {
      'EN_PROCESO' => EstadoAveria.enProceso,
      'RESUELTA' => EstadoAveria.resuelta,
      _ => EstadoAveria.abierta,
    };

class TipoAveria {
  final int id;
  final String nombre;
  const TipoAveria(this.id, this.nombre);
}

class Seguimiento {
  final DateTime fecha;
  final EstadoAveria estado;
  final String nota;
  const Seguimiento(this.fecha, this.estado, this.nota);
}

class Averia {
  final int id, idTipo;
  final String numeroCaso, tipo, descripcion;
  final DateTime reportada;
  final EstadoAveria estado;
  final List<Seguimiento> seguimientos;
  const Averia({required this.id, required this.idTipo, required this.numeroCaso,
      required this.tipo, required this.descripcion, required this.reportada,
      this.estado = EstadoAveria.abierta, this.seguimientos = const []});

  /// Solo se puede editar o eliminar mientras nadie la ha atendido.
  bool get editable => estado == EstadoAveria.abierta;
}
