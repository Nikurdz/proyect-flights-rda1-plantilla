import 'package:flutter/foundation.dart' show immutable;

/// Máximo de pasajeros por orden (`MAX_PASSENGERS_PER_ORDER` del backend).
const maxPassengers = 9;

/// Cuántos pasajeros de cada tipo: adultos, jóvenes (12-17), niños (2-11) y
/// bebés (< 2, en brazos).
@immutable
class PassengerCounts {
  const PassengerCounts({
    this.adt = 1,
    this.yth = 0,
    this.chd = 0,
    this.inf = 0,
  });

  final int adt;
  final int yth;
  final int chd;
  final int inf;

  int get total => adt + yth + chd + inf;

  /// Quienes ocupan asiento (los bebés van en brazos).
  int get seatsNeeded => adt + yth + chd;

  PassengerCounts copyWith({int? adt, int? yth, int? chd, int? inf}) =>
      PassengerCounts(
        adt: adt ?? this.adt,
        yth: yth ?? this.yth,
        chd: chd ?? this.chd,
        inf: inf ?? this.inf,
      );

  @override
  bool operator ==(Object other) =>
      other is PassengerCounts &&
      other.adt == adt &&
      other.yth == yth &&
      other.chd == chd &&
      other.inf == inf;

  @override
  int get hashCode => Object.hash(adt, yth, chd, inf);
}

/// Tipo de cambio de un contador de pasajeros.
enum PassengerKind { adt, yth, chd, inf }

/// Aplica [delta] al contador [kind] con las reglas del selector de React:
/// al menos un adulto, máximo [maxTotal] en total y nunca más bebés que
/// adultos (jóvenes y niños no cuentan para ese tope).
PassengerCounts updatePassengerCounts(
  PassengerCounts counts,
  PassengerKind kind,
  int delta, {
  int maxTotal = maxPassengers,
}) {
  switch (kind) {
    case PassengerKind.adt:
      final next = (counts.adt + delta).clamp(1, 1 << 20);
      final candidate = counts.copyWith(adt: next);
      if (candidate.total > maxTotal) return counts;
      return candidate.inf > next ? candidate.copyWith(inf: next) : candidate;
    case PassengerKind.yth:
      final next = (counts.yth + delta).clamp(0, 1 << 20);
      final candidate = counts.copyWith(yth: next);
      return candidate.total > maxTotal ? counts : candidate;
    case PassengerKind.chd:
      final next = (counts.chd + delta).clamp(0, 1 << 20);
      final candidate = counts.copyWith(chd: next);
      return candidate.total > maxTotal ? counts : candidate;
    case PassengerKind.inf:
      final next = (counts.inf + delta).clamp(0, 1 << 20);
      final candidate = counts.copyWith(inf: next);
      if (next > counts.adt || candidate.total > maxTotal) return counts;
      return candidate;
  }
}

/// Criterios de ordenamiento de la API.
enum Ordenamiento {
  recomendado('RECOMENDADO', 'Recomendado'),
  masBaratos('MAS_BARATOS', 'Precio más bajo'),
  masRapidos('MAS_RAPIDOS', 'Menor duración'),
  salidaTemprano('SALIDA_TEMPRANO', 'Salida más temprano'),
  salidaTarde('SALIDA_TARDE', 'Salida más tarde'),
  llegadaTemprano('LLEGADA_TEMPRANO', 'Llegada más temprano'),
  llegadaTarde('LLEGADA_TARDE', 'Llegada más tarde');

  Ordenamiento(this.code, this.label);

  final String code;
  final String label;

  static Ordenamiento fromCode(String? code) => Ordenamiento.values.firstWhere(
    (o) => o.code == code,
    orElse: () => Ordenamiento.recomendado,
  );
}

/// Criterios de una búsqueda (la dirección de resultados los lleva en la URL).
@immutable
class SearchParams {
  const SearchParams({
    this.origin,
    this.destination,
    this.outbound,
    this.inbound,
    this.trip = 'OW',
    this.passengers = const PassengerCounts(),
    this.sort = Ordenamiento.recomendado,
  });

  /// Lee los parámetros de la URL de resultados con los mismos valores por
  /// defecto que `ResultsPage` de React.
  factory SearchParams.fromQuery(Map<String, String> q) {
    int count(String key, int fallback) {
      final n = int.tryParse(q[key] ?? '');
      return n == null || n == 0 ? fallback : n;
    }

    final inbound = _blankToNull(q['inbound']);
    final trip = q['trip'] == 'RT' || q['trip'] == 'OW'
        ? q['trip']!
        : (inbound != null ? 'RT' : 'OW');
    return SearchParams(
      origin: _blankToNull(q['origin']),
      destination: _blankToNull(q['destination']),
      outbound: _blankToNull(q['outbound']),
      inbound: inbound,
      trip: trip,
      passengers: PassengerCounts(
        adt: count('adt', 1),
        yth: count('yth', 0),
        chd: count('chd', 0),
        inf: count('inf', 0),
      ),
      sort: Ordenamiento.fromCode(q['sort']),
    );
  }

  final String? origin;
  final String? destination;
  final String? outbound;
  final String? inbound;

