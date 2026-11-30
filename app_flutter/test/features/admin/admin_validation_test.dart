import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_validation.dart';

String _future() {
  final at = DateTime.now().toUtc().add(const Duration(days: 3, hours: -5));
  return at.toIso8601String().substring(0, 16);
}

NewFlightDraft _flight({
  String codigo = 'la900',
  String aerolinea = 'LATAM',
  String origen = 'BOG',
  String destino = 'SCL',
  String? salida,
  String duracion = '240',
  String precio = '120.50',
  String capacidad = '180',
}) => NewFlightDraft(
  codigoVuelo: codigo,
  aerolinea: aerolinea,
  origen: origen,
  destino: destino,
  salida: salida ?? _future(),
  duracionMinutos: duracion,
  precioBaseUsd: precio,
  capacidad: capacidad,
);

void main() {
  setUpAll(initTime);

  group('aeropuerto', () {
    const valid = AirportDraft(
      iata: 'loh',
      ciudad: 'Loja',
      nombre: 'Camilo Ponce Enríquez',
    );

    test('acepta un aeropuerto válido y normaliza los códigos', () {
      expect(validateAirport(valid), isEmpty);
      expect(valid.normalized.iata, 'LOH');
    });

    test('el IATA son exactamente 3 letras', () {
      for (final bad in ['LO', 'LOHA', 'L0H', '']) {
        expect(
          validateAirport(
            AirportDraft(iata: bad, ciudad: 'Loja', nombre: 'Aeropuerto'),
          ),
          contains('iata'),
          reason: bad,
        );
      }
    });

    test('el país son 2 letras y la zona debe ser IANA real', () {
      expect(
        validateAirport(
          const AirportDraft(
            iata: 'LOH',
            ciudad: 'Loja',
            nombre: 'A',
            pais: 'ECU',
          ),
        ),
        contains('pais'),
      );
      for (final zone in ['Ecuador', 'America/Nowhere', 'GMT+5', '']) {
        expect(
          validateAirport(
            AirportDraft(
              iata: 'LOH',
              ciudad: 'Loja',
              nombre: 'A',
              zonaHoraria: zone,
            ),
          ),
          contains('zonaHoraria'),
          reason: zone,
        );
      }
      expect(isIanaZone('Pacific/Galapagos'), isTrue);
      expect(isIanaZone('America/Argentina/Buenos_Aires'), isTrue);
      expect(isIanaZone('UTC'), isTrue);
    });

    test('limita la longitud de ciudad y nombre', () {
      final errors = validateAirport(
        AirportDraft(
          iata: 'LOH',
          ciudad: 'x' * 101,
          nombre: 'y' * 151,
          paisNombre: ' ',
        ),
      );
      expect(errors.keys, containsAll(['ciudad', 'nombre', 'paisNombre']));
    });
  });

  group('vuelo nuevo', () {
    test('acepta un vuelo válido', () {
      expect(validateNewFlight(_flight()), isEmpty);
    });

    test('rechaza lo que React rechaza', () {
      final cases = <(String, NewFlightDraft)>[
        ('codigoVuelo', _flight(codigo: 'LAX')),
        ('codigoVuelo', _flight(codigo: 'LA12345')),
        ('origen', _flight(origen: '')),
        ('destino', _flight(destino: 'BOG')),
        ('salida', _flight(salida: '2020-01-01T10:00')),
        ('duracionMinutos', _flight(duracion: '10')),
        ('duracionMinutos', _flight(duracion: '1501')),
        ('precioBaseUsd', _flight(precio: '0')),
        ('precioBaseUsd', _flight(precio: '10.123')),
        ('capacidad', _flight(capacidad: '401')),
        ('capacidad', _flight(capacidad: '0')),
        ('aerolinea', _flight(aerolinea: 'L')),
      ];
      for (final (key, draft) in cases) {
        expect(validateNewFlight(draft).keys, contains(key), reason: key);
      }
    });

    test('la capacidad vacía vale (el servidor usa 180)', () {
      expect(validateNewFlight(_flight(capacidad: '')), isEmpty);
    });

    test('el precio acepta coma decimal', () {
      expect(validateNewFlight(_flight(precio: '99,5')), isEmpty);
      expect(toNumber('99,5'), 99.5);
    });
  });

  group('edición y reprogramación', () {
    test('valida la edición', () {
      expect(
        validateEditFlight(
          const EditFlightDraft(
            aerolinea: 'LATAM',
            precioBaseUsd: '99',
            duracionMinutos: '90',
            capacidadTotal: '150',
          ),
        ),
        isEmpty,
      );
      expect(
        validateEditFlight(
          const EditFlightDraft(
            aerolinea: 'L',
            precioBaseUsd: '99',
            duracionMinutos: '90',
            capacidadTotal: '150',
          ),
        ),
        contains('aerolinea'),
      );
      expect(
        validateEditFlight(
          const EditFlightDraft(
            aerolinea: 'LATAM',
            precioBaseUsd: '99',
            duracionMinutos: '90',
          ),
        ),
        contains('capacidadTotal'),
      );
    });

    test('reprogramar exige una salida futura', () {
      expect(validateReschedule(nuevaSalida: _future()), isEmpty);
      expect(
        validateReschedule(nuevaSalida: '2020-01-01T10:00'),
        contains('nuevaSalida'),
      );
      expect(validateReschedule(nuevaSalida: ''), contains('nuevaSalida'));
    });
  });

  group('hora de Ecuador (UTC-5)', () {
    test('convierte entre la hora escrita y el instante', () {
      expect(ecuadorLocalToIso('2030-03-04T05:06'), '2030-03-04T10:06:00.000Z');
      expect(ecuadorLocalToIso('2030-03-04T21:30'), '2030-03-05T02:30:00.000Z');
      expect(isoToEcuadorLocal('2030-03-04T10:06:00.000Z'), '2030-03-04T05:06');
      expect(isoToEcuadorLocal('2030-03-05T02:30:00.000Z'), '2030-03-04T21:30');
    });

    test('«futuro» se juzga en hora de Ecuador', () {
      final now = DateTime.utc(2030, 3, 4, 12); // 07:00 en Ecuador
      expect(isFutureEcuador('2030-03-04T08:00', now: now), isTrue);
      expect(isFutureEcuador('2030-03-04T06:59', now: now), isFalse);
      expect(isFutureEcuador('2030-02-31T08:00', now: now), isFalse);
      expect(isFutureEcuador('basura', now: now), isFalse);
    });
  });

  group('estado del vuelo', () {
    test('un vuelo retrasado necesita la salida estimada', () {
      expect(
        validateFlightStatus(status: 'DELAYED'),
        contains('estimatedDepartureAt'),
      );
      expect(
        validateFlightStatus(
          status: 'DELAYED',
          estimatedDepartureAt: '2030-03-04T08:00',
        ),
        isEmpty,
      );
    });

    test('exige un estado y limita puerta y motivo', () {
      expect(validateFlightStatus(status: ''), contains('status'));
      final e = validateFlightStatus(
        status: 'BOARDING',
        departureGate: 'B1234567890',
        reason: 'ab',
      );
      expect(e.keys, containsAll(['departureGate', 'reason']));
    });
  });
}
