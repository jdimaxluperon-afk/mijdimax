/// Utilidades de formato para montos y fechas (sin paquetes externos).
String rd(double monto) {
  final partes = monto.toStringAsFixed(2).split('.');
  final entero = partes[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  return 'RD\$ $entero.${partes[1]}';
}

String fecha(DateTime f) =>
    '${f.day.toString().padLeft(2, '0')}/${f.month.toString().padLeft(2, '0')}/${f.year}';

const meses = ['', 'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio',
  'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];

/// Convierte '2026-12' en 'Diciembre 2026'.
String periodo(String p) {
  final x = p.split('-');
  return '${meses[int.parse(x[1])]} ${x[0]}';
}
