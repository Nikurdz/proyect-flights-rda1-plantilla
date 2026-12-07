// Escenarios e2e portados de `frontend/e2e/*.e2e.ts` (Playwright). Se definen
// una sola vez y los corren dos arneses: `integration_test/app_e2e_test.dart`
// (la app real en Windows) y `test/features/e2e_scenarios_test.dart` (en la
// VM, rápido, para el día a día y la CI de Linux).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/router/app_router.dart';

import 'e2e_api.dart';

/// Arranca la app con [api] como única fuente de datos y abre `location`.
typedef E2eLauncher = Future<ProviderContainer> Function(
  WidgetTester tester,
  E2eApi api, {
  String location,
});

String _where(ProviderContainer c) =>
    c.read(routerProvider).routerDelegate.currentConfiguration.uri.toString();

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.enterText(finder, text);
  await tester.pump();
}

/// La compra de invitado desde los resultados hasta dejar la tarjeta escrita
/// (sin pulsar «Pagar»).
Future<ProviderContainer> _fillPurchaseUntilCard(
  WidgetTester tester,
  E2eLauncher launch,
  E2eApi api,
) async {
  final container = await launch(
    tester,
    api,
    location:
        '/resultados?origin=UIO&destination=GYE&outbound=2030-06-15'
        '&trip=OW&adt=1&cabin=ECONOMY&sort=RECOMENDADO',
  );
  // 1. Resultados: elegir vuelo y tarifa.
  expect(find.bySemanticsLabel(RegExp('Elegir vuelo RA100, 09:30')), findsOne);
  await _tap(tester, find.text('Elegir')); // el botón del primer vuelo
  expect(find.bySemanticsLabel(RegExp('Elegir tarifa Basic')), findsOne);
  expect(find.bySemanticsLabel(RegExp('Elegir tarifa Light')), findsOne);
  await _tap(tester, find.bySemanticsLabel(RegExp('Elegir tarifa Basic')));

  // 2. La compra abre una sesión de invitado y arma la oferta.
  expect(_where(container), '/checkout/${E2eApi.offerId}');
  expect(find.text('Pasajeros y contacto'), findsOneWidget);
  expect(api.log, containsAll(['POST /auth/invitado', 'POST /ofertas']));

  // 3. Pasajeros y contacto (1712345675: cédula con dígito verificador).
  await _type(tester, 'pax-0-nombres', 'Ana María');
  await _type(tester, 'pax-0-apellidos', 'Pérez Gómez');
  await _type(tester, 'pax-0-nacimiento', '15/05/1990');
  await _type(tester, 'pax-0-docnumero', '1712345675');
  await _type(tester, 'contacto-correo', 'ana.perez@example.com');
  await _type(tester, 'contacto-telefono', '+593 99 123 4567');
  await _tap(tester, find.text('Continuar a facturación'));

  // 4. Facturación: se copian los datos del pasajero 1.
  expect(find.text('Datos de facturación'), findsOneWidget);
  await _tap(tester, find.text('Usar datos del pasajero 1'));
  await _type(tester, 'bill-direccion', 'Av. Amazonas N23-45 y Wilson');
  await _tap(tester, find.text('Continuar a condiciones'));

  // 5. Condiciones: nada avanza hasta marcar las tres casillas.
  expect(find.text('Condiciones del viaje'), findsOneWidget);
  expect(find.text('Marca las 3 casillas para continuar.'), findsOne);
  for (final box in find.byType(Checkbox).evaluate().toList()) {
    await _tap(tester, find.byWidget(box.widget));
  }
  expect(find.text('Marca las 3 casillas para continuar.'), findsNothing);
  await _tap(tester, find.text('Continuar al pago'));

  // 6. Pago simulado: se aprueba y no se envía el número de tarjeta.
  expect(find.text('Pagar y emitir mis boletos'), findsOneWidget);
  await _type(tester, 'card-number', '4111111111111111');
  await _type(tester, 'card-holder', 'ANA PEREZ');
  await _type(tester, 'card-expiry', '1235');
  await _type(tester, 'card-cvv', '123');
  return container;
}

