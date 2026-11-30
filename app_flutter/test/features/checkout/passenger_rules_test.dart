import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/time/day_math.dart';
import 'package:ram_alliance_app/features/checkout/domain/passenger_draft.dart';
import 'package:ram_alliance_app/features/checkout/domain/passenger_rules.dart';
import 'package:ram_alliance_app/features/checkout/domain/passenger_validation.dart';

void main() {
  group('ageAtDate y las bandas', () {
    test(
      'cuenta años cumplidos y el cumpleaños del día de referencia cuenta',
      () {
        expect(ageAtDate('2024-11-10', '2026-11-09'), 1);
        expect(ageAtDate('2024-11-09', '2026-11-09'), 2);
        expect(ageAtDate('2014-11-10', '2026-11-09'), 11);
        expect(ageAtDate('2014-11-09', '2026-11-09'), 12);
        expect(ageAtDate('2008-11-10', '2026-11-09'), 17);
        expect(ageAtDate('2008-11-09', '2026-11-09'), 18);
      },
    );

    test('asigna tipo en los límites 1/2, 11/12, 17/18 y 120/121', () {
      expect([0, 1].map(expectedTypeForAge), [
        PassengerType.infant,
        PassengerType.infant,
      ]);
      expect([2, 11].map(expectedTypeForAge), [
        PassengerType.child,
        PassengerType.child,
      ]);
      expect([12, 17].map(expectedTypeForAge), [
        PassengerType.youth,
        PassengerType.youth,
      ]);
      expect([18, 120].map(expectedTypeForAge), [
        PassengerType.adult,
        PassengerType.adult,
      ]);
      expect(expectedTypeForAge(121), isNull);
      expect(expectedTypeForAge(-1), isNull);
    });

    test('escribe el rango de cada tipo en español', () {
      expect(
        ageRangeMessage(PassengerType.child),
        'Niño: 2 a 11 años el día del primer vuelo',
      );
      expect(
        ageRangeMessage(PassengerType.youth),
        'Joven: 12 a 17 años el día del primer vuelo',
      );
    });

    test('toma el día UTC de un vuelo', () {
      expect(flightDay('2026-12-01T03:00:00.000Z'), '2026-12-01');
      expect(flightDay('2026-12-01T23:30:00-05:00'), '2026-12-02');
    });
  });

  group('fechas', () {
    test('solo acepta días reales del calendario', () {
      expect(isRealCalendarDate('2026-02-28'), isTrue);
      expect(isRealCalendarDate('2028-02-29'), isTrue);
      expect(isRealCalendarDate('2026-02-29'), isFalse);
      expect(isRealCalendarDate('2026-13-01'), isFalse);
      expect(isRealCalendarDate('26-1-1'), isFalse);
    });

    test('rechaza nacimientos futuros y personas de más de 120 años', () {
      expect(isFutureDate('2026-11-10', '2026-11-09'), isTrue);
      expect(isFutureDate('2026-11-09', '2026-11-09'), isFalse);
      expect(isOlderThanMax('1905-11-09', '2026-11-09'), isTrue);
      expect(isOlderThanMax('1905-11-10', '2026-11-09'), isFalse);
    });

    test('el documento debe vencer después del último vuelo, no ese día', () {
      expect(expiresAfterLastFlight('2026-12-01', '2026-12-01'), isFalse);
      expect(expiresAfterLastFlight('2026-12-02', '2026-12-01'), isTrue);
    });
  });

  group('birthDateRange', () {
    const ref = '2026-11-09';
    const today = '2026-11-09';

    for (final type in PassengerType.values) {
      test('los límites de ${type.code} son exactamente los de su banda', () {
        final r = birthDateRange(type, ref, today);
        expect(expectedTypeForAge(ageAtDate(r.min, ref)), type);
        expect(expectedTypeForAge(ageAtDate(r.max, ref)), type);
        expect(
          expectedTypeForAge(ageAtDate(addDaysToDate(r.min, -1), ref)),
          isNot(type),
        );
        if (type != PassengerType.adult) {
          expect(
            expectedTypeForAge(ageAtDate(addDaysToDate(r.max, 1), ref)),
            isNot(type),
          );
        }
      });
    }

    test('nunca permite un nacimiento futuro, ni en un vuelo lejano', () {
      expect(
        birthDateRange(PassengerType.infant, '2027-06-01', today).max,
        today,
      );
    });

    test('maneja el 29 de febrero', () {
      final r = birthDateRange(PassengerType.child, '2028-02-29', '2028-02-29');
      expect(
        expectedTypeForAge(ageAtDate(r.min, '2028-02-29')),
        PassengerType.child,
      );
      expect(
        expectedTypeForAge(ageAtDate(r.max, '2028-02-29')),
        PassengerType.child,
      );
      // El último nacido que cumple 2 años el 29-feb-2028 nació el 28-feb-2026.
      expect(r.max, '2026-02-28');
    });
  });

  group('cédula ecuatoriana', () {
    test('acepta una cédula real y rechaza los errores comunes', () {
      expect(isValidEcuadorCedula('1710034065'), isTrue);
      expect(isValidEcuadorCedula('1710034066'), isFalse); // dígito verificador
      expect(isValidEcuadorCedula('171003406'), isFalse); // 9 dígitos
      expect(isValidEcuadorCedula('9910034065'), isFalse); // provincia
      expect(isValidEcuadorCedula('1760034065'), isFalse); // tercer dígito
      expect(isValidEcuadorCedula('17100340AB'), isFalse);
    });
  });

  group('documentos y viajes', () {
    test('compara documentos sin signos ni mayúsculas', () {
      expect(
        normalizeDocumentNumber('ab-123'),
        normalizeDocumentNumber('AB 123'),
      );
    });

    test('normaliza nombres sin tildes', () {
      expect(normalizePersonName(' José Ñandú '), 'JOSE NANDU');
    });

    test('es internacional si los países difieren o falta un aeropuerto', () {
      const countries = {'UIO': 'EC', 'GYE': 'EC', 'BOG': 'CO'};
      expect(
        isInternationalTrip([(origen: 'UIO', destino: 'GYE')], countries),
        isFalse,
      );
      expect(
        isInternationalTrip([(origen: 'UIO', destino: 'BOG')], countries),
        isTrue,
      );
      expect(
        isInternationalTrip([(origen: 'UIO', destino: 'XXX')], countries),
        isTrue,
      );
      expect(
        isInternationalTrip([
          (origen: 'UIO', destino: 'GYE'),
          (origen: 'GYE', destino: 'BOG'),
        ], countries),
        isTrue,
      );
    });
  });

  group('validatePassengerForm', () {
    const rules = PassengerRulesContext(
      firstFlightDay: '2026-12-05',
      lastFlightDay: '2026-12-05',
      international: false,
      today: '2026-11-30',
    );

    PassengerDraft adult({
      String id = 'ADT-1',
      String nombres = 'Ana',
      String apellidos = 'Pérez',
      String nacimiento = '1990-05-05',
      String doc = '1710034065',
    }) => PassengerDraft(
      id: id,
      tipo: PassengerType.adult,
      nombres: nombres,
      apellidos: apellidos,
      fechaNacimiento: nacimiento,
      docNumero: doc,
    );

    Map<String, String> validate(
      List<PassengerDraft> pax, {
      PassengerRulesContext context = rules,
    }) => validatePassengerForm(
      context,
      pax,
      correo: 'ana@correo.com',
      telefono: '+593 99 123 4567',
    );

    test('un pasajero correcto no tiene errores', () {
      expect(validate([adult()]), isEmpty);
    });

    test('pide los datos mínimos de cada campo', () {
      final errors = validate([
        adult(nombres: '', apellidos: 'P', nacimiento: '', doc: '12'),
      ]);
      expect(errors[passengerKey(0, 'nombres')], 'Ingresa al menos 2 letras');
      expect(errors[passengerKey(0, 'apellidos')], 'Ingresa al menos 2 letras');
      expect(
        errors[passengerKey(0, 'fechaNacimiento')],
        'Ingresa la fecha de nacimiento.',
      );
      expect(
        errors[passengerKey(0, 'documento.numero')],
        'Mínimo 4 caracteres',
      );
    });

    test('rechaza una cédula ecuatoriana inválida, no un pasaporte', () {
      final bad = validate([adult(doc: '1710034066')]);
      expect(
        bad[passengerKey(0, 'documento.numero')],
        contains('La cédula no es válida'),
      );
      final passport = validate([
        adult(doc: 'AB12345').copyWith(docTipo: 'PASSPORT'),
      ]);
      expect(passport, isEmpty);
    });

    test('la edad debe corresponder al tipo el día del primer vuelo', () {
      const child = PassengerDraft(
        id: 'CHD-1',
        tipo: PassengerType.child,
        nombres: 'Luis',
        apellidos: 'Pérez',
        fechaNacimiento: '2000-01-01',
        docNumero: 'AB12345',
        docTipo: 'PASSPORT',
      );
      final errors = validate([adult(), child]);
      expect(
        errors[passengerKey(1, 'fechaNacimiento')],
        'Niño: 2 a 11 años el día del primer vuelo. Con esta fecha tendrá 26 años.',
      );
    });

    test('el tipo debe seguir valiendo en el último vuelo', () {
      const trip = PassengerRulesContext(
        firstFlightDay: '2026-12-05',
        lastFlightDay: '2027-02-10',
        international: false,
        today: '2026-11-30',
      );
      // 11 años el 5-dic-2026, 12 el 1-ene-2027.
      const child = PassengerDraft(
        id: 'CHD-1',
        tipo: PassengerType.child,
        nombres: 'Luis',
        apellidos: 'Pérez',
        fechaNacimiento: '2015-01-01',
        docNumero: 'AB12345',
        docTipo: 'PASSPORT',
      );
      final errors = validate([adult(), child], context: trip);
      expect(
        errors[passengerKey(1, 'fechaNacimiento')],
        contains('El tipo cambia antes del último vuelo'),
      );
    });

    test('rechaza fechas futuras, imposibles y de más de 120 años', () {
      expect(
        validate([adult(nacimiento: '2026-12-01')])[passengerKey(
          0,
          'fechaNacimiento',
        )],
        'La fecha de nacimiento no puede ser futura.',
      );
      expect(
        validate([adult(nacimiento: '2026-02-31')])[passengerKey(
          0,
          'fechaNacimiento',
        )],
        'Ingresa una fecha de nacimiento válida.',
      );
      expect(
        validate([adult(nacimiento: '1890-01-01')])[passengerKey(
          0,
          'fechaNacimiento',
        )],
        'Revisa la fecha de nacimiento (más de 120 años).',
      );
    });

    test(
      'en un viaje internacional el vencimiento es obligatorio y posterior',
      () {
        const international = PassengerRulesContext(
          firstFlightDay: '2026-12-05',
          lastFlightDay: '2026-12-12',
          international: true,
          today: '2026-11-30',
        );
        final missing = validate([adult()], context: international);
        expect(
          missing[passengerKey(0, 'documento.vencimiento')],
          'Ingresa el vencimiento del documento: el viaje cruza fronteras.',
        );
        final early = validate([
          adult().copyWith(docVencimiento: '2026-12-12'),
        ], context: international);
        expect(
          early[passengerKey(0, 'documento.vencimiento')],
          'El documento debe vencer después del último vuelo del viaje.',
        );
        final ok = validate([
          adult().copyWith(docVencimiento: '2030-01-01'),
        ], context: international);
        expect(ok, isEmpty);
      },
    );

    test('detecta documentos y personas repetidas', () {
      final errors = validate([
        adult(),
        adult(id: 'ADT-2', nombres: 'Otra', apellidos: 'Persona'),
      ]);
      expect(
        errors[passengerKey(1, 'documento.numero')],
        'Este documento ya está en otro pasajero de la reserva.',
      );
      final same = validate([
        adult(),
        adult(id: 'ADT-2', doc: 'AB12345').copyWith(docTipo: 'PASSPORT'),
      ]);
      expect(
        same[passengerKey(1, 'nombres')],
        'Esta persona ya aparece en la reserva (mismo nombre y fecha de nacimiento).',
      );
    });

    test(
      'cada infante va con un adulto y un adulto lleva a un solo infante',
      () {
        PassengerDraft infant(String id, String? adultId, String name) =>
            PassengerDraft(
              id: id,
              tipo: PassengerType.infant,
              nombres: name,
              apellidos: 'Pérez',
              fechaNacimiento: '2026-01-10',
              docNumero: 'INF$id',
              docTipo: 'PASSPORT',
              asociadoA: adultId,
            );
        final none = validate([adult(), infant('INF-1', null, 'Beba')]);
        expect(
          none[passengerKey(1, 'asociadoA')],
          'Elige el adulto con el que viaja el infante.',
        );
        final two = validate([
          adult(),
          infant('INF-1', 'ADT-1', 'Beba'),
          infant('INF-2', 'ADT-1', 'Bebe'),
        ]);
        expect(
          two[passengerKey(2, 'asociadoA')],
          'Un adulto puede llevar como máximo un infante: elige otro adulto.',
        );
      },
    );

    test('valida el correo y el teléfono con código de país', () {
      final bad = validatePassengerForm(
        rules,
        [adult()],
        correo: 'no-es-correo',
        telefono: '099123',
      );
      expect(bad[contactEmailKey], 'Ingresa un correo electrónico válido');
      expect(
        bad[contactPhoneKey],
        'Ingresa un teléfono con código de país, por ejemplo +593 99 123 4567.',
      );
      final noPlus = validatePassengerForm(
        rules,
        [adult()],
        correo: 'a@b.co',
        telefono: '0991234567',
      );
      expect(
        noPlus[contactPhoneKey],
        'Empieza con "+" y el código de país, por ejemplo +593 99 123 4567.',
      );
      expect(cleanPhone('+593 (99) 123-4567'), '+593991234567');
    });
  });

  group('defaultPassengers', () {
    test('adultos, jóvenes, niños y luego infantes asociados a adultos', () {
      final list = defaultPassengers(
        adultos: 2,
        jovenes: 1,
        ninos: 1,
        infantes: 2,
      );
      expect(list.map((p) => p.id), [
        'ADT-1',
        'ADT-2',
        'YTH-1',
        'CHD-1',
        'INF-1',
        'INF-2',
      ]);
      expect(list[4].asociadoA, 'ADT-1');
      expect(list[5].asociadoA, 'ADT-2');
    });

    test('el cuerpo de un infante no lleva asientos y el de un adulto sí', () {
      final infant = defaultPassengers(
        adultos: 1,
        jovenes: 0,
        ninos: 0,
        infantes: 1,
      )[1];
      final seats = [
        {'trayectoId': 't1', 'asiento': '12A'},
      ];
      expect(infant.toJson(asientos: seats).containsKey('asientos'), isFalse);
      expect(infant.toJson()['asociadoA'], 'ADT-1');
      final adultJson = defaultPassengers(
        adultos: 1,
        jovenes: 0,
        ninos: 0,
        infantes: 0,
      ).first.toJson(asientos: seats);
      expect(adultJson['asientos'], seats);
      expect(adultJson.containsKey('asociadoA'), isFalse);
    });
  });
}
