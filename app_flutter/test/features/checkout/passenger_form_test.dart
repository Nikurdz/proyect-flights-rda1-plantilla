import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/checkout/domain/checkout_logic.dart';
import 'package:ram_alliance_app/features/checkout/presentation/passenger_form.dart';

import '../../support/fakes.dart';
import '../../support/pump_host.dart';

const _airports = [
  {
    'iata': 'UIO',
    'ciudad': 'Quito',
    'nombre': 'Mariscal Sucre',
    'pais': 'EC',
    'paisNombre': 'Ecuador',
    'zonaHoraria': 'America/Guayaquil',
  },
  {
    'iata': 'GYE',
    'ciudad': 'Guayaquil',
    'nombre': 'José Joaquín de Olmedo',
    'pais': 'EC',
    'paisNombre': 'Ecuador',
    'zonaHoraria': 'America/Guayaquil',
  },
  {
    'iata': 'BOG',
    'ciudad': 'Bogotá',
    'nombre': 'El Dorado',
    'pais': 'CO',
    'paisNombre': 'Colombia',
    'zonaHoraria': 'America/Bogota',
  },
];

String _flight(int daysAhead) => DateTime.now()
    .toUtc()
    .add(Duration(days: daysAhead))
    .copyWith(hour: 12, minute: 0, second: 0, millisecond: 0, microsecond: 0)
    .toIso8601String();

OfertaView _oferta({
  Composicion pasajeros = const Composicion(adultos: 1),
  String destino = 'GYE',
}) => OfertaView(
  ofertaId: 'oferta-1',
  estado: 'ABIERTA',
  pasajeros: pasajeros,
  trayectos: [
    TrayectoOferta(
      itinerarioId: 'tray-1',
      numeroVuelo: 'LA2402',
      origen: 'UIO',
      destino: destino,
      salida: _flight(30),
      llegada: _flight(30),
      familia: 'BASIC',
    ),
  ],
);

