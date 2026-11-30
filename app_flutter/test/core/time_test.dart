import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';

void main() {
  setUpAll(initTime);

  test('formatDateTime muestra la hora de Ecuador (UTC-5)', () {
    expect(formatDateTime('2026-10-15T13:00:00.000Z'), '15 oct 2026, 08:00');
    // Cruza la medianoche hacia el día anterior.
    expect(formatDateTime('2026-01-01T02:30:00Z'), '31 dic 2025, 21:30');
  });

  test('formatDateTime acepta otra zona (Galápagos UTC-6)', () {
    expect(
      formatDateTime('2026-10-15T13:00:00Z', 'Pacific/Galapagos'),
      '15 oct 2026, 07:00',
    );
    // Una zona desconocida cae en Ecuador en vez de fallar.
    expect(
      formatDateTime('2026-10-15T13:00:00Z', 'Mars/Olympus'),
      '15 oct 2026, 08:00',
    );
  });

  test('formatDateTime devuelve el texto original si no es una fecha', () {
    expect(formatDateTime('no-es-fecha'), 'no-es-fecha');
  });

  test('formatDay escribe el día en español', () {
    expect(formatDay('2026-10-15T13:00:00Z'), '15 de octubre de 2026');
    expect(formatDay('2026-10-16T02:00:00Z'), '15 de octubre de 2026');
  });

  test('formatShortDay es compacto', () {
    expect(formatShortDay('2026-11-14T15:00:00Z'), 'sáb 14 nov');
  });

  test('ecuadorDay da el día calendario de Ecuador', () {
    expect(ecuadorDay('2026-10-15T04:59:00Z'), '2026-10-14');
    expect(ecuadorDay('2026-10-15T05:00:00Z'), '2026-10-15');
    expect(ecuadorDay('2026-10-15T23:30:00Z'), '2026-10-15');
  });

  test('todayEcuador usa el día de Ecuador, no el de UTC', () {
    expect(todayEcuador(DateTime.utc(2026, 5, 2, 3)), '2026-05-01');
  });

  test('ecuadorLocalToIso convierte a UTC como toISOString()', () {
    expect(ecuadorLocalToIso('2026-10-15T08:00'), '2026-10-15T13:00:00.000Z');
    expect(ecuadorLocalToIso('2026-12-31T23:30'), '2027-01-01T04:30:00.000Z');
    expect(() => ecuadorLocalToIso('2026-10-15 08:00'), throwsFormatException);
  });

  test('isoToEcuadorLocal es la inversa', () {
    expect(isoToEcuadorLocal('2026-10-15T13:00:00.000Z'), '2026-10-15T08:00');
    final iso = ecuadorLocalToIso('2026-03-09T17:45');
    expect(isoToEcuadorLocal(iso), '2026-03-09T17:45');
  });
}
