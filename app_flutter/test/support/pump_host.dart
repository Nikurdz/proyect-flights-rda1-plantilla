import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/config/app_config.dart';
import 'package:ram_alliance_app/core/config/config_provider.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';

import 'fakes.dart';

/// Responde a una petición de la API falsa.
typedef ApiHandler = ResponseBody Function(RequestOptions options);

/// Un problema `application/problem+json` como el que envía el backend.
ResponseBody problem(
  int status,
  String code, {
  List<Map<String, String>> invalidParams = const [],
}) => jsonResponse(
  {
    'type': 'about:blank',
    'title': code,
    'status': status,
    'code': code,
    'invalidParams': invalidParams,
  },
  status: status,
  contentType: 'application/problem+json',
  headers: {'x-correlation-id': 'corr-$status'},
);

/// Sin respuesta del servidor (red caída).
Never networkDown(RequestOptions o) => throw DioException(
  requestOptions: o,
  type: DioExceptionType.connectionError,
);

/// Monta [child] dentro de un `MaterialApp` con el tema RAM y la API falsa.
///
/// Devuelve el contenedor de Riverpod y el adaptador (con las peticiones
/// hechas).
Future<(ProviderContainer, FakeAdapter)> pumpHost(
  WidgetTester tester,
  Widget child, {
  required ApiHandler api,
  bool showTestCards = false,
  List<Override> overrides = const [],
  String? token,
  Size size = const Size(900, 3000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final adapter = FakeAdapter(api);
  final container = ProviderContainer(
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
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        locale: const Locale('es', 'EC'),
        supportedLocales: const [Locale('es', 'EC'), Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (container, adapter);
}

/// El cuerpo JSON de una petición ya hecha.
Object? bodyOf(RequestOptions o) => o.data;

/// Peticiones hechas con [method] a un camino que termina en [suffix].
List<RequestOptions> callsTo(
  FakeAdapter adapter,
  String method,
  String suffix,
) => [
  for (final r in adapter.requests)
    if (r.method == method && r.path.endsWith(suffix)) r,
];

/// Cuando una prueba necesita ver el árbol de semántica.
SemanticsHandle ensureSemantics(WidgetTester tester) =>
    tester.ensureSemantics();