  /// `RT` (ida y vuelta) u `OW` (solo ida).
  final String trip;
  final PassengerCounts passengers;
  final Ordenamiento sort;

  bool get isRoundTrip => trip == 'RT';

  /// Parámetros de `GET disponibilidad` (la cabina es siempre económica).
  Map<String, Object?> toApiQuery() => {
    if (origin != null) 'origin': origin,
    if (destination != null) 'destination': destination,
    if (outbound != null) 'outbound': outbound,
    if (isRoundTrip && inbound != null) 'inbound': inbound,
    'adt': passengers.adt,
    if (passengers.yth > 0) 'yth': passengers.yth,
    'chd': passengers.chd,
    'inf': passengers.inf,
    'trip': trip,
    'sort': sort.code,
    'cabin': 'ECONOMY',
  };

  SearchParams copyWith({
    String? outbound,
    String? inbound,
    Ordenamiento? sort,
  }) => SearchParams(
    origin: origin,
    destination: destination,
    outbound: outbound ?? this.outbound,
    inbound: inbound ?? this.inbound,
    trip: trip,
    passengers: passengers,
    sort: sort ?? this.sort,
  );

  /// Lo que decide si el vuelo de ida elegido sigue valiendo. La fecha de
  /// vuelta no entra a propósito: cambiar el día de regreso conserva la ida.
  String get outboundKey => [
    origin,
    destination,
    outbound,
    trip,
    passengers.adt,
    passengers.yth,
    passengers.chd,
    passengers.inf,
  ].join('|');

  @override
  bool operator ==(Object other) =>
      other is SearchParams &&
      other.origin == origin &&
      other.destination == destination &&
      other.outbound == outbound &&
      (!isRoundTrip || other.inbound == inbound) &&
      other.trip == trip &&
      other.passengers == passengers &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(
    origin,
    destination,
    outbound,
    isRoundTrip ? inbound : null,
    trip,
    passengers,
    sort,
  );
}

String? _blankToNull(String? v) => v == null || v.isEmpty ? null : v;

/// URL de resultados de una búsqueda; jóvenes, niños y bebés solo se escriben
/// si hay alguno.
String buildSearchPath({
  required String origin,
  required String destination,
  required String outbound,
  required String trip,
  required PassengerCounts passengers,
  String? inbound,
  String? sort,
}) {
  final query = <String, String>{
    'origin': origin,
    'destination': destination,
    'outbound': outbound,
    if (trip == 'RT' && inbound != null && inbound.isNotEmpty)
      'inbound': inbound,
    'trip': trip,
    'adt': '${passengers.adt}',
    if (passengers.yth > 0) 'yth': '${passengers.yth}',
    if (passengers.chd > 0) 'chd': '${passengers.chd}',
    if (passengers.inf > 0) 'inf': '${passengers.inf}',
    'sort': ?sort,
  };
  return Uri(path: '/resultados', queryParameters: query).toString();
}

String _plural(int count, String one, String many) =>
    '$count ${count == 1 ? one : many}';

/// "2 adultos, 1 niño, 1 bebé".
String describePassengers(PassengerCounts c) {
  final parts = [
    _plural(c.adt, 'adulto', 'adultos'),
    if (c.yth > 0) _plural(c.yth, 'joven', 'jóvenes'),
    if (c.chd > 0) _plural(c.chd, 'niño', 'niños'),
    if (c.inf > 0) _plural(c.inf, 'bebé', 'bebés'),
  ];
  return parts.join(', ');
}

// --- Destacar la mejor opción de una lista (equivale a `lib/best-value.ts`).

double? _toNumber(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  final n = double.tryParse(value.toString());
  return n != null && n.isFinite ? n : null;
}

/// Posición del menor total, o -1 si no hay con qué comparar (menos de dos
/// precios o todos iguales).
int lowestTotalIndex(List<Object?> totals) {
  final priced = totals.map(_toNumber).toList();
  final valid = priced.whereType<double>().toList();
  if (valid.length < 2) return -1;
  final min = valid.reduce((a, b) => a < b ? a : b);
  if (valid.every((n) => n == min)) return -1;
  return priced.indexOf(min);
}

/// Posición del único valor mínimo (p. ej. duración), o -1 si hay empate.
int uniqueMinIndex(List<Object?> values) {
  final nums = values.map(_toNumber).toList();
  final valid = nums.whereType<double>().toList();
  if (valid.length < 2) return -1;
  final min = valid.reduce((a, b) => a < b ? a : b);
  if (valid.where((n) => n == min).length != 1) return -1;
  return nums.indexOf(min);
}

/// Posición de la única opción marcada, o -1 si ninguna o varias.
int onlyFlaggedIndex(List<bool> flags) {
  final first = flags.indexOf(true);
  return first >= 0 && flags.lastIndexOf(true) == first ? first : -1;
}

/// Total del grupo a partir del precio por adulto, en centavos. Adultos y
/// jóvenes pagan tarifa de adulto, así que solo es exacto sin niños ni bebés:
/// en ese caso devuelve `null`.
int? groupTotalMinorFromAdultPrice(int? adultMinor, PassengerCounts group) {
  if (adultMinor == null || group.chd > 0 || group.inf > 0) return null;
  return adultMinor * (group.adt + group.yth);
}
