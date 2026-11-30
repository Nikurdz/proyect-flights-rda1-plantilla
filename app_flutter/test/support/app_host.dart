import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:ram_alliance_app/app.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/config/app_config.dart';
import 'package:ram_alliance_app/core/config/config_provider.dart';
import 'package:ram_alliance_app/core/router/app_router.dart';

import 'fakes.dart';

/// Arranca la app completa (router, cabecera, guardas) con una API falsa y
/// navega a [location].
Future<(ProviderContainer, FakeAdapter)> pumpApp(
  WidgetTester tester, {
  required ResponseBody Function(RequestOptions options) api,
  String? token,
  String location = '/',
  Size size = const Size(1280, 1000),
  bool showTestCards = false,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final adapter = FakeAdapter(api);
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      initialTokenProvider.overrideWithValue(token),
      appConfigProvider.overrideWithValue(
        AppConfig(
          apiUrl: 'http://test/api/v1',
          showTestCards: showTestCards,
          publicWebUrl: 'https://ram.test',
        ),
      ),
      apiClientProvider.overrideWith(
        (ref) => testClient(
          adapter,
          readToken: () => ref.read(sessionProvider).token,
        ),
      ),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const RamApp()),
  );
  await tester.pumpAndSettle();
  if (location != '/') {
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }
  return (container, adapter);
}

/// La ruta actual del router.
String currentLocation(ProviderContainer container) {
  final config = container
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration;
  return config.uri.toString();
}
