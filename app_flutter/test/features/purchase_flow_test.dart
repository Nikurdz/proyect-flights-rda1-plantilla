import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/app.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/orders/presentation/print_service.dart';

import '../support/fakes.dart';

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
];

Map<String, Object?> _oferta({
  List<String> faltantes = const ['PASAJEROS', 'FACTURACION', 'CONDICIONES'],
  String estado = 'ABIERTA',
}) => {
  'ofertaId': 'oferta-1',
  'estado': estado,
  'mercado': 'ec',
  'moneda': 'USD',
  'trayectos': [
    {
      'itinerarioId': 'it-1',
      'numeroVuelo': 'LA2402',
      'origen': 'UIO',
      'destino': 'GYE',
      'salida': '2099-12-05T12:00:00.000Z',
      'llegada': '2099-12-05T12:50:00.000Z',
      'familia': 'BASIC',
      'total': {'moneda': 'USD', 'monto': '80.50'},
    },
  ],
  'pasajeros': {'adultos': 1, 'jovenes': 0, 'ninos': 0, 'infantes': 0},
  'total': {'moneda': 'USD', 'monto': '80.50'},
  'venceEn': '2099-01-01T00:00:00.000Z',
  'segundosRestantes': 899,
  'faltantes': faltantes,
};

const Map<String, Object> _mercado = {
  'codigo': 'ec',
  'pais': 'EC',
  'nombre': 'Ecuador',
  'textosLegales': {
    'terminos': {'version': '2026-10', 'url': '/terminos'},
    'condicionesTransporte': {
      'version': '2026-10',
      'url': '/condiciones-transporte',
    },
  },
  'identificacionesFiscales': [
    {'tipo': 'CEDULA', 'etiqueta': 'Cédula (10 dígitos)', 'patron': r'\d{10}'},
    {'tipo': 'RUC', 'etiqueta': 'RUC (13 dígitos)', 'patron': r'\d{13}'},
  ],
};

const Map<String, Object> _orden = {
  'ordenId': 'ord-1',
  'numeroOrden': 'ORD-BF9F7WW52C',
  'pnr': 'GCSKYL',
  'estado': 'EMITIDA',
  'mercado': 'ec',
  'total': {'moneda': 'USD', 'monto': '80.50'},
  'itinerarios': [
    {
      'numeroVuelo': 'LA2402',
      'operador': {'codigo': 'LA', 'nombre': 'LATAM Airlines'},
      'origen': 'UIO',
      'destino': 'GYE',
      'salida': '2026-12-05T12:00:00.000Z',
      'llegada': '2026-12-05T12:50:00.000Z',
      'familia': 'BASIC',
    },
  ],
  'pasajeros': [
    {
      'id': 'ADT-1',
      'tipo': 'ADULT',
      'nombres': 'ANA',
      'apellidos': 'PEREZ',
      'eTicket': '5771147221454',
      'qr': 'v1.5771147221454.GCSKYL.I_OGHYJuizNNzASlM6lhLA',
      'asientos': [
        {'numeroVuelo': 'LA2402', 'asiento': '12A'},
      ],
    },
  ],
  'contacto': {'correo': 'ana@example.com', 'telefono': '+593991234567'},
  'pago': {'marca': 'VISA', 'ultimos4': '4242', 'cuotas': 1},
  'creadaEn': '2026-11-30T14:38:31.036Z',
  'historial': <Object>[],
};

