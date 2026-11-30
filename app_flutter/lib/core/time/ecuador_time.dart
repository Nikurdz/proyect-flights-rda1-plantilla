import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Zona horaria de todo el sistema: Ecuador (UTC-5, sin horario de verano).
const systemTimeZone = 'America/Guayaquil';

/// Zona horaria con la que se escribe en el back office.
const String adminTimeZone = systemTimeZone;

const _locale = 'es_EC';

bool _ready = false;

/// Carga la base de zonas horarias y los datos de formato de fechas es_EC.
///
/// Llamar una vez al arrancar (y en las pruebas que formateen fechas).
Future<void> initTime() async {
  if (_ready) return;
  tz_data.initializeTimeZones();
  await initializeDateFormatting(_locale);
  _ready = true;
}

tz.Location _location(String zone) {
  try {
    return tz.getLocation(zone);
  } on Object {
    return tz.getLocation(systemTimeZone);
  }
}

/// Reloj de pared del instante [iso] en [zone], como `DateTime` sin zona.
DateTime _wall(String iso, String zone) {
  final instant = DateTime.parse(iso);
  final local = tz.TZDateTime.from(instant, _location(zone));
  return DateTime(
    local.year,
    local.month,
    local.day,
    local.hour,
    local.minute,
    local.second,
  );
}

/// "2026-10-15T13:00:00.000Z" -> "15 oct 2026, 08:00" (Ecuador por defecto).
String formatDateTime(String iso, [String zone = systemTimeZone]) {
  try {
    return DateFormat('d MMM y, HH:mm', _locale).format(_wall(iso, zone));
  } on Object {
    return iso;
  }
}

/// Como [formatDateTime], en la hora de Ecuador (back office).
String formatAdminDateTime(String iso) => formatDateTime(iso);

/// "2026-10-15T13:00:00Z" -> "15 de octubre de 2026".
String formatDay(String iso, [String zone = systemTimeZone]) {
  try {
    return DateFormat("d 'de' MMMM 'de' y", _locale).format(_wall(iso, zone));
  } on Object {
    return iso.length >= 10 ? iso.substring(0, 10) : iso;
  }
}

/// Día corto para espacios justos: "sáb 14 nov".
String formatShortDay(String iso, [String zone = systemTimeZone]) {
  try {
    return DateFormat('EEE d MMM', _locale)
        .format(_wall(iso, zone))
        .replaceAll(RegExp('[.,]'), '')
        .replaceAll(RegExp(r'\s+'), ' ');
  } on Object {
    return iso.length >= 10 ? iso.substring(0, 10) : iso;
  }
}

/// Día calendario (AAAA-MM-DD) de un instante en Ecuador, como lo escribe el
/// formulario de búsqueda.
String ecuadorDay(String iso) =>
    DateFormat('yyyy-MM-dd').format(_wall(iso, systemTimeZone));

/// Hoy en Ecuador (AAAA-MM-DD).
String todayEcuador([DateTime? now]) =>
    ecuadorDay((now ?? DateTime.now()).toUtc().toIso8601String());

/// Valor `datetime-local` (AAAA-MM-DDTHH:mm) escrito en hora de Ecuador a un
/// instante ISO en UTC (con milisegundos y `Z`, como `toISOString()`).
String ecuadorLocalToIso(String value) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})$')
      .firstMatch(value);
  if (match == null) throw FormatException('Fecha y hora no válidas', value);
  final p = [for (var i = 1; i <= 5; i++) int.parse(match.group(i)!)];
  final local = tz.TZDateTime(
    _location(systemTimeZone),
    p[0],
    p[1],
    p[2],
    p[3],
    p[4],
  );
  return local.toUtc().toIso8601String();
}

/// Instante ISO al formato `datetime-local`, en hora de Ecuador.
String isoToEcuadorLocal(String iso) =>
    DateFormat("yyyy-MM-dd'T'HH:mm").format(_wall(iso, systemTimeZone));

/// "2026-10-15T13:00:00Z" -> "08:00" (hora de Ecuador por defecto).
String formatTime(String iso, [String zone = systemTimeZone]) {
  try {
    return DateFormat('HH:mm', _locale).format(_wall(iso, zone));
  } on Object {
    return iso.length >= 16 ? iso.substring(11, 16) : '--:--';
  }
}

/// "2026-10-15T13:00:00Z" -> "08:00:00": reloj con segundos, para lo que se
/// refresca solo (Ecuador por defecto).
String formatClock(String iso, [String zone = systemTimeZone]) {
  try {
    return DateFormat('HH:mm:ss', _locale).format(_wall(iso, zone));
  } on Object {
    return iso.length >= 19 ? iso.substring(11, 19) : '--:--:--';
  }
}

/// "2026-10-15T13:00:00Z" -> "jue, 15 oct" (día corto con día de la semana).
String formatWeekdayDate(String iso, [String zone = systemTimeZone]) {
  try {
    return DateFormat(
      'EEE, d MMM',
      _locale,
    ).format(_wall(iso, zone)).replaceAll('.', '');
  } on Object {
    return iso.length >= 10 ? iso.substring(0, 10) : iso;
  }
}

/// Día de la semana y día/mes de un día AAAA-MM-DD (sin zona), para las tiras
/// de fechas.
({String weekday, String dayMonth}) describeDay(String day) {
  final p = day.split('-').map(int.parse).toList();
  final date = DateTime(p[0], p[1], p[2]);
  return (
    weekday: DateFormat('EEE', _locale).format(date).replaceAll('.', ''),
    dayMonth: DateFormat('d MMM', _locale).format(date).replaceAll('.', ''),
  );
}
