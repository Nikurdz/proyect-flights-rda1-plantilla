import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/app.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';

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

Map<String, Object?> _flight(
  String id,
  String number,
  String depart,
  String price, {
  List<String> badges = const [],
}) => {
  'itinerarioId': id,
  'numeroVuelo': number,
  'operador': {'codigo': 'LA', 'nombre': 'LATAM Airlines'},
  'origen': {'iata': 'UIO', 'ciudad': 'Quito', 'nombre': 'Mariscal Sucre'},
  'destino': {
    'iata': 'GYE',
    'ciudad': 'Guayaquil',
    'nombre': 'José Joaquín de Olmedo',
  },
  'salida': depart,
  'llegada': depart.replaceFirst(':00:00', ':50:00'),
  'duracionMinutos': 50,
  'escalas': 0,
  'cruceDeDia': false,
  'precioDesde': {'moneda': 'USD', 'monto': price},
  'familiaDesde': 'BASIC',
  'distintivos': badges,
  'ultimosAsientos': false,
  'agotado': false,
};

Map<String, Object?> _leg(
  String sentido,
  String fecha,
  String origen,
  String destino,
) => {
  'sentido': sentido,
  'origen': origen,
  'destino': destino,
  'fecha': fecha,
  'itinerarios': [
    _flight(
      'it-1',
      'LA2402',
      '${fecha}T12:00:00.000Z',
      '80.50',
      badges: ['RECOMENDADO'],
    ),
    _flight('it-2', 'LA2500', '${fecha}T11:00:00.000Z', '85.10'),
  ],
};

Map<String, Object?> _fare(
  String code,
  String name,
  String total, {
  bool bag = false,
}) => {
  'codigo': code,
  'nombre': name,
  'cabina': 'ECONOMY',
  'totalGrupo': {'moneda': 'USD', 'monto': total},
  'asientosDisponibles': 90,
  'condiciones': {
    'equipajeMano': {'incluido': bag, 'kg': bag ? 10 : 0},
    'equipajeBodega': {'piezas': bag ? 1 : 0},
    'cambio': {'permitido': bag},
    'devolucion': {'permitida': bag},
    'seleccionAsiento': {'incluida': bag},
  },
};

const Map<String, Object> _oferta = {
  'ofertaId': 'oferta-1',
  'estado': 'ABIERTA',
  'mercado': 'ec',
  'moneda': 'USD',
  'trayectos': [
    {
      'itinerarioId': 'it-1',
      'numeroVuelo': 'LA2402',
      'origen': 'UIO',
      'destino': 'GYE',
      'salida': '2026-12-05T12:00:00.000Z',
      'llegada': '2026-12-05T12:50:00.000Z',
      'familia': 'BASIC',
      'total': {'moneda': 'USD', 'monto': '80.50'},
    },
  ],
  'pasajeros': {'adultos': 1, 'jovenes': 0, 'ninos': 0, 'infantes': 0},
  'total': {'moneda': 'USD', 'monto': '80.50'},
  'venceEn': '2099-01-01T00:00:00.000Z',
  'segundosRestantes': 899,
  'faltantes': ['PASAJEROS', 'FACTURACION', 'CONDICIONES'],
};

ResponseBody _api(RequestOptions o) {
  final path = o.path;
  if (path.endsWith('auth/invitado')) {
    return jsonResponse({
      'accessToken': makeJwt(kind: 'guest', sub: 'guest:1'),
      'tokenType': 'Bearer',
      'expiresIn': 3600,
    });
  }
  if (path == 'localidades') return jsonResponse(_airports);
  if (path == 'disponibilidad') {
    final q = o.queryParameters;
    final roundTrip = q['trip'] == 'RT';
    return jsonResponse({
      'mercado': 'ec',
      'moneda': 'USD',
      'sinDisponibilidad': false,
      'trayectos': [
        _leg('IDA', '${q['outbound']}', 'UIO', 'GYE'),
        if (roundTrip) _leg('VUELTA', '${q['inbound']}', 'GYE', 'UIO'),
      ],
    });
  }
  if (path.endsWith('/tarifas')) {
    return jsonResponse({
      'itinerarioId': 'it-1',
      'mercado': 'ec',
      'moneda': 'USD',
      'vigenteHasta': '2026-12-01T00:00:00.000Z',
      'familias': [
        _fare('BASIC', 'Basic', '80.50'),
        _fare('LIGHT', 'Light', '92.58', bag: true),
        _fare('FULL', 'Full', '108.68', bag: true),
      ],
    });
  }
  if (o.method == 'POST' && path == 'ofertas') {
    return jsonResponse(_oferta, status: 201);
  }
  if (o.method == 'GET' && path == 'ofertas/oferta-1') {
    return jsonResponse(_oferta);
  }
  if (path == 'ofertas/oferta-1/asientos') {
    return jsonResponse({
      'trayectoId': 'it-1',
      'numeroVuelo': 'LA2402',
      'filas': <Object>[],
    });
  }
  return jsonResponse({}, status: 404);
}

