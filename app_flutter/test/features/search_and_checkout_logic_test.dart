import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/api/models/monto.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/time/day_math.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/util/uuid.dart';
import 'package:ram_alliance_app/features/checkout/domain/checkout_logic.dart';
import 'package:ram_alliance_app/features/orders/domain/tickets.dart';
import 'package:ram_alliance_app/features/search/domain/search_params.dart';

void main() {
  setUpAll(initTime);

  group('buildSearchPath', () {
    test('escribe niños y bebés solo si hay', () {
      expect(
        buildSearchPath(
          origin: 'BOG',
          destination: 'MDE',
          outbound: '2026-10-12',
          trip: 'OW',
          passengers: const PassengerCounts(),
          sort: 'MAS_BARATOS',
        ),
        '/resultados?origin=BOG&destination=MDE&outbound=2026-10-12&trip=OW&adt=1&sort=MAS_BARATOS',
      );
    });

    test('lleva el grupo elegido, jóvenes incluidos', () {
      final path = buildSearchPath(
        origin: 'BOG',
        destination: 'MDE',
        outbound: '2026-10-12',
        trip: 'OW',
        passengers: const PassengerCounts(adt: 2, yth: 2, chd: 1, inf: 1),
      );
      final q = Uri.parse(path).queryParameters;
      expect([q['adt'], q['yth'], q['chd'], q['inf']], ['2', '2', '1', '1']);
    });

    test('la vuelta solo va en ida y vuelta', () {
      String path(String trip) => buildSearchPath(
        origin: 'BOG',
        destination: 'MDE',
        outbound: '2026-10-12',
        inbound: '2026-10-19',
        trip: trip,
        passengers: const PassengerCounts(),
      );
      expect(path('RT'), contains('inbound=2026-10-19'));
      expect(path('OW'), isNot(contains('inbound')));
    });
  });

  group('SearchParams', () {
    const base = SearchParams(
      origin: 'BOG',
      destination: 'SCL',
      outbound: '2026-10-14',
      trip: 'RT',
      passengers: PassengerCounts(adt: 2, inf: 1),
    );

    test('la clave de la ida ignora la fecha de vuelta', () {
      expect(
        base.copyWith(inbound: '2026-10-20').outboundKey,
        base.copyWith(inbound: '2026-10-25').outboundKey,
      );
    });

    test('la clave cambia con todo lo que invalida la ida elegida', () {
      final key = base.outboundKey;
      expect(base.copyWith(outbound: '2026-10-15').outboundKey, isNot(key));
      expect(
        const SearchParams(
          origin: 'BOG',
          destination: 'LIM',
          outbound: '2026-10-14',
          trip: 'RT',
          passengers: PassengerCounts(adt: 2, inf: 1),
        ).outboundKey,
        isNot(key),
      );
      expect(
        const SearchParams(
          origin: 'BOG',
          destination: 'SCL',
          outbound: '2026-10-14',
          trip: 'RT',
          passengers: PassengerCounts(adt: 3, inf: 1),
        ).outboundKey,
        isNot(key),
      );
    });

    test('lee la URL con los mismos valores por defecto que React', () {
      final p = SearchParams.fromQuery(const {
        'origin': 'UIO',
        'destination': 'GYE',
        'outbound': '2026-12-05',
        'inbound': '2026-12-12',
        'yth': '1',
        'sort': 'MAS_BARATOS',
      });
      expect(p.trip, 'RT'); // sin `trip` pero con vuelta
      expect(p.passengers, const PassengerCounts(yth: 1));
      expect(p.sort, Ordenamiento.masBaratos);
      expect(SearchParams.fromQuery(const {}).passengers.adt, 1);
      expect(SearchParams.fromQuery(const {}).sort, Ordenamiento.recomendado);
    });

    test('la consulta a la API es económica y manda yth solo si hay', () {
      final q = base.toApiQuery();
      expect(q['cabin'], 'ECONOMY');
      expect(q['trip'], 'RT');
      expect(q.containsKey('yth'), isFalse);
      expect(q['adt'], 2);
      expect(q['inf'], 1);
      final yq = const SearchParams(passengers: PassengerCounts(yth: 2))
          .toApiQuery();
      expect(yq['yth'], 2);
    });
  });

  group('contadores de pasajeros', () {
    test('al menos un adulto y máximo 9', () {
      var c = const PassengerCounts();
      c = updatePassengerCounts(c, PassengerKind.adt, -1);
      expect(c.adt, 1);
      for (var i = 0; i < 12; i++) {
        c = updatePassengerCounts(c, PassengerKind.chd, 1);
      }
      expect(c.total, 9);
    });

    test('nunca más bebés que adultos; quitar adultos recorta los bebés', () {
      var c = const PassengerCounts(adt: 2);
      c = updatePassengerCounts(c, PassengerKind.inf, 1);
      c = updatePassengerCounts(c, PassengerKind.inf, 1);
      c = updatePassengerCounts(c, PassengerKind.inf, 1);
      expect(c.inf, 2);
      c = updatePassengerCounts(c, PassengerKind.adt, -1);
      expect(c.adt, 1);
      expect(c.inf, 1);
    });

    test('jóvenes y niños no cuentan para el tope de bebés', () {
      var c = const PassengerCounts();
      c = updatePassengerCounts(c, PassengerKind.yth, 2);
      c = updatePassengerCounts(c, PassengerKind.chd, 2);
      c = updatePassengerCounts(c, PassengerKind.inf, 1);
      expect(c.inf, 1);
      c = updatePassengerCounts(c, PassengerKind.inf, 1);
      expect(c.inf, 1);
    });

    test('describe el grupo en español', () {
      expect(describePassengers(const PassengerCounts()), '1 adulto');
      expect(
        describePassengers(const PassengerCounts(adt: 2, chd: 1, inf: 1)),
        '2 adultos, 1 niño, 1 bebé',
      );
      expect(
        describePassengers(const PassengerCounts(adt: 3, chd: 2, inf: 2)),
        '3 adultos, 2 niños, 2 bebés',
      );
      expect(
        describePassengers(const PassengerCounts(yth: 1)),
        '1 adulto, 1 joven',
      );
    });
  });

  group('destacar la mejor opción', () {
    test('lowestTotalIndex', () {
      expect(lowestTotalIndex(['85.10', '80.50', '95']), 1);
      expect(lowestTotalIndex(['80.50', '80.50']), -1); // todos iguales
      expect(lowestTotalIndex(['80.50']), -1); // nada con qué comparar
      expect(lowestTotalIndex([null, '70.00', 'x']), -1);
    });

    test('uniqueMinIndex solo si el mínimo es único', () {
      expect(uniqueMinIndex([50, 60, 70]), 0);
      expect(uniqueMinIndex([50, 50, 70]), -1);
    });

    test('onlyFlaggedIndex solo si hay una marcada', () {
      expect(onlyFlaggedIndex([false, true, false]), 1);
      expect(onlyFlaggedIndex([true, true]), -1);
      expect(onlyFlaggedIndex([false, false]), -1);
    });

    test('el total del grupo es exacto solo sin niños ni bebés', () {
      expect(
        groupTotalMinorFromAdultPrice(
          8050,
          const PassengerCounts(adt: 2, yth: 1),
        ),
        24150,
      );
      expect(
        groupTotalMinorFromAdultPrice(
          8050,
          const PassengerCounts(adt: 2, chd: 1),
        ),
        isNull,
      );
      expect(
        groupTotalMinorFromAdultPrice(null, const PassengerCounts()),
        isNull,
      );
    });
  });

  group('checkout', () {
    OfertaView oferta({
      String estado = 'ABIERTA',
      Composicion pasajeros = const Composicion(adultos: 2, ninos: 1),
      List<TrayectoOferta>? trayectos,
      String? venceEn,
    }) => OfertaView(
      ofertaId: 'o1',
      estado: estado,
      pasajeros: pasajeros,
      venceEn: venceEn,
      trayectos:
          trayectos ??
          const [
            TrayectoOferta(
              itinerarioId: 'i1',
              numeroVuelo: 'LA2402',
              origen: 'UIO',
              destino: 'GYE',
              salida: '2026-12-05T12:00:00.000Z',
              llegada: '2026-12-05T12:50:00.000Z',
            ),
          ],
    );

    test('la URL de resultados se reconstruye desde la oferta', () {
      final path = resultsPathFromOffer(oferta());
      final q = Uri.parse(path).queryParameters;
      expect(path, startsWith('/resultados?'));
      expect(q['origin'], 'UIO');
      expect(q['destination'], 'GYE');
      expect(q['outbound'], '2026-12-05'); // las 07:00 en Ecuador
      expect(q['trip'], 'OW');
      expect([q['adt'], q['chd']], ['2', '1']);
      expect(q.containsKey('inbound'), isFalse);
    });

    test('ida y vuelta lleva ambas fechas y sin vuelos vuelve al inicio', () {
      final rt = resultsPathFromOffer(
        oferta(
          trayectos: const [
            TrayectoOferta(
              itinerarioId: 'i1',
              numeroVuelo: 'A',
              origen: 'UIO',
              destino: 'GYE',
              salida: '2026-12-05T12:00:00.000Z',
              llegada: '2026-12-05T13:00:00.000Z',
            ),
            TrayectoOferta(
              itinerarioId: 'i2',
              numeroVuelo: 'B',
              origen: 'GYE',
              destino: 'UIO',
              salida: '2026-12-12T03:00:00.000Z', // 11-dic en Ecuador
              llegada: '2026-12-12T04:00:00.000Z',
            ),
          ],
        ),
      );
      final q = Uri.parse(rt).queryParameters;
      expect(q['trip'], 'RT');
      expect(q['inbound'], '2026-12-11');
      expect(resultsPathFromOffer(oferta(trayectos: const [])), '/');
      expect(resultsPathFromOffer(null), '/');
    });

    test('hay retención mientras no esté vencida, cancelada ni pagada', () {
      expect(hasActiveHold(oferta()), isTrue);
      expect(hasActiveHold(oferta(estado: 'EN_PAGO')), isTrue);
      for (final s in ['VENCIDA', 'CANCELADA', 'PAGADA']) {
        expect(hasActiveHold(oferta(estado: s)), isFalse);
      }
      expect(hasActiveHold(null), isFalse);
    });

    test('hasta qué hora (Ecuador) se retiene el cupo', () {
      expect(holdUntil(oferta(venceEn: '2026-11-30T14:53:14.551Z')), '09:53');
      expect(holdUntil(oferta()), '');
    });

    test('títulos de pasajero y de pasos', () {
      expect(passengerTitle(2, 'CHILD'), 'Pasajero 2 · Niño');
      expect(checkoutSteps.map((s) => s.label), [
        'Pasajeros',
        'Facturación',
        'Condiciones',
        'Pago',
      ]);
      expect(checkoutSteps.first.title, 'Pasajeros y contacto');
    });

    test('formatea la cuenta atrás', () {
      expect(formatCountdown(899), '14:59');
      expect(formatCountdown(0), '00:00');
      expect(formatCountdown(-3), '00:00');
      expect(formatCountdown(65), '01:05');
    });
  });

  group('PaymentAttempt: una clave por intento de pago', () {
    test('reintentar el mismo pago reutiliza la clave', () {
      var n = 0;
      final attempt = PaymentAttempt(newKey: () => 'k${n++}');
      final first = attempt.keyFor(
        token: 'tok_visa_ok',
        marca: 'VISA',
        cuotas: 1,
      );
      final again = attempt.keyFor(
        token: 'tok_visa_ok',
        marca: 'VISA',
        cuotas: 1,
      );
      expect(again, first);
    });

    test('otra tarjeta, marca o plan es otro intento', () {
      var n = 0;
      final attempt = PaymentAttempt(newKey: () => 'k${n++}');
      final a = attempt.keyFor(token: 'tok_visa_ok', marca: 'VISA', cuotas: 1);
      final otherCard = attempt.keyFor(
        token: 'tok_declined',
        marca: 'VISA',
        cuotas: 1,
      );
      final otherPlan = attempt.keyFor(
        token: 'tok_declined',
        marca: 'VISA',
        cuotas: 3,
      );
      expect({a, otherCard, otherPlan}.length, 3);
    });

    test('tras un rechazo guardado el siguiente intento estrena clave', () {
      var n = 0;
      final attempt = PaymentAttempt(newKey: () => 'k${n++}');
      final a = attempt.keyFor(token: 'tok_declined', marca: 'VISA', cuotas: 1);
      attempt.reset();
      final b = attempt.keyFor(token: 'tok_declined', marca: 'VISA', cuotas: 1);
      expect(b, isNot(a));
    });

    test('generateUuid es un UUID v4', () {
      final re = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      final a = generateUuid();
      expect(a, matches(re));
      expect(generateUuid(), isNot(a));
    });
  });

  group('QR del billete', () {
    const code = 'v1.1234567890123.ABC234.abc_DEF-ghijklmnopqrstu';

    test('apunta a la página pública de verificación', () {
      expect(
        ticketVerificationUrl(code, base: 'https://ram-alliance.netlify.app'),
        'https://ram-alliance.netlify.app/verificar/$code',
      );
      expect(
        ticketVerificationUrl(code, base: 'https://x.test/'),
        'https://x.test/verificar/$code',
      );
    });

    test('sin sitio público el QR lleva el código firmado', () {
      expect(ticketVerificationUrl(code), code);
    });

    test('estados del billete en español', () {
      expect(ticketStateLabel('ISSUED'), 'Emitido');
      expect(ticketStateLabel('VOIDED'), 'Anulado');
      expect(ticketStateLabel(null), 'En proceso');
    });
  });

  group('fechas y textos', () {
    test('suma días a un día AAAA-MM-DD', () {
      expect(addDaysToDate('2026-12-31', 1), '2027-01-01');
      expect(addDaysToDate('2026-03-01', -1), '2026-02-28');
      expect(addDaysToDate('2028-02-28', 1), '2028-02-29');
    });

    test('convierte entre el campo de fecha y el valor', () {
      expect(ymdToDisplay('2026-12-05'), '05/12/2026');
      expect(displayToYmd('05/12/2026'), '2026-12-05');
      expect(displayToYmd('31/02/2026'), '');
      expect(displayToYmd('05/12/20'), '');
      expect(formatDateInput('05122026'), '05/12/2026');
      expect(formatDateInput('0512'), '05/12');
    });

    test('hora y día de Ecuador', () {
      expect(formatTime('2026-12-05T12:00:00.000Z'), '07:00');
      expect(formatWeekdayDate('2026-12-05T12:00:00.000Z'), 'sáb, 5 dic');
    });

    test('duración, tipo de pasajero y tarifa', () {
      expect(formatDuration(110), '1 h 50 min');
      expect(formatDuration(120), '2 h');
      expect(formatDuration(45), '45 min');
      expect(passengerTypeLabel('INFANT'), 'Infante');
      expect(fareFamilyLabel('LIGHT'), 'Light');
      expect(countryName('EC'), 'Ecuador');
    });

    test('el estado de la orden dice qué pasa después', () {
      expect(orderStatusInfo('EMITIDA').next, 'Tus billetes están listos.');
      expect(orderStatusInfo('EMITIDA').tone, OrderStatusTone.success);
      expect(
        orderStatusInfo('FALLIDA_COMPENSADA').tone,
        OrderStatusTone.danger,
      );
      expect(orderStatusInfo('LOQUESEA').next, 'Tu orden está en proceso.');
    });
  });

  test('Monto convierte a unidades menores sin pasar por double', () {
    const m = Monto(monto: '80.50');
    expect(m.money.minor, 8050);
    expect(m.formatted, r'$80.50');
    expect(const Monto(monto: 'xx').money.minor, 0);
  });
}
