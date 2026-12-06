import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/app.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/router/app_router.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/brand_loader.dart';

import '../support/fakes.dart';

Map<String, Object?> _flight(String id) => {
  'itinerarioId': id,
  'numeroVuelo': 'LA2402',
  'operador': {'codigo': 'LA', 'nombre': 'LATAM Airlines'},
  'origen': {'iata': 'UIO', 'ciudad': 'Quito', 'nombre': 'Mariscal Sucre'},
  'destino': {'iata': 'GYE', 'ciudad': 'Guayaquil', 'nombre': 'Olmedo'},
  'salida': '2099-12-05T12:00:00.000Z',
  'llegada': '2099-12-05T12:50:00.000Z',
  'duracionMinutos': 50,
  'escalas': 0,
  'cruceDeDia': false,
  'precioDesde': {'moneda': 'USD', 'monto': '80.50'},
  'familiaDesde': 'BASIC',
  'distintivos': <String>[],
  'ultimosAsientos': false,
  'agotado': false,
};

Map<String, Object?> _fare(String code, String name) => {
  'codigo': code,
  'nombre': name,
  'cabina': 'ECONOMY',
  'totalGrupo': {'moneda': 'USD', 'monto': '80.50'},
  'asientosDisponibles': 90,
  'condiciones': {
    'equipajeMano': {'incluido': false, 'kg': 0},
    'equipajeBodega': {'piezas': 0},
    'cambio': {'permitido': false},
    'devolucion': {'permitida': false},
    'seleccionAsiento': {'incluida': false},
  },
};

const Map<String, Object?> _oferta = {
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
  'faltantes': ['PASAJEROS', 'FACTURACION', 'CONDICIONES'],
};

const _results =
    '/resultados?origin=UIO&destination=GYE&outbound=2099-12-05&trip=OW&adt=1';

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  testWidgets('el cargador cubre la pantalla mientras se arma la oferta', (
    tester,
  ) async {
    final create = Completer<void>();
    FutureOr<ResponseBody> api(RequestOptions o) async {
      final path = o.path;
      if (path.endsWith('auth/invitado')) {
        return jsonResponse({
          'accessToken': makeJwt(kind: 'guest', sub: 'guest:1'),
          'tokenType': 'Bearer',
          'expiresIn': 3600,
        });
      }
      if (path == 'localidades') return jsonResponse(<Object>[]);
      if (path == 'disponibilidad') {
        return jsonResponse({
          'mercado': 'ec',
          'moneda': 'USD',
          'sinDisponibilidad': false,
          'trayectos': [
            {
              'sentido': 'IDA',
              'origen': 'UIO',
              'destino': 'GYE',
              'fecha': '2099-12-05',
              'itinerarios': [_flight('it-1')],
            },
          ],
        });
      }
      if (path.endsWith('/tarifas')) {
        return jsonResponse({
          'itinerarioId': 'it-1',
          'mercado': 'ec',
          'moneda': 'USD',
          'vigenteHasta': '2099-12-01T00:00:00.000Z',
          'familias': [_fare('BASIC', 'Basic')],
        });
      }
      if (o.method == 'POST' && path == 'ofertas') {
        await create.future;
        return jsonResponse(_oferta, status: 201);
      }
      if (path == 'ofertas/oferta-1') return jsonResponse(_oferta);
      if (path == 'ofertas/oferta-1/asientos') {
        return jsonResponse({
          'trayectoId': 'it-1',
          'numeroVuelo': 'LA2402',
          'filas': <Object>[],
        });
      }
      return jsonResponse({}, status: 404);
    }

    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final adapter = FakeAdapter(api);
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
    container.read(routerProvider).go(_results);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Elegir').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elegir Basic'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Mientras la API responde: cargador a pantalla completa con su mensaje.
    expect(find.byType(BrandLoaderScreen), findsOneWidget);
    expect(find.text('Preparando tu reserva…'), findsOneWidget);

    // El atrás del sistema no lo cierra.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(BrandLoaderScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Apartando tus asientos…'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(
      find.text('Despertando el servidor, puede tardar unos segundos…'),
      findsOneWidget,
    );

    // Al responder se cierra y se pasa al checkout.
    create.complete();
    await tester.pumpAndSettle();
    expect(find.byType(BrandLoaderScreen), findsNothing);
    expect(find.text('Pasajeros y contacto'), findsOneWidget);
  });

  testWidgets('el cargador respeta «reducir movimiento»', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: BrandLoader(),
        ),
      ),
    );
    // Sin animación en curso: la prueba termina sin fotogramas pendientes.
    await tester.pumpAndSettle();
    expect(find.byType(BrandLoader), findsOneWidget);
  });
}