Future<(ProviderContainer, FakeAdapter)> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final adapter = FakeAdapter(_api);
  final container = ProviderContainer(
    overrides: [
      apiClientProvider.overrideWith(
        (ref) => testClient(
          adapter,
          readToken: () => ref.read(sessionProvider).token,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const RamApp()),
  );
  await tester.pumpAndSettle();
  return (container, adapter);
}

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  testWidgets(
    'buscar → resultados: pide la disponibilidad y muestra los vuelos',
    (tester) async {
      final (_, adapter) = await _pump(tester);

      // La ruta frecuente llena origen y destino; el catálogo da las ciudades.
      await tester.tap(find.text('Quito a Guayaquil'));
      await tester.pumpAndSettle();
      expect(find.text('Quito (UIO)'), findsOneWidget);
      expect(find.text('Guayaquil (GYE)'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('search-submit')));
      await tester.pumpAndSettle();

      final search = adapter.requests.lastWhere(
        (r) => r.path == 'disponibilidad',
      );
      expect(search.queryParameters['origin'], 'UIO');
      expect(search.queryParameters['destination'], 'GYE');
      expect(search.queryParameters['trip'], 'RT');
      expect(search.queryParameters['cabin'], 'ECONOMY');
      expect(search.queryParameters['adt'], 1);

      expect(find.text('Quito a Guayaquil'), findsOneWidget); // título
      expect(find.textContaining('Vuelo de ida'), findsWidgets);
      expect(find.text('1. Vuelo de ida'), findsOneWidget);
      expect(find.text('2 vuelos directos disponibles'), findsOneWidget);
      expect(find.textContaining('LA2402'), findsWidgets);
      expect(find.text(r'$80.50'), findsWidgets);
      // El de menor precio es «Más conveniente» y el marcado, «Recomendado».
      expect(find.text('Más conveniente'), findsOneWidget);
      expect(find.text('Recomendado'), findsWidgets);
    },
  );

  testWidgets('la validación del buscador avisa antes de buscar', (
    tester,
  ) async {
    final (_, adapter) = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('search-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Elige desde dónde sales.'), findsOneWidget);
    expect(find.text('Elige a dónde viajas.'), findsOneWidget);
    expect(adapter.requests.where((r) => r.path == 'disponibilidad'), isEmpty);
  });

  testWidgets(
    'solo ida: elegir vuelo y tarifa arma la oferta y abre el checkout',
    (tester) async {
      final (container, adapter) = await _pump(tester);
      // La ruta frecuente recrea el formulario (vuelve a «Ida y vuelta»).
      await tester.tap(find.text('Quito a Guayaquil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Solo ida'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('search-submit')));
      await tester.pumpAndSettle();

      // Elegir el primer vuelo abre la comparación de tarifas.
      await tester.tap(find.text('Elegir').first);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Elige tu tarifa: Quito a Guayaquil'),
        findsOneWidget,
      );
      expect(find.text('Basic'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Full'), findsOneWidget);
      expect(find.text('Equipaje de bodega'), findsNWidgets(3));

      expect(container.read(sessionProvider).session, isNull);
      await tester.tap(find.text('Elegir Basic'));
      await tester.pumpAndSettle();

      // Comprar necesita sesión: se creó una de invitado y se armó la oferta.
      expect(container.read(sessionProvider).session?.isGuest, isTrue);
      final create = adapter.requests.singleWhere(
        (r) => r.method == 'POST' && r.path == 'ofertas',
      );
      expect(create.headers['Idempotency-Key'], isNotEmpty);
      expect(create.data, {
        'mercado': 'ec',
        'selecciones': [
          {'itinerarioId': 'it-1', 'familia': 'BASIC'},
        ],
        'pasajeros': {'adultos': 1, 'jovenes': 0, 'ninos': 0, 'infantes': 0},
      });

      // Y se pasó al checkout de esa oferta.
      expect(find.text('Pasajeros y contacto'), findsOneWidget);
      expect(find.text('Pasajero 1 · Adulto'), findsOneWidget);
    },
  );

  testWidgets('ida y vuelta: la vuelta se elige después de la ida', (
    tester,
  ) async {
    final (_, adapter) = await _pump(tester);
    await tester.tap(find.text('Quito a Guayaquil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search-submit')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Elegir').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elegir Basic'));
    await tester.pumpAndSettle();

    // Aún no se crea la oferta: falta la vuelta.
    expect(
      adapter.requests.where((r) => r.method == 'POST' && r.path == 'ofertas'),
      isEmpty,
    );
    expect(find.textContaining('Vuelo de ida elegido:'), findsOneWidget);
    expect(find.text('Cambiar ida'), findsOneWidget);
    expect(find.textContaining('Vuelo de vuelta'), findsWidgets);
  });
}
