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
    'iata': 'LOH',
    'ciudad': 'Loja',
    'nombre': 'Camilo Ponce Enríquez',
    'pais': 'EC',
    'paisNombre': 'Ecuador',
    'zonaHoraria': 'America/Guayaquil',
  },
];

ResponseBody _api(RequestOptions o, {bool failAirports = false}) {
  if (o.path.endsWith('auth/invitado')) {
    return jsonResponse({
      'accessToken': makeJwt(kind: 'guest', sub: 'guest:1'),
      'tokenType': 'Bearer',
      'expiresIn': 3600,
    });
  }
  if (o.path.endsWith('localidades')) {
    if (failAirports) {
      return jsonResponse(
        {'code': 'SERVICE_UNAVAILABLE', 'title': 'Servicio no disponible'},
        status: 503,
        contentType: 'application/problem+json',
        headers: {'x-correlation-id': 'corr-xyz'},
      );
    }
    return jsonResponse(_airports);
  }
  return jsonResponse({}, status: 404);
}

Future<(ProviderContainer, FakeAdapter)> _pump(
  WidgetTester tester, {
  bool failAirports = false,
  String? token,
}) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final adapter = FakeAdapter((o) => _api(o, failAirports: failAirports));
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

  testWidgets('sin sesión crea un invitado y lista los aeropuertos', (
    tester,
  ) async {
    final (container, adapter) = await _pump(tester);

    expect(find.text('UIO'), findsOneWidget);
    expect(find.text('Quito'), findsOneWidget);
    expect(find.text('LOH'), findsOneWidget);
    expect(find.text('Loja'), findsOneWidget);

    final session = container.read(sessionProvider).session;
    expect(session?.isGuest, isTrue);
    expect(
      adapter.requests.map((r) => r.path),
      containsAllInOrder(['auth/invitado', 'localidades']),
    );
  });

  testWidgets('con sesión previa no vuelve a crear invitado', (tester) async {
    final (_, adapter) = await _pump(
      tester,
      token: makeJwt(kind: 'guest', sub: 'guest:9'),
    );

    expect(find.text('UIO'), findsOneWidget);
    expect(
      adapter.requests.map((r) => r.path),
      isNot(contains('auth/invitado')),
    );
    expect(adapter.requests.first.headers['Authorization'], isNotNull);
  });

  testWidgets('si la API falla muestra el error y el código de soporte', (
    tester,
  ) async {
    await _pump(tester, failAirports: true);

    expect(find.textContaining('El servicio no responde'), findsOneWidget);
    expect(find.textContaining('corr-xyz'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.text('UIO'), findsNothing);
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
    await _pump(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/resultados');
    await tester.pumpAndSettle();
    expect(find.text('En migración'), findsOneWidget);
    expect(find.textContaining('ResultsPage'), findsOneWidget);
  });

  testWidgets('una ruta desconocida muestra el 404', (tester) async {
    await _pump(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/no-existe');
    await tester.pumpAndSettle();
    expect(find.text('No encontramos esta página'), findsOneWidget);
  });
}