ResponseBody _api(RequestOptions o) {
  final path = o.path;
  if (path == 'localidades') return jsonResponse(_airports);
  if (path == 'mercados/ec') return jsonResponse(_mercado);
  if (path == 'ofertas/oferta-1') return jsonResponse(_oferta());
  if (path == 'ofertas/oferta-1/asientos') {
    return jsonResponse({
      'trayectoId': 'it-1',
      'numeroVuelo': 'LA2402',
      'filas': [
        {
          'rowNumber': 1,
          'seats': [
            for (final c in ['A', 'B', 'C', 'D', 'E', 'F'])
              {
                'seatNumber': '1$c',
                'isAvailable': true,
                'status': 'AVAILABLE',
                'characteristics': <String>[],
              },
          ],
        },
      ],
    });
  }
  if (path == 'ofertas/oferta-1/pasajeros') {
    return jsonResponse(_oferta(faltantes: ['FACTURACION', 'CONDICIONES']));
  }
  if (path == 'ofertas/oferta-1/facturacion') {
    return jsonResponse(_oferta(faltantes: ['CONDICIONES']));
  }
  if (path == 'ofertas/oferta-1/condiciones') {
    return jsonResponse(_oferta(faltantes: []));
  }
  if (path == 'ofertas/oferta-1/revalidacion') {
    return jsonResponse({
      'vigente': true,
      'cambioDePrecio': false,
      'precioAnterior': {'moneda': 'USD', 'monto': '80.50'},
      'precioNuevo': {'moneda': 'USD', 'monto': '80.50'},
    });
  }
  if (path == 'ofertas/oferta-1/medios-pago') {
    return jsonResponse([
      {
        'tipo': 'TARJETA',
        'marcas': ['VISA'],
        'cuotasPermitidas': [1],
      },
    ]);
  }
  if (path == 'ofertas/oferta-1/compra') {
    return jsonResponse(_orden, status: 201);
  }
  if (path == 'ordenes') {
    final q = o.queryParameters;
    if ((q['apellido'] ?? '').toString().toUpperCase() == 'PEREZ' &&
        (q['pnr'] == 'GCSKYL' || q['numero'] == 'ORD-BF9F7WW52C')) {
      return jsonResponse(_orden);
    }
    return problem(404, 'ORDER_NOT_FOUND');
  }
  if (path == 'tickets/verificar') {
    return q(o, 'codigo').startsWith('v1.5771147221454')
        ? jsonResponse({
            'valido': true,
            'estado': 'ISSUED',
            'pnr': 'GCSKYL',
            'itinerarios': [
              {
                'numeroVuelo': 'LA2402',
                'origen': 'UIO',
                'destino': 'GYE',
                'salida': '2026-12-05T12:00:00.000Z',
              },
            ],
          })
        : jsonResponse({'valido': false});
  }
  return jsonResponse({}, status: 404);
}

String q(RequestOptions o, String name) => '${o.queryParameters[name]}';

ResponseBody problem(int status, String code) => jsonResponse(
  {'type': 'about:blank', 'title': code, 'status': status, 'code': code},
  status: status,
  contentType: 'application/problem+json',
);

