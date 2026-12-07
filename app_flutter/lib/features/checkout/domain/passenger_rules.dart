/// Reglas de pasajeros del checkout, espejo de `common/business-rules.ts` del
/// backend (el backend manda; estas corren antes para avisar sin enviar).
library;

import 'package:ram_alliance_app/core/time/day_math.dart';

enum PassengerType { adult, youth, child, infant }

extension PassengerTypeCode on PassengerType {
  /// Código de la API: `ADULT`, `YOUTH`, `CHILD`, `INFANT`.
  String get code => name.toUpperCase();

  static PassengerType fromCode(String code) => PassengerType.values.firstWhere(
    (t) => t.code == code,
    orElse: () => PassengerType.adult,
  );
}

class AgeBand {
  const AgeBand(this.type, this.minAge, this.maxAge);

  final PassengerType type;
  final int minAge;
  final int maxAge;
}

const ageBands = <AgeBand>[
  AgeBand(PassengerType.infant, 0, 1),
  AgeBand(PassengerType.child, 2, 11),
  AgeBand(PassengerType.youth, 12, 17),
  AgeBand(PassengerType.adult, 18, 120),
];

/// Edad máxima que se puede declarar.
const maxAge = 120;

const Map<PassengerType, String> _typeNames = {
  PassengerType.infant: 'Infante',
  PassengerType.child: 'Niño',
  PassengerType.youth: 'Joven',
  PassengerType.adult: 'Adulto',
};

AgeBand bandOfType(PassengerType type) =>
    ageBands.firstWhere((b) => b.type == type);

/// Día calendario UTC (AAAA-MM-DD) de un vuelo: con él mide el backend la edad.
String flightDay(String salida) => formatYmd(DateTime.parse(salida).toUtc());

DateTime _utcDay(String day) =>
    DateTime.parse('${day.substring(0, 10)}T00:00:00Z');

/// Años cumplidos entre dos fechas AAAA-MM-DD, con campos UTC como `ageAt`.
int ageAtDate(String birthDate, String referenceDate) {
  final birth = _utcDay(birthDate);
  final ref = _utcDay(referenceDate);
  var age = ref.year - birth.year;
  final hadBirthday =
      ref.month > birth.month ||
      (ref.month == birth.month && ref.day >= birth.day);
  if (!hadBirthday) age -= 1;
  return age;
}

/// El tipo de pasajero al que corresponde una edad, o `null` si no cae en
/// ninguna banda.
PassengerType? expectedTypeForAge(int age) {
  for (final band in ageBands) {
    if (age >= band.minAge && age <= band.maxAge) return band.type;
  }
  return null;
}

/// "Niño: 2 a 11 años el día del primer vuelo".
String ageRangeMessage(
  PassengerType type, [
  String when = 'el día del primer vuelo',
]) {
  final band = bandOfType(type);
  return '${_typeNames[type]}: ${band.minAge} a ${band.maxAge} años $when';
}

/// Una fecha real escrita AAAA-MM-DD (rechaza 2026-02-31).
bool isRealCalendarDate(String value) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  if (m == null) return false;
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final date = DateTime.utc(y, mo, d);
  return date.year == y && date.month == mo && date.day == d;
}

/// Posterior a [today] (ambas AAAA-MM-DD; hoy es el día de Ecuador).
bool isFutureDate(String value, String today) => value.compareTo(today) > 0;

/// Más de 120 años cumplidos en [today].
bool isOlderThanMax(String birthDate, String today) =>
    ageAtDate(birthDate, today) > maxAge;

/// Suma años a una fecha; el 29 de febrero pasa al 28 si el año no es bisiesto.
String _shiftYears(String date, int years) {
  final p = date.split('-').map(int.parse).toList();
  final target = DateTime.utc(p[0] + years, p[1], p[2]);
  // Día 0 del mes siguiente = último día del mes buscado (28 de febrero).
  if (target.month != p[1]) {
    return formatYmd(DateTime.utc(p[0] + years, p[1] + 1, 0));
  }
  return formatYmd(target);
}

String _maxDay(String a, String b) => a.compareTo(b) > 0 ? a : b;

String _minDay(String a, String b) => a.compareTo(b) < 0 ? a : b;

/// Fechas de nacimiento (incluidas) que hacen a una persona de [type] el día
/// [referenceDay], sin pasar de [today] ni de 120 años.
({String min, String max}) birthDateRange(
  PassengerType type,
  String referenceDay,
  String today,
) {
  final band = bandOfType(type);
  final latest = _shiftYears(referenceDay, -band.minAge);
  final earliest = addDaysToDate(
    _shiftYears(referenceDay, -(band.maxAge + 1)),
    1,
  );
  final oldest = addDaysToDate(_shiftYears(today, -(maxAge + 1)), 1);
  return (min: _maxDay(earliest, oldest), max: _minDay(latest, today));
}

/// Cédula ecuatoriana (módulo 10), igual que `isValidEcuadorCedula` del backend.
bool isValidEcuadorCedula(String value) {
  if (!RegExp(r'^\d{10}$').hasMatch(value)) return false;
  final province = int.parse(value.substring(0, 2));
  if (!((province >= 1 && province <= 24) || province == 30)) return false;
  if (int.parse(value[2]) >= 6) return false;
  var sum = 0;
  for (var i = 0; i < 9; i++) {
    final product = int.parse(value[i]) * (i.isEven ? 2 : 1);
    sum += product > 9 ? product - 9 : product;
  }
  return (10 - (sum % 10)) % 10 == int.parse(value[9]);
}

/// El documento debe vencer después del día UTC del último vuelo, no ese día.
bool expiresAfterLastFlight(String expiry, String lastFlightDay) =>
    expiry.compareTo(lastFlightDay) > 0;

/// "AB 123", "ab-123" y "AB123" son el mismo documento.
String normalizeDocumentNumber(String value) =>
    value.replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '').toUpperCase();

const _accents = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'ã': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ñ': 'n',
  'ç': 'c',
};

/// Nombre sin tildes, recortado y en mayúsculas (para detectar repetidos).
String normalizePersonName(String value) {
  final b = StringBuffer();
  for (final rune in value.trim().toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    b.write(_accents[ch] ?? ch);
  }
  return b.toString().toUpperCase();
}

/// ¿Algún tramo cruza una frontera? Los países salen del catálogo de
/// aeropuertos; uno que falte cuenta como internacional (el backend pide
/// entonces los datos más estrictos).
bool isInternationalTrip(
  Iterable<({String origen, String destino})> legs,
  Map<String, String> countryOf,
) {
  return legs.any((leg) {
    final from = countryOf[leg.origen];
    final to = countryOf[leg.destino];
    return from == null || to == null || from != to;
  });
}
