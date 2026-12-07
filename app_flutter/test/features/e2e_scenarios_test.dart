// Los mismos escenarios que `integration_test/app_e2e_test.dart`, en la VM de
// pruebas (sin ventana): rápidos, para el día a día y la CI de Linux.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/app.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/config/app_config.dart';
import 'package:ram_alliance_app/core/config/config_provider.dart';
import 'package:ram_alliance_app/core/router/app_router.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';

import '../support/e2e_api.dart';
import '../support/e2e_scenarios.dart';
import '../support/fakes.dart';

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
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });
  defineE2eScenarios(_launch);
}
