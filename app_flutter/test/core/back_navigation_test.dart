import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/router/app_router.dart';
import 'package:ram_alliance_app/core/router/back_navigation.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';

import '../support/app_host.dart';
import '../support/fakes.dart';

const _results =
    '/resultados?origin=UIO&destination=GYE&outbound=2099-12-05&trip=OW&adt=1';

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

ResponseBody _api(RequestOptions o) {
  if (o.path == 'localidades') return jsonResponse(<Object>[]);
  if (o.path == 'ofertas/oferta-1') return jsonResponse(_oferta);
  return jsonResponse({}, status: 404);
}

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  group('NavigationHistory', () {
    test('no duplica la cima y recorta al volver a un lugar visitado', () {
      final h = NavigationHistory()
        ..record(Uri.parse('/'))
        ..record(Uri.parse('/'))
        ..record(Uri.parse('/resultados?a=1'))
        ..record(Uri.parse('/checkout/x'))
        ..record(Uri.parse('/resultados?a=1'));
      expect(h.entries, ['/', '/resultados?a=1']);
    });

    test('un cambio solo de filtros reemplaza la cima', () {
      final h = NavigationHistory()
        ..record(Uri.parse('/'))
        ..record(Uri.parse('/resultados?sort=a'))
        ..record(Uri.parse('/resultados?sort=b'));
      expect(h.entries, ['/', '/resultados?sort=b']);
    });

    test('entrar a la confirmación deja solo el inicio por debajo', () {
      final h = NavigationHistory()
        ..record(Uri.parse('/'))
        ..record(Uri.parse('/resultados'))
        ..record(Uri.parse('/checkout/x'))
        ..record(Uri.parse('/confirmacion/ORD-1'));
      expect(h.entries, ['/', '/confirmacion/ORD-1']);
    });

    test('el destino tras iniciar sesión reemplaza a /login', () {
      final h = NavigationHistory()
        ..record(Uri.parse('/'))
        ..record(Uri.parse('/login?next=%2Fmis-ordenes'))
        ..record(Uri.parse('/mis-ordenes'));
      expect(h.entries, ['/', '/mis-ordenes']);
    });

    test('back quita la actual y devuelve la anterior', () {
      final h = NavigationHistory()
        ..record(Uri.parse('/'))
        ..record(Uri.parse('/resultados'));
      expect(h.back('/resultados'), '/');
      expect(h.back('/'), isNull);
    });
  });

  group('atrás del sistema', () {
    testWidgets('resultados → atrás vuelve al inicio', (tester) async {
      final (container, _) = await pumpApp(tester, api: _api);
      container.read(routerProvider).go(_results);
      await tester.pumpAndSettle();
      expect(currentLocation(container), _results);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(currentLocation(container), '/');
    });

    testWidgets('checkout → atrás pregunta si salir y cierra con atrás', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        api: _api,
        token: makeJwt(kind: 'guest', sub: 'guest:1'),
      );
      container.read(routerProvider)
        ..go(_results)
        ..go('/checkout/oferta-1');
      await tester.pumpAndSettle();
      expect(currentLocation(container), '/checkout/oferta-1');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('¿Salir de la compra?'), findsOneWidget);

      // Atrás con el diálogo abierto lo cierra y no sale del checkout.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('¿Salir de la compra?'), findsNothing);
      expect(currentLocation(container), '/checkout/oferta-1');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
      expect(currentLocation(container), startsWith('/resultados'));
    });

    testWidgets('la confirmación no vuelve al checkout pagado', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        api: _api,
        token: makeJwt(kind: 'guest', sub: 'guest:1'),
      );
      container.read(routerProvider)
        ..go(_results)
        ..go('/checkout/oferta-1')
        ..go('/confirmacion/ORD-X');
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(currentLocation(container), '/');
    });

    testWidgets('en el inicio, atrás sale de la app', (tester) async {
      final exits = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.pop') exits.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final (container, _) = await pumpApp(tester, api: _api);
      expect(currentLocation(container), '/');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(exits, isNotEmpty);
    });
  });
}