/// Define los grupos de escenarios con el arnés [launch].
void defineE2eScenarios(E2eLauncher launch) {
  group('Búsqueda de vuelos', () {
    testWidgets(
      'desde la home: elegir ruta, buscar y ver los vuelos con hora de Ecuador',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final api = E2eApi();
        await launch(tester, api);
        expect(find.text('¿A dónde viajas?'), findsOneWidget);

        await _tap(tester, find.text('Quito a Guayaquil'));
        await _tap(tester, find.text('Solo ida'));
        await _tap(tester, find.byKey(const ValueKey('search-submit')));

        expect(find.text('Quito a Guayaquil'), findsOneWidget); // título
        // 14:30 UTC = 09:30 en Ecuador, aunque el equipo esté en otra zona.
        expect(
          find.bySemanticsLabel(RegExp('Elegir vuelo RA100, 09:30')),
          findsOne,
        );
        expect(
          find.bySemanticsLabel(RegExp('Elegir vuelo RA102, 14:00')),
          findsOne,
        );
        expect(find.text(r'$86.00'), findsWidgets);
        expect(api.log, contains('GET /disponibilidad'));
        semantics.dispose();
      },
    );
  });

  group('Compra como invitado', () {
    testWidgets('de la búsqueda a la confirmación con el código de reserva', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final api = E2eApi();
      final container = await _fillPurchaseUntilCard(tester, launch, api);
      await tester.tap(find.text('Pagar y emitir mis boletos'));
      await tester.pumpAndSettle();

      // 7. Confirmación con el PNR y la hora de Ecuador.
      expect(_where(container), '/confirmacion/ORD-E2E0000001');
      expect(find.text('Tu reserva está confirmada'), findsOneWidget);
      expect(find.text('RAMX7K'), findsWidgets);
      expect(find.text('1357200000001'), findsOneWidget);
      expect(find.textContaining('09:30'), findsWidgets);

      // La compra viajó con un token de pasarela, nunca con la tarjeta.
      final compra =
          api.bodies['POST /ofertas/${E2eApi.offerId}/compra']!.first!
              as Map<Object?, Object?>;
      expect((compra['medio']! as Map<Object?, Object?>)['token'], isNotEmpty);
      expect(api.bodies.toString(), isNot(contains('4111111111111111')));
      semantics.dispose();
    });
  });

  group('Compra con fallo transitorio', () {
    testWidgets('Compra con fallo transitorio que se recupera', (tester) async {
      final api = E2eApi()..failPurchaseTimes = 1;
      final container = await _fillPurchaseUntilCard(tester, launch, api);
      await tester.tap(find.text('Pagar y emitir mis boletos'));
      await tester.pumpAndSettle();

      // La API respondió 503 una vez: la app reintentó sola, con la misma
      // clave, y la persona nunca vio un pago fallido.
      expect(api.purchaseKeys, hasLength(2));
      expect(api.purchaseKeys.first, isNotNull);
      expect(api.purchaseKeys.first, api.purchaseKeys.last);
      expect(find.text('No se pudo completar el pago'), findsNothing);
      expect(find.text('No pudimos confirmar tu pago'), findsNothing);
      expect(_where(container), '/confirmacion/ORD-E2E0000001');
      expect(find.text('Tu reserva está confirmada'), findsOneWidget);
    });

    testWidgets('si los reintentos no bastan, reintentar usa la misma clave', (
      tester,
    ) async {
      final api = E2eApi()..failPurchaseTimes = 3;
      final container = await _fillPurchaseUntilCard(tester, launch, api);
      await tester.tap(find.text('Pagar y emitir mis boletos'));
      await tester.pumpAndSettle();
      expect(find.text('No pudimos confirmar tu pago'), findsOneWidget);
      expect(api.purchaseKeys, hasLength(3));

      await _tap(tester, find.text('Reintentar el pago'));
      expect(api.purchaseKeys, hasLength(4));
      expect(api.purchaseKeys.toSet(), hasLength(1));
      expect(_where(container), '/confirmacion/ORD-E2E0000001');
    });
  });

  group('Rutas protegidas', () {
    testWidgets('/admin sin sesión redirige al login y recuerda a dónde iba', (
      tester,
    ) async {
      final container = await launch(tester, E2eApi(), location: '/admin');
      expect(_where(container), startsWith('/login?next=%2Fadmin'));
      expect(find.text('Iniciar sesión'), findsWidgets);
      expect(
        find.text('Esta sección es solo para administradores'),
        findsNothing,
      );
    });

    testWidgets('/mis-ordenes sin sesión de cliente pide iniciar sesión', (
      tester,
    ) async {
      final container = await launch(
        tester,
        E2eApi(),
        location: '/mis-ordenes',
      );
      expect(_where(container), '/login?next=%2Fmis-ordenes');
      expect(find.text('Iniciar sesión'), findsWidgets);
    });
  });
}
