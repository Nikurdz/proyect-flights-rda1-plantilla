// Accesibilidad de las pantallas clave: guías de Flutter (`meetsGuideline`),
// escalado de texto 1,3 y teclado. Ver `HEURISTICAS-NIELSEN.md` y
// `RDA3-docs/MIGRACION-FLUTTER.md` (sección «Accesibilidad»).
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/skip_link.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_dialogs.dart';

import '../features/admin/admin_fixtures.dart';
import '../support/app_host.dart';
import '../support/e2e_api.dart';
import '../support/fakes.dart';

const _wide = Size(1280, 900);
const _compact = Size(360, 780);

ResponseBody _adminApi(RequestOptions o) {
  switch ('${o.method} ${o.path}') {
    case 'GET admin/ordenes':
      return jsonResponse({
        'items': [
          ordenJson('ORD-A1', pnr: 'AAA111'),
          ordenJson('ORD-A2', pnr: 'BBB222'),
        ],
      });
    case 'GET localidades':
      return jsonResponse(localidadesJson());
  }
  return jsonResponse({}, status: 404);
}

ResponseBody _homeApi(RequestOptions o) => o.path == 'localidades'
    ? jsonResponse(localidadesJson())
    : jsonResponse({}, status: 404);

/// Una pantalla clave: cómo se abre.
class _Screen {
  const _Screen(this.name, this.open);

  final String name;
  final Future<void> Function(WidgetTester tester, Size size) open;
}

final String _guest = makeJwt(kind: 'guest', sub: 'guest:e2e', roles: const []);

final _screens = <_Screen>[
  _Screen('inicio', (tester, size) async {
    await pumpApp(tester, api: _homeApi, size: size);
  }),
  _Screen('checkout (pasajeros)', (tester, size) async {
    final api = E2eApi();
    await pumpApp(
      tester,
      api: api.handle,
      token: _guest,
      location: '/checkout/${E2eApi.offerId}',
      size: size,
    );
  }),
  _Screen('confirmación', (tester, size) async {
    final api = E2eApi();
    await pumpApp(
      tester,
      api: api.handle,
      token: _guest,
      location: '/confirmacion/ORD-E2E0000001',
      size: size,
    );
  }),
  _Screen('admin · órdenes', (tester, size) async {
    await pumpApp(
      tester,
      api: _adminApi,
      token: adminToken(),
      location: '/admin/ordenes',
      size: size,
    );
  }),
];

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  for (final screen in _screens) {
    group('accesibilidad · ${screen.name}', () {
      testWidgets('objetivos táctiles de 48 px en compacto', (tester) async {
        final handle = tester.ensureSemantics();
        await screen.open(tester, _compact);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('todo objetivo táctil tiene etiqueta', (tester) async {
        final handle = tester.ensureSemantics();
        await screen.open(tester, _wide);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('contraste de texto AA', (tester) async {
        final handle = tester.ensureSemantics();
        await screen.open(tester, _wide);
        // La guía mide una captura a 1 px por punto lógico: con el texto
        // fino (14 px, peso 400) ningún píxel queda cubierto del todo y mide
        // el borde suavizado (falsos «3:1»). Con el texto ampliado hay píxeles
        // de color pleno y mide el color real. Los desbordes de esa escala no
        // importan aquí (el escalado se prueba en otro test).
        tester.platformDispatcher.textScaleFactorTestValue = 3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpAndSettle();
        tester.takeException();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });

      for (final size in [_wide, _compact]) {
        testWidgets('texto al 130 % sin desbordes (${size.width.toInt()} px)', (
          tester,
        ) async {
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await screen.open(tester, size);
          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  group('teclado', () {
    testWidgets('el orden de Tab es enlace de salto, cabecera, contenido', (
      tester,
    ) async {
      await pumpApp(tester, api: _homeApi);
      expect(find.text('Saltar al contenido'), findsOneWidget);
      // Oculto (alto 0) hasta recibir el foco.
      expect(tester.getSize(find.byType(SkipLink)).height, 0);

      // El foco empieza en el contenido (el ámbito de la ruta): Mayús+Tab recorre
      // el contenido y sube por la cabecera hasta
      // el enlace de salto, que aparece al recibirlo.
      var reached = false;
      final visited = <String>[];
      for (var i = 0; i < 40 && !reached; i++) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pumpAndSettle();
        reached = tester.getSize(find.byType(SkipLink)).height == 48;
        visited.add(
          '${FocusManager.instance.primaryFocus?.context?.size?.height}',
        );
      }
      expect(
        reached,
        isTrue,
        reason: 'no se llegó al enlace de salto $visited',
      );

      // Enter lo activa: el foco pasa al contenido de la página.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'contenido');

      // Y el siguiente Tab entra al buscador, no a la cabecera.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.text('Ida y vuelta'), findsOneWidget);
    });

    testWidgets('Tab recorre el buscador y Enter activa una ruta frecuente', (
      tester,
    ) async {
      await pumpApp(tester, api: _homeApi);
      // Tab hasta llegar a la ruta frecuente «Quito a Guayaquil».
      for (var i = 0; i < 40; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final label = FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<Semantics>()
            ?.properties
            .label;
        if (label == 'Quito a Guayaquil') break;
      }
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Quito (UIO)'), findsOneWidget);
      expect(find.text('Guayaquil (GYE)'), findsOneWidget);
    });

    testWidgets('Escape cierra el diálogo de tarifas', (tester) async {
      final api = E2eApi();
      await pumpApp(
        tester,
        api: api.handle,
        location:
            '/resultados?origin=UIO&destination=GYE&outbound=2030-06-15'
            '&trip=OW&adt=1&cabin=ECONOMY&sort=RECOMENDADO',
      );
      await tester.tap(find.text('Elegir').first);
      await tester.pumpAndSettle();
      expect(find.text('Elegir Basic'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Elegir Basic'), findsNothing);
    });

    for (final (name, size) in [('ancho', _wide), ('compacto', _compact)]) {
      testWidgets('Escape cierra un diálogo de administración ($name)', (
        tester,
      ) async {
        await pumpApp(
          tester,
          api: (o) => switch ('${o.method} ${o.path}') {
            'GET admin/aeropuertos' => jsonResponse({
              'items': [aeropuertoJson('LOH', 'Loja')],
              'total': 1,
              'pagina': 1,
              'limite': 25,
            }),
            _ => jsonResponse(localidadesJson()),
          },
          token: adminToken(),
          location: '/admin/aeropuertos',
          size: size,
        );
        await tester.tap(find.text('Nuevo aeropuerto'));
        await tester.pumpAndSettle();
        expect(find.byType(AdminDialogFrame), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(AdminDialogFrame), findsNothing);
      });
    }
  });
}
