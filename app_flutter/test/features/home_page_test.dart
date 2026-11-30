import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/app.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';

import '../support/fakes.dart';

ResponseBody _api(RequestOptions o) {
  if (o.path.endsWith('auth/invitado')) {
    return jsonResponse({
      'accessToken': makeJwt(kind: 'guest', sub: 'guest:1'),
      'tokenType': 'Bearer',
      'expiresIn': 3600,
    });
  }
  if (o.path.endsWith('localidades')) return jsonResponse(const <Object>[]);
  return jsonResponse({}, status: 404);
}

Future<(ProviderContainer, FakeAdapter)> _pump(
  WidgetTester tester, {
  String? token,
  Size size = const Size(1280, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final adapter = FakeAdapter(_api);
  final container = ProviderContainer(
    overrides: [
      initialTokenProvider.overrideWithValue(token),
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

  testWidgets('la home es el buscador y no crea sesión de invitado', (
    tester,
  ) async {
    final (container, adapter) = await _pump(tester);

    expect(find.text('¿A dónde viajas?'), findsOneWidget);
    expect(find.text('Buscar vuelos'), findsWidgets);
    expect(find.text('Rutas frecuentes'), findsOneWidget);
    expect(find.text('Quito a Guayaquil'), findsOneWidget);
    expect(find.text('Solo vuelos directos'), findsOneWidget);
    // El catálogo es público: buscar no necesita sesión.
    expect(container.read(sessionProvider).session, isNull);
    expect(
      adapter.requests.map((r) => r.path),
      isNot(contains('auth/invitado')),
    );
  });

  testWidgets('una ruta frecuente llena el buscador', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Quito a Guayaquil'));
    await tester.pumpAndSettle();
    // Sin catálogo cargado se ve el código en lugar de la ciudad.
    expect(find.text('UIO'), findsOneWidget);
    expect(find.text('GYE'), findsOneWidget);
  });

  testWidgets('el router aplica las guardas: /mis-ordenes pide login', (
    tester,
  ) async {
    await _pump(tester);
    final router = tester.element(find.byType(Scaffold).first);
    GoRouter.of(router).go('/mis-ordenes');
    await tester.pumpAndSettle();

    expect(find.text('Iniciar sesión'), findsWidgets);
    expect(find.text('Correo electrónico'), findsOneWidget);
  });

  testWidgets('una ruta que aún no se migra muestra «En migración»', (
    tester,
  ) async {
    await _pump(tester, token: makeJwt(roles: ['CUSTOMER', 'ADMIN']));
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/admin/dashboard');
    await tester.pumpAndSettle();
    expect(find.text('En migración'), findsOneWidget);
    expect(find.textContaining('AdminDashboardPage'), findsOneWidget);
  });

  testWidgets('una ruta desconocida muestra el 404', (tester) async {
    await _pump(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/no-existe');
    await tester.pumpAndSettle();
    expect(find.text('No encontramos esta página'), findsOneWidget);
  });
}