Future<(ProviderContainer, FakeAdapter, GoRouter)> _pump(
  WidgetTester tester, {
  required String location,
  Size size = const Size(1280, 1000),
  List<(List<int>, String)>? printed,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final adapter = FakeAdapter(_api);
  final container = ProviderContainer(
    overrides: [
      initialTokenProvider.overrideWithValue(
        makeJwt(kind: 'guest', sub: 'guest:1'),
      ),
      apiClientProvider.overrideWith(
        (ref) => testClient(
          adapter,
          readToken: () => ref.read(sessionProvider).token,
        ),
      ),
      pdfPrinterProvider.overrideWithValue((bytes, name) async {
        printed?.add((bytes, name));
      }),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const RamApp()),
  );
  await tester.pumpAndSettle();
  final router = GoRouter.of(tester.element(find.byType(Scaffold).first))
    ..go(location);
  await tester.pumpAndSettle();
  return (container, adapter, router);
}

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  testWidgets('el checkout cabe y se completa en un teléfono de 360 px', (
    tester,
  ) async {
    final (_, adapter, _) = await _pump(
      tester,
      location: '/checkout/oferta-1',
      size: const Size(360, 780),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Pasajeros y contacto'), findsOneWidget);
    // La barra fija lleva el total, la cuenta atrás y la acción principal.
    expect(find.text('Total del grupo'), findsWidgets);
    expect(find.textContaining('Expira en'), findsOneWidget);
    expect(find.text('Continuar a facturación'), findsOneWidget);

    // Datos del pasajero.
    Future<void> type(String key, String text) async {
      final finder = find.byKey(ValueKey(key));
      await tester.ensureVisible(finder);
      await tester.enterText(finder, text);
      await tester.pump();
    }

    await type('pax-0-nombres', 'Ana María');
    await type('pax-0-apellidos', 'Pérez');
    await type('pax-0-nacimiento', '05/05/1990');
    await type('pax-0-docnumero', '1710034065');
    await type('contacto-correo', 'ana@correo.com');
    await type('contacto-telefono', '+593991234567');
    expect(tester.takeException(), isNull);

    // La acción de la barra envía el formulario.
    await tester.tap(find.text('Continuar a facturación'));
    await tester.pumpAndSettle();
    expect(
      adapter.requests.where(
        (r) => r.method == 'PUT' && r.path.endsWith('pasajeros'),
      ),
      hasLength(1),
    );
    expect(find.text('Datos de facturación'), findsOneWidget);
    expect(find.text('Continuar a condiciones'), findsOneWidget);

    // Facturación.
    await type('bill-numero', '1710034065');
    await type('bill-razon', 'Ana Pérez');
    await type('bill-direccion', 'Av. Amazonas 123');
    await tester.tap(find.text('Continuar a condiciones'));
    await tester.pumpAndSettle();
    expect(find.text('Condiciones del viaje'), findsOneWidget);

    // Condiciones: el botón está desactivado hasta marcar las tres casillas.
    expect(find.text('Marca las 3 casillas para continuar.'), findsOneWidget);
    for (final box in find.byType(Checkbox).evaluate().toList()) {
      await tester.ensureVisible(find.byWidget(box.widget));
      await tester.tap(find.byWidget(box.widget));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Marca las 3 casillas para continuar.'), findsNothing);
    await tester.tap(find.text('Continuar al pago'));
    await tester.pumpAndSettle();
    expect(find.text('Pago'), findsWidgets);
    expect(find.text('Pagar y emitir mis boletos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pagar lleva a la confirmación con el QR y el comprobante', (
    tester,
  ) async {
    final printed = <(List<int>, String)>[];
    final (_, adapter, _) = await _pump(
      tester,
      location: '/checkout/oferta-1',
      printed: printed,
    );
    // Los tres pasos con datos válidos, como los recorre una persona.
    Future<void> type(String key, String text) async {
      final finder = find.byKey(ValueKey(key));
      await tester.ensureVisible(finder);
      await tester.enterText(finder, text);
      await tester.pump();
    }

    await type('pax-0-nombres', 'Ana María');
    await type('pax-0-apellidos', 'Pérez');
    await type('pax-0-nacimiento', '05/05/1990');
    await type('pax-0-docnumero', '1710034065');
    await type('contacto-correo', 'ana@correo.com');
    await type('contacto-telefono', '+593991234567');
    await tester.tap(find.text('Continuar a facturación'));
    await tester.pumpAndSettle();
    await type('bill-numero', '1710034065');
    await type('bill-razon', 'Ana Pérez');
    await type('bill-direccion', 'Av. Amazonas 123');
    await tester.tap(find.text('Continuar a condiciones'));
    await tester.pumpAndSettle();
    for (final box in find.byType(Checkbox).evaluate().toList()) {
      await tester.ensureVisible(find.byWidget(box.widget));
      await tester.tap(find.byWidget(box.widget));
      await tester.pump();
    }
    await tester.tap(find.text('Continuar al pago'));
    await tester.pumpAndSettle();

    await type('card-number', '4111111111111111');
    await type('card-holder', 'Ana Pérez');
    await type('card-expiry', '1230');
    await type('card-cvv', '123');
    await tester.tap(find.text('Pagar y emitir mis boletos'));
    await tester.pumpAndSettle();

    expect(
      adapter.requests.where((r) => r.path.endsWith('compra')),
      hasLength(1),
    );
    expect(find.text('Tu reserva está confirmada'), findsOneWidget);
    expect(find.text('GCSKYL'), findsWidgets);
    expect(find.text('ORD-BF9F7WW52C'), findsOneWidget);
    expect(find.text('5771147221454'), findsOneWidget);
    expect(find.text('LA2402 12A'), findsOneWidget);
    expect(find.text('Guarda este viaje en una cuenta'), findsOneWidget);
    // La orden no se pidió otra vez: viene de la compra.
    expect(
      adapter.requests.where((r) => r.path == 'ordenes/ORD-BF9F7WW52C'),
      isEmpty,
    );

    await tester.tap(find.text('Imprimir comprobante'));
    await tester.pumpAndSettle();
    expect(printed, hasLength(1));
    expect(printed.single.$2, 'Comprobante-ORD-BF9F7WW52C.pdf');
    expect(String.fromCharCodes(printed.single.$1.take(5)), '%PDF-');
  });

  testWidgets('recuperar una orden con código de reserva y apellido', (
    tester,
  ) async {
    final (_, adapter, _) = await _pump(tester, location: '/recuperar-orden');
    expect(find.text('Gestiona tu viaje'), findsOneWidget);

    await tester.tap(find.text('Buscar reserva'));
    await tester.pumpAndSettle();
    expect(
      find.text('Escribe tu código de reserva o tu número de orden.'),
      findsOneWidget,
    );
    expect(
      find.text('Escribe el apellido de uno de los pasajeros.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('retrieve-identifier')),
      'xxxxxx',
    );
    await tester.enterText(
      find.byKey(const ValueKey('retrieve-apellido')),
      'Nadie',
    );
    await tester.tap(find.text('Buscar reserva'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No encontramos lo que buscas'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('retrieve-identifier')),
      'gcskyl',
    );
    await tester.enterText(
      find.byKey(const ValueKey('retrieve-apellido')),
      'Perez',
    );
    await tester.tap(find.text('Buscar reserva'));
    await tester.pumpAndSettle();

    final last = adapter.requests.lastWhere((r) => r.path == 'ordenes');
    expect(last.queryParameters, {'pnr': 'GCSKYL', 'apellido': 'Perez'});
    expect(last.headers.containsKey('Authorization'), isFalse);
    expect(find.text('GCSKYL'), findsOneWidget);
    expect(find.text('Confirmada'), findsOneWidget);
    expect(find.text('Tus billetes están listos.'), findsOneWidget);
    expect(find.text('Billete 5771147221454'), findsOneWidget);
    expect(find.text('Ver e imprimir comprobante'), findsOneWidget);

    // El número de orden se manda como `numero`.
    await tester.enterText(
      find.byKey(const ValueKey('retrieve-identifier')),
      'ord-bf9f7ww52c',
    );
    await tester.tap(find.text('Buscar reserva'));
    await tester.pumpAndSettle();
    expect(
      adapter.requests.lastWhere((r) => r.path == 'ordenes').queryParameters,
      {'numero': 'ORD-BF9F7WW52C', 'apellido': 'Perez'},
    );
  });

  testWidgets('verificar un billete: válido y no válido', (tester) async {
    await _pump(
      tester,
      location: '/verificar/v1.5771147221454.GCSKYL.I_OGHYJuizNNzASlM6lhLA',
    );
    expect(find.text('Verificación de billete'), findsOneWidget);
    expect(find.text('Billete válido'), findsOneWidget);
    expect(find.textContaining('Estado: Emitido'), findsOneWidget);
    expect(find.text('Vuelo LA2402: UIO a GYE'), findsOneWidget);
    expect(
      find.text('Por privacidad no mostramos nombres ni datos de contacto.'),
      findsOneWidget,
    );

    await _pump(tester, location: '/verificar/v1.alterado');
    expect(find.text('No pudimos validar este billete'), findsOneWidget);
    expect(find.text('Gestionar mi viaje'), findsWidgets);
  });

  testWidgets(
    'la confirmación sin orden a mano ni sesión invita a recuperarla',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final adapter = FakeAdapter(_api);
      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWith(
            (ref) => testClient(adapter, readToken: () => null),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const RamApp()),
      );
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .go('/confirmacion/ORD-X');
      await tester.pumpAndSettle();
      expect(find.text('No pudimos mostrar esta reserva'), findsOneWidget);
      expect(find.text('Gestionar viaje'), findsWidgets);
    },
  );
}
