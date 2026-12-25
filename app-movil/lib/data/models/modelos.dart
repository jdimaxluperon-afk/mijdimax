/// Modelos que reflejan las tablas de la base de datos (ver api/db/migrations).

class Cliente {
  final int id;
  final String cedula, nombre, telefono, direccion;
  final String? correo;
  const Cliente({required this.id, required this.cedula, required this.nombre,
      required this.telefono, required this.direccion, this.correo});
}

enum EstadoContrato { activo, suspendido, cancelado }

class Contrato {
  final int id;
  final String numero, plan;
  final int velocidadMbps;
  final EstadoContrato estado;
  const Contrato({required this.id, required this.numero, required this.plan,
      required this.velocidadMbps, required this.estado});
}

enum EstadoFactura { pendiente, pagada, vencida }

class Factura {
  final int id;
  final String periodo; // AAAA-MM
  final double monto;
  final DateTime emision, vencimiento;
  EstadoFactura estado;
  Factura({required this.id, required this.periodo, required this.monto,
      required this.emision, required this.vencimiento, required this.estado});
}

enum EstadoPago { pendiente, aprobado, rechazado }

class Pago {
  final int id, idFactura;
  final double monto;
  final String banco, referencia;
  final DateTime reportado;
  final EstadoPago estado;
  final String? motivoRechazo;
  const Pago({required this.id, required this.idFactura, required this.monto,
      required this.banco, required this.referencia, required this.reportado,
      this.estado = EstadoPago.pendiente, this.motivoRechazo});
}

enum EstadoAveria { abierta, enProceso, resuelta }

class Seguimiento {
  final DateTime fecha;
  final EstadoAveria estado;
  final String nota;
  const Seguimiento(this.fecha, this.estado, this.nota);
}

class Averia {
  final int id;
  final String numeroCaso, tipo, descripcion;
  final DateTime reportada;
  final EstadoAveria estado;
  final List<Seguimiento> seguimientos;
  const Averia({required this.id, required this.numeroCaso, required this.tipo,
      required this.descripcion, required this.reportada,
      this.estado = EstadoAveria.abierta, this.seguimientos = const []});
}
