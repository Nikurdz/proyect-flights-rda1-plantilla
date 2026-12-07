/// Aritmética de días sobre cadenas AAAA-MM-DD (sin zona horaria).
library;

String _two(int n) => n.toString().padLeft(2, '0');

String formatYmd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

/// Medianoche UTC del día AAAA-MM-DD.
DateTime parseYmd(String day) {
  final p = day.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]);
}

/// Suma [days] (puede ser negativo) a un día AAAA-MM-DD.
String addDaysToDate(String day, int days) {
  final p = day.split('-').map(int.parse).toList();
  return formatYmd(DateTime.utc(p[0], p[1], p[2] + days));
}

/// "AAAA-MM-DD" a "DD/MM/AAAA" (cadena vacía si no es válido).
String ymdToDisplay(String ymd) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(ymd);
  return m == null ? '' : '${m.group(3)}/${m.group(2)}/${m.group(1)}';
}

/// "DD/MM/AAAA" a "AAAA-MM-DD" (cadena vacía si está incompleto o no existe).
String displayToYmd(String display) {
  final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(display);
  if (m == null) return '';
  final y = int.parse(m.group(3)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(1)!);
  final date = DateTime.utc(y, mo, d);
  if (date.year != y || date.month != mo || date.day != d) return '';
  return formatYmd(date);
}

/// Inserta las barras mientras se escribe: "15122026" -> "15/12/2026".
String formatDateInput(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  final cut = digits.length > 8 ? digits.substring(0, 8) : digits;
  final b = StringBuffer();
  for (var i = 0; i < cut.length; i++) {
    if (i == 2 || i == 4) b.write('/');
    b.write(cut[i]);
  }
  return b.toString();
}
