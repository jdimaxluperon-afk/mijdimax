import '../models/modelos.dart';

/// Repositorio con datos de prueba (los mismos del script SQL).
/// En la Semana 5+ se reemplaza por llamadas a la API REST.
class CuentaRepository {
  static const codigoDemo = '123456';
  static const tiposAveria = ['Sin internet', 'Internet lento',
    'Conexión intermitente', 'Otro'];
  static const bancos = ['Banco Popular', 'Banreservas', 'BHD', 'Scotiabank',
    'Asociación Cibao'];

  final cliente = const Cliente(id: 1, cedula: '031-0000001-1',
      nombre: 'Ana Martínez', telefono: '809-555-0101',
      correo: 'ana.m@correo.test', direccion: 'C/ Principal #12, Santiago');

  final contrato = const Contrato(id: 1, numero: 'C-10001', plan: 'Hogar 100',
      velocidadMbps: 100, estado: EstadoContrato.activo);

  final List<Factura> facturas = [
    Factura(id: 3, periodo: '2026-12', monto: 1650, emision: DateTime(2026, 12, 1),
        vencimiento: DateTime(2026, 12, 15), estado: EstadoFactura.pendiente),
    Factura(id: 2, periodo: '2026-11', monto: 1650, emision: DateTime(2026, 11, 1),
        vencimiento: DateTime(2026, 11, 15), estado: EstadoFactura.pagada),
    Factura(id: 1, periodo: '2026-10', monto: 1650, emision: DateTime(2026, 10, 1),
        vencimiento: DateTime(2026, 10, 15), estado: EstadoFactura.pagada),
  ];

  final List<Pago> pagos = [
    Pago(id: 1, idFactura: 2, monto: 1650, banco: 'Banco Popular',
        referencia: 'TRX-884512', reportado: DateTime(2026, 11, 9),
        estado: EstadoPago.aprobado),
  ];

  final List<Averia> averias = [
    Averia(id: 3, numeroCaso: 'AV-000103', tipo: 'Conexión intermitente',
        descripcion: 'Se desconecta cada cierto tiempo',
        reportada: DateTime(2026, 12, 20)),
    Averia(id: 1, numeroCaso: 'AV-000101', tipo: 'Internet lento',
        descripcion: 'La velocidad baja mucho en la noche',
        reportada: DateTime(2026, 11, 2), estado: EstadoAveria.resuelta,
        seguimientos: [
          Seguimiento(DateTime(2026, 11, 3), EstadoAveria.enProceso,
              'Se revisó la señal; se programó visita'),
          Seguimiento(DateTime(2026, 11, 4), EstadoAveria.resuelta,
              'Se cambió el conector de fibra'),
        ]),
  ];

  bool contratoExiste(String numero) => numero.toUpperCase() == contrato.numero;
}
