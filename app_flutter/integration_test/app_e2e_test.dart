// Escenarios e2e de la app (portados de `frontend/e2e/*.e2e.ts`, Playwright)
// sobre la app real: router, guardas y cabecera completos, con la API
// simulada de `test/support/e2e_api.dart` (el equivalente de `page.route`),
// sin backend ni red.
//
//   flutter test integration_test -d windows
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/app.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/config/app_config.dart';
import 'package:ram_alliance_app/core/config/config_provider.dart';
import 'package:ram_alliance_app/core/router/app_router.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';

import '../test/support/e2e_api.dart';
import '../test/support/e2e_scenarios.dart';
import '../test/support/fakes.dart';

Future<ProviderContainer> _launch(
  WidgetTester tester,
  E2eApi api, {
  String location = '/',
}) async {
  final adapter = FakeAdapter(api.handleWithLatency);
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      initialTokenProvider.overrideWithValue(null),
      appConfigProvider.overrideWithValue(
        const AppConfig(
          apiUrl: 'http://e2e/api/v1',
          showTestCards: false,
          publicWebUrl: 'https://ram.e2e',
        ),
      ),
      apiClientProvider.overrideWith(
        (ref) => testClient(
          adapter,
          readToken: () => ref.read(sessionProvider).token,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  // Ventana de escritorio fija de 1280 x 900 puntos lógicos: la escala y el
  // tamaño de la pantalla del equipo no deben cambiar el diseño que se prueba.
  tester.view
    ..physicalSize = const Size(1280, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const RamApp()),
  );
  await tester.pumpAndSettle();
  if (location != '/') {
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }
  return container;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Los fotogramas solo cuando el test los pide, como en las pruebas de
  // widgets: sin ello el reloj real y los temporizadores de la app (cuenta
  // atrás) se cruzan con las esperas del test.
  // ignore: cascade_invocations
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  setUpAll(initTime);
  defineE2eScenarios(_launch);
}
