/// Estimaciones de ayuda para crear vuelos, calculadas solo en la app (el
/// servidor no las conoce). Son sugerencias: la persona puede cambiarlas.
/// Portadas de `frontend/src/lib/flight-estimates.ts`.
library;

import 'dart:math' as math;

/// Coordenadas (latitud, longitud) de los aeropuertos del seed. Uno fuera de la
/// tabla no tiene estimación.
const airportCoords = <String, (double, double)>{
  'UIO': (-0.1292, -78.3575),
  'GYE': (-2.1574, -79.8836),
  'CUE': (-2.8895, -78.9844),
  'LOH': (-3.9959, -79.3719),
  'MEC': (-0.9461, -80.6788),
  'ESM': (0.9785, -79.6266),
  'LGQ': (0.0930, -76.8675),
  'OCC': (-0.4629, -76.9868),
  'GPS': (-0.4538, -90.2659),
  'SCY': (-0.9102, -89.6174),
  'BOG': (4.7016, -74.1469),
  'MDE': (6.1645, -75.4231),
  'CLO': (3.5432, -76.3816),
  'CTG': (10.4424, -75.5130),
  'LIM': (-12.0219, -77.1143),
  'CUZ': (-13.5357, -71.9388),
  'PTY': (9.0714, -79.3835),
  'SCL': (-33.3930, -70.7858),
  'EZE': (-34.8222, -58.5358),
  'GRU': (-23.4356, -46.4731),
  'MIA': (25.7959, -80.2870),
  'MAD': (40.4719, -3.5626),
};

const _earthRadiusKm = 6371.0;
const _cruiseKmh = 800.0;
const _groundAndClimbMinutes = 30.0;
const _usdPerKm = 0.09;
const _priceFloorUsd = 55;

/// Mismo tope que el DTO del servidor.
const maxBasePriceUsd = 5000;
const _minDuration = 20;
const _maxDuration = 1500;

double _rad(double deg) => deg * math.pi / 180;

/// Distancia entre dos puntos de la Tierra, en km (fórmula de Haversine).
double haversineKm((double, double) a, (double, double) b) {
  final dLat = _rad(b.$1 - a.$1);
  final dLon = _rad(b.$2 - a.$2);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(a.$1)) *
          math.cos(_rad(b.$1)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * _earthRadiusKm * math.asin(math.min(1, math.sqrt(h)));
}

String _code(String s) => s.trim().toUpperCase();

/// Distancia entre dos aeropuertos por su código IATA, o `null` si falta uno
/// en la tabla.
double? routeDistanceKm(String origin, String destination) {
  final a = airportCoords[_code(origin)];
  final b = airportCoords[_code(destination)];
  if (a == null || b == null) return null;
  return haversineKm(a, b);
}

/// Duración por distancia: ~800 km/h más 30 min, redondeada a 5 min y dentro de
/// lo que acepta el servidor.
int? estimateDurationMinutes(String origin, String destination) {
  final km = routeDistanceKm(origin, destination);
  if (km == null || _code(origin) == _code(destination)) return null;
  final minutes =
      (((km / _cruiseKmh) * 60 + _groundAndClimbMinutes) / 5).round() * 5;
  return minutes.clamp(_minDuration, _maxDuration);
}

/// Tarifa por distancia: ~0.09 USD/km con piso de 55 USD (calibrada con el
/// seed), nunca sobre el tope.
int? estimatePriceUsd(String origin, String destination) {
  final km = routeDistanceKm(origin, destination);
  if (km == null || _code(origin) == _code(destination)) return null;
  return (km * _usdPerKm).round().clamp(_priceFloorUsd, maxBasePriceUsd);
}

/// Un vuelo ya cargado de la ruta, para sugerir con lo que hay.
class RouteFlight {
  const RouteFlight({
    required this.origen,
    required this.destino,
    required this.duracionMinutos,
    required this.precioBaseUsd,
  });

  final String origen;
  final String destino;
  final int duracionMinutos;
  final double precioBaseUsd;
}

enum SuggestionSource { ruta, distancia }

class PriceSuggestion {
  const PriceSuggestion({
    required this.amount,
    required this.source,
    this.min,
    this.max,
  });

  final double amount;
  final SuggestionSource source;

  /// Rango de los vuelos existentes de la ruta; `null` si sale de la distancia.
  final double? min;
  final double? max;

  bool get hasRange => min != null && max != null;
}

class DurationSuggestion {
  const DurationSuggestion({required this.minutes, required this.source});

  final int minutes;
  final SuggestionSource source;
}

bool _sameRoute(RouteFlight f, String origin, String destination) =>
    _code(f.origen) == _code(origin) && _code(f.destino) == _code(destination);

double _median(List<num> values) {
  final sorted = [...values]..sort();
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[mid].toDouble()
      : (sorted[mid - 1] + sorted[mid]) / 2;
}

/// Duración de un vuelo existente de la misma ruta (la mediana); si no hay, la
/// calculada por distancia; si falta un aeropuerto, `null`.
DurationSuggestion? suggestDuration(
  String origin,
  String destination, [
  List<RouteFlight> existing = const [],
]) {
  final same = existing.where((f) => _sameRoute(f, origin, destination));
  if (same.isNotEmpty) {
    return DurationSuggestion(
      minutes: _median([for (final f in same) f.duracionMinutos]).round(),
      source: SuggestionSource.ruta,
    );
  }
  final minutes = estimateDurationMinutes(origin, destination);
  return minutes == null
      ? null
      : DurationSuggestion(
          minutes: minutes,
          source: SuggestionSource.distancia,
        );
}

/// Tarifa: mediana (y rango) de los vuelos existentes de la ruta; si no hay,
/// por distancia; si falta un aeropuerto, `null`.
PriceSuggestion? suggestPrice(
  String origin,
  String destination, [
  List<RouteFlight> existing = const [],
]) {
  final same = existing
      .where((f) => _sameRoute(f, origin, destination))
      .toList();
  if (same.isNotEmpty) {
    final prices = [for (final f in same) f.precioBaseUsd];
    return PriceSuggestion(
      amount: math.min(
        maxBasePriceUsd.toDouble(),
        (_median(prices) * 100).round() / 100,
      ),
      min: prices.reduce(math.min),
      max: prices.reduce(math.max),
      source: SuggestionSource.ruta,
    );
  }
  final amount = estimatePriceUsd(origin, destination);
  return amount == null
      ? null
      : PriceSuggestion(
          amount: amount.toDouble(),
          source: SuggestionSource.distancia,
        );
}