ResponseBody _api(RequestOptions o) {
  if (o.path.endsWith('localidades')) return jsonResponse(_airports);
  if (o.path.endsWith('asientos')) {
    return jsonResponse({
      'trayectoId': 'tray-1',
      'numeroVuelo': 'LA2402',
      'filas': [
        {
          'rowNumber': 12,
          'seats': [
            {
              'seatNumber': '12A',
              'isAvailable': true,
              'status': 'AVAILABLE',
              'characteristics': ['WINDOW'],
            },
            {
              'seatNumber': '12B',
              'isAvailable': false,
              'status': 'OCCUPIED',
              'characteristics': <String>[],
            },
          ],
        },
      ],
    });
  }
  if (o.method == 'PUT' && o.path.endsWith('pasajeros')) {
    return jsonResponse({
      'ofertaId': 'oferta-1',
      'estado': 'ABIERTA',
      'faltantes': ['FACTURACION', 'CONDICIONES'],
    });
  }
  return jsonResponse({}, status: 404);
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(ValueKey(key)), text);
  await tester.pump();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.text('Continuar a facturación'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  testWidgets('sin datos señala los campos obligatorios y no envía', (
    tester,
  ) async {
    OfertaView? saved;
    final (_, adapter) = await pumpHost(
      tester,
      PassengerForm(oferta: _oferta(), onSuccess: (o, t) => saved = o),
      api: _api,
    );

    expect(find.text('Pasajero 1 · Adulto'), findsOneWidget);
    await _submit(tester);

    expect(find.text('Ingresa al menos 2 letras'), findsNWidgets(2));
    expect(find.text('Ingresa la fecha de nacimiento.'), findsOneWidget);
    expect(find.text('Mínimo 4 caracteres'), findsOneWidget);
    expect(find.text('Ingresa un correo electrónico válido'), findsOneWidget);
    expect(
      find.textContaining('Ingresa un teléfono con código de país'),
      findsOneWidget,
    );
    expect(saved, isNull);
    expect(callsTo(adapter, 'PUT', 'pasajeros'), isEmpty);
  });

  testWidgets('una cédula ecuatoriana inválida se avisa antes de enviar', (
    tester,
  ) async {
    await pumpHost(
      tester,
      PassengerForm(oferta: _oferta(), onSuccess: (o, t) {}),
      api: _api,
    );
    await _type(tester, 'pax-0-docnumero', '1710034066');
    await _submit(tester);
    expect(
      find.text(
        'La cédula no es válida: revisa los 10 dígitos y el dígito verificador.',
      ),
      findsOneWidget,
    );

    await _type(tester, 'pax-0-docnumero', '1710034065');
    await tester.pump();
    expect(find.textContaining('La cédula no es válida'), findsNothing);
  });

  testWidgets('la edad debe corresponder al tipo de pasajero', (tester) async {
    await pumpHost(
      tester,
      PassengerForm(
        oferta: _oferta(pasajeros: const Composicion(adultos: 1, ninos: 1)),
        onSuccess: (o, t) {},
      ),
      api: _api,
    );
    expect(find.text('Pasajero 2 · Niño'), findsOneWidget);
    // Un adulto de 1990 declarado como niño.
    await _type(tester, 'pax-1-nacimiento', '01/01/1990');
    await _submit(tester);
    expect(
      find.textContaining(
        'Niño: 2 a 11 años el día del primer vuelo. Con esta fecha tendrá',
      ),
      findsOneWidget,
    );
  });

  testWidgets('un viaje internacional exige el vencimiento del documento', (
    tester,
  ) async {
    await pumpHost(
      tester,
      PassengerForm(
        oferta: _oferta(destino: 'BOG'),
        onSuccess: (o, t) {},
      ),
      api: _api,
    );
    expect(find.text('Vence el'), findsOneWidget);
    await _submit(tester);
    expect(
      find.text(
        'Ingresa el vencimiento del documento: el viaje cruza fronteras.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('con datos válidos guarda los pasajeros y entrega el titular', (
    tester,
  ) async {
    OfertaView? saved;
    Titular? titular;
    final (_, adapter) = await pumpHost(
      tester,
      PassengerForm(
        oferta: _oferta(),
        onSuccess: (o, t) {
          saved = o;
          titular = t;
        },
      ),
      api: _api,
    );

    await _type(tester, 'pax-0-nombres', 'Ana María');
    await _type(tester, 'pax-0-apellidos', 'Pérez');
    await _type(tester, 'pax-0-nacimiento', '05/05/1990');
    await _type(tester, 'pax-0-docnumero', '1710034065');
    await _type(tester, 'contacto-correo', 'ana@correo.com');
    await _type(tester, 'contacto-telefono', '+593 99 123 4567');
    await _submit(tester);

    final calls = callsTo(adapter, 'PUT', 'ofertas/oferta-1/pasajeros');
    expect(calls, hasLength(1));
    final body = bodyOf(calls.single)! as Map<String, dynamic>;
    final pax = (body['pasajeros'] as List).single as Map<String, dynamic>;
    expect(pax['id'], 'ADT-1');
    expect(pax['tipo'], 'ADULT');
    expect(pax['nombres'], 'Ana María');
    expect(pax['fechaNacimiento'], '1990-05-05');
    expect(pax['documento'], {'tipo': 'NATIONAL_ID', 'numero': '1710034065'});
    expect(pax.containsKey('asientos'), isFalse);
    expect(body['contacto'], {
      'correo': 'ana@correo.com',
      'telefono': '+593991234567', // sin espacios
    });
    expect(saved?.ofertaId, 'oferta-1');
    expect(titular?.nombres, 'Ana María');
    expect(titular?.documentoNumero, '1710034065');
  });

  testWidgets('un error de la API se muestra en español con el campo', (
    tester,
  ) async {
    final (_, adapter) = await pumpHost(
      tester,
      PassengerForm(oferta: _oferta(), onSuccess: (o, t) {}),
      api: (o) => o.method == 'PUT'
          ? problem(
              422,
              'VALIDATION_FAILED',
              invalidParams: [
                {
                  'name': 'passengers.birthDate',
                  'reason':
                      'passenger age 3 at the first flight does not match',
                },
              ],
            )
          : _api(o),
    );
    await _type(tester, 'pax-0-nombres', 'Ana María');
    await _type(tester, 'pax-0-apellidos', 'Pérez');
    await _type(tester, 'pax-0-nacimiento', '05/05/1990');
    await _type(tester, 'pax-0-docnumero', '1710034065');
    await _type(tester, 'contacto-correo', 'ana@correo.com');
    await _type(tester, 'contacto-telefono', '+593991234567');
    await _submit(tester);

    expect(callsTo(adapter, 'PUT', 'pasajeros'), hasLength(1));
    expect(
      find.text('Algunos datos no son válidos. Revisa los campos señalados.'),
      findsOneWidget,
    );
    expect(find.textContaining('Fecha de nacimiento:'), findsWidgets);
    expect(find.textContaining('VALIDATION_FAILED·corr-422'), findsOneWidget);
  });

  testWidgets('el asiento elegido viaja con el pasajero', (tester) async {
    final semantics = tester.ensureSemantics();
    final (_, adapter) = await pumpHost(
      tester,
      PassengerForm(oferta: _oferta(), onSuccess: (o, t) {}),
      api: _api,
    );
    await _type(tester, 'pax-0-nombres', 'Ana María');
    await _type(tester, 'pax-0-apellidos', 'Pérez');
    await _type(tester, 'pax-0-nacimiento', '05/05/1990');
    await _type(tester, 'pax-0-docnumero', '1710034065');
    await _type(tester, 'contacto-correo', 'ana@correo.com');
    await _type(tester, 'contacto-telefono', '+593991234567');

    await tester.tap(find.bySemanticsLabel(RegExp('Asiento 12A, libre')));
    await tester.pumpAndSettle();
    await _submit(tester);

    final body =
        bodyOf(callsTo(adapter, 'PUT', 'pasajeros').single)!
            as Map<String, dynamic>;
    final pax = (body['pasajeros'] as List).single as Map<String, dynamic>;
    expect(pax['asientos'], [
      {'trayectoId': 'tray-1', 'asiento': '12A'},
    ]);
    semantics.dispose();
  });
}
