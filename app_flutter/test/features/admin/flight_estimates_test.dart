import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/features/admin/domain/flight_estimates.dart';

void main() {
  test('calcula la distancia entre aeropuertos', () {
    expect(haversineKm(airportCoords['UIO']!, airportCoords['UIO']!), 0);
    final uioGye = haversineKm(airportCoords['UIO']!, airportCoords['GYE']!);
    expect(uioGye, greaterThan(250));
    expect(uioGye, lessThan(290));
  });

  test('estima la duración por distancia, en múltiplos de 5 minutos', () {
    final short = estimateDurationMinutes('UIO', 'GYE')!;
    expect(short, inInclusiveRange(50, 70));
    expect(short % 5, 0);
    final long = estimateDurationMinutes('uio', 'MAD')!;
    expect(long, inInclusiveRange(600, 720));
  });

  test('un aeropuerto desconocido o el mismo no tienen estimación', () {
    expect(estimateDurationMinutes('UIO', 'XXX'), isNull);
    expect(estimatePriceUsd('XXX', 'UIO'), isNull);
    expect(estimateDurationMinutes('UIO', 'UIO'), isNull);
    expect(suggestDuration('UIO', 'XXX'), isNull);
    expect(suggestPrice('UIO', 'XXX'), isNull);
  });

  test('la tarifa por distancia tiene piso y se calibra con el seed', () {
    expect(estimatePriceUsd('UIO', 'GYE'), 55);
    final mad = estimatePriceUsd('UIO', 'MAD')!;
    expect(mad, greaterThan(650));
    expect(mad, lessThan(900));
  });

  test('prefiere los vuelos de la misma ruta y da su rango', () {
    const existing = [
      RouteFlight(
        origen: 'UIO',
        destino: 'GYE',
        duracionMinutos: 50,
        precioBaseUsd: 74,
      ),
      RouteFlight(
        origen: 'UIO',
        destino: 'GYE',
        duracionMinutos: 55,
        precioBaseUsd: 78,
      ),
      RouteFlight(
        origen: 'UIO',
        destino: 'GYE',
        duracionMinutos: 50,
        precioBaseUsd: 90,
      ),
      RouteFlight(
        origen: 'GYE',
        destino: 'UIO',
        duracionMinutos: 99,
        precioBaseUsd: 999,
      ),
    ];
    final price = suggestPrice('UIO', 'GYE', existing)!;
    expect(price.amount, 78);
    expect(price.min, 74);
    expect(price.max, 90);
    expect(price.source, SuggestionSource.ruta);
    final duration = suggestDuration('UIO', 'GYE', existing)!;
    expect(duration.minutes, 50);
    expect(duration.source, SuggestionSource.ruta);
    expect(suggestPrice('UIO', 'GYE')!.source, SuggestionSource.distancia);
  });
}
