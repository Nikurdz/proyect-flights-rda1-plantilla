import 'package:dio/dio.dart';
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/files/save_file.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/features/admin/presentation/audit/trace_flow_graph.dart';

import '../../support/app_host.dart';
import '../../support/fakes.dart';
import '../../support/pump_host.dart';
import 'admin_fixtures.dart';
import 'admin_system_fixtures.dart';

typedef _Handler = ResponseBody Function(RequestOptions o);

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

/// La API de sistema con datos de prueba; [extra] reemplaza una ruta
/// (`"GET admin/usuarios"`).
_Handler _api({Map<String, _Handler> extra = const {}}) => (o) {
  final custom = extra['${o.method} ${o.path}'];
  if (custom != null) return custom(o);
  switch ('${o.method} ${o.path}') {
    case 'GET admin/usuarios':
      return jsonResponse(
        usuariosJson(pagina: (o.queryParameters['pagina'] as int?) ?? 1),
      );
    case 'POST admin/usuarios':
      return jsonResponse(usuarioJson('cli-9', 'nueva@example.com'));
    case 'PUT admin/usuarios/cli-2/roles':
      return jsonResponse(
        usuarioJson('cli-2', 'lucia@example.com', roles: ['CUSTOMER', 'ADMIN']),
      );
    case 'PUT admin/usuarios/cli-4/roles':
      return jsonResponse(usuarioJson('cli-4', 'otro.admin@example.com'));
    case 'GET admin/webhooks/suscripciones':
      return jsonResponse(suscripcionesJson());
    case 'GET admin/webhooks/entregas':
      return jsonResponse(
        entregasJson(
          estado: o.queryParameters['estado'] as String?,
          pagina: (o.queryParameters['pagina'] as int?) ?? 1,
        ),
      );
    case 'POST admin/webhooks/entregas/d-1/reintentar':
      return jsonResponse({
        'deliveryId': 'd-1',
        'estado': 'PENDING',
        'mensaje': 'La entrega volvió a la cola.',
      });
    case 'GET admin/trazabilidad':
      return jsonResponse(
        trazaJson(antes: o.queryParameters['antes'] as String?),
      );
    case 'GET admin/trazabilidad/flujo':
      return jsonResponse(flujoJson());
    case 'GET admin/trazabilidad/mapa':
      return jsonResponse(mapaJson());
    case 'GET admin/trazabilidad/export.csv':
      return jsonResponse(
        'tipo,estado\nacceso.login,OK\n',
        contentType: 'text/csv',
      );
    case 'GET admin/observabilidad/resumen':
      return jsonResponse(obsResumenJson());
    case 'GET admin/observabilidad/runtime':
      return jsonResponse(obsRuntimeJson());
  }
  return jsonResponse({}, status: 404);
};

Future<(ProviderContainer, FakeAdapter)> _open(
  WidgetTester tester,
  String location, {
  Size size = wideSize,
  _Handler? api,
  FakeFileSaver? saver,
}) => pumpApp(
  tester,
  api: api ?? _api(),
  token: adminToken(),
  location: location,
  size: size,
  overrides: [if (saver != null) fileSaverProvider.overrideWithValue(saver)],
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String label) =>
    _tap(tester, find.text(label));

/// Escribe en un campo y lo suelta, para que las sugerencias no tapen lo demás.
Future<void> _enter(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(ValueKey(key)), text);
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Finder _button(String label) => find.widgetWithText(RamButton, label);

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  for (final (name, size) in [('ancho', wideSize), ('compacto', compactSize)]) {
    group('usuarios ($name)', () {
      testWidgets(
        'lista, avisa del próximo inicio de sesión y marca lo propio',
        (tester) async {
          await _open(tester, '/admin/usuarios', size: size);
          expect(find.text('admin@example.com'), findsOneWidget);
          expect(find.text('lucia@example.com'), findsOneWidget);
          expect(find.textContaining('inicia sesión de nuevo'), findsOneWidget);
          // «(tú)» en la fila de la sesión y su botón bloqueado con el motivo.
          expect(find.textContaining('(tú)'), findsOneWidget);
          expect(
            find.text('No puedes quitarte tu propio rol de administrador.'),
            findsOneWidget,
          );
          expect(find.text('Bloqueada'), findsOneWidget);
          expect(find.textContaining('Se desbloquea sola'), findsOneWidget);
          expect(find.text('Correo sin verificar'), findsOneWidget);
          expect(find.text('60 usuario(s) · página 1 de 3'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('el rol y la página se piden a la API', (tester) async {
        final (_, adapter) = await _open(tester, '/admin/usuarios', size: size);
        await _tapText(tester, 'Siguiente');
        expect(
          requestsTo(adapter, 'GET', 'admin/usuarios').last.queryParameters,
          {'pagina': 2, 'limite': 25},
        );
        await _tap(tester, find.byType(DropdownButton<String>).first);
        await _tap(tester, find.text('Cliente').last);
        final q = requestsTo(
          adapter,
          'GET',
          'admin/usuarios',
        ).last.queryParameters;
        expect(q['rol'], 'CUSTOMER');
        expect(q['pagina'], 1);
        expect(tester.takeException(), isNull);
      });

      testWidgets('la búsqueda espera a que se deje de escribir', (
        tester,
      ) async {
        final (_, adapter) = await _open(tester, '/admin/usuarios', size: size);
        final before = requestsTo(adapter, 'GET', 'admin/usuarios').length;
        await tester.enterText(find.byKey(const ValueKey('users-q')), 'luc');
        await tester.pump(const Duration(milliseconds: 100));
        expect(requestsTo(adapter, 'GET', 'admin/usuarios'), hasLength(before));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/usuarios',
          ).last.queryParameters['q'],
          'luc',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
      });

      testWidgets('hacer administrador pide confirmar y manda los roles', (
        tester,
      ) async {
        final (_, adapter) = await _open(tester, '/admin/usuarios', size: size);
        await _tap(tester, _button('Hacer administrador').first);
        expect(
          find.textContaining('Vas a dar el rol de administrador a'),
          findsOneWidget,
        );
        expect(
          find.text(
            'El cambio se aplica cuando esa persona inicie sesión de nuevo.',
          ),
          findsOneWidget,
        );
        await _tap(tester, _button('Hacer administrador').last);
        final put = requestsTo(adapter, 'PUT', 'admin/usuarios/cli-2/roles');
        expect(put, hasLength(1));
        expect(put.single.data, {
          'roles': ['CUSTOMER', 'ADMIN'],
        });
        expect(
          find.textContaining('ahora es administrador. El cambio se aplica'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('LAST_ADMIN se explica dentro de la confirmación', (
        tester,
      ) async {
        await _open(
          tester,
          '/admin/usuarios',
          size: size,
          api: _api(
            extra: {
              'PUT admin/usuarios/cli-4/roles': (o) =>
                  problem(409, 'LAST_ADMIN'),
            },
          ),
        );
        // La primera fila es la sesión actual (bloqueada): la de otro admin es
        // la segunda.
        await _tap(tester, _button('Quitar administrador').at(1));
        expect(
          find.textContaining('Vas a quitar el rol', findRichText: true),
          findsOneWidget,
        );
        await _tap(tester, _button('Quitar administrador').last);
        expect(
          find.textContaining('ni dejar el sistema sin administradores'),
          findsOneWidget,
        );
        // La confirmación sigue abierta para volver.
        expect(_button('Volver'), findsOneWidget);
      });

      testWidgets('crear un usuario valida, manda la clave y avisa', (
        tester,
      ) async {
        final (_, adapter) = await _open(tester, '/admin/usuarios', size: size);
        await _tap(tester, _button('Crear usuario').first);
        expect(find.text('La cuenta nace con el correo verificado.'), findsOne);

        await _tap(tester, _button('Crear usuario').last);
        expect(find.text('Ingresa los nombres.'), findsOneWidget);
        expect(find.text('Ingresa el correo.'), findsOneWidget);
        expect(find.text('Usa al menos 10 caracteres.'), findsOneWidget);
        expect(find.text('Ingresa la fecha de nacimiento.'), findsOneWidget);
        expect(requestsTo(adapter, 'POST', 'admin/usuarios'), isEmpty);

        await _enter(tester, 'user-nombres', 'Nora');
        await _enter(tester, 'user-apellidos', 'Prueba');
        await _enter(tester, 'user-correo', 'nueva@example.com');
        await _enter(tester, 'user-contrasena', 'clave-segura-1');
        await _enter(tester, 'user-nacimiento', '17051990');
        await _tap(tester, find.byKey(const ValueKey('user-admin')));
        await _tap(tester, _button('Crear usuario').last);

        final post = requestsTo(adapter, 'POST', 'admin/usuarios');
        expect(post, hasLength(1));
        expect(post.single.headers['Idempotency-Key'], matches(_uuid));
        expect(post.single.data, {
          'correo': 'nueva@example.com',
          'contrasena': 'clave-segura-1',
          'nombres': 'Nora',
          'apellidos': 'Prueba',
          'fechaNacimiento': '1990-05-17',
          'roles': ['CUSTOMER', 'ADMIN'],
        });
        expect(find.text('Usuario nueva@example.com creado.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('un correo repetido se explica sin cerrar el formulario', (
        tester,
      ) async {
        await _open(
          tester,
          '/admin/usuarios',
          size: size,
          api: _api(
            extra: {
              'POST admin/usuarios': (o) =>
                  problem(409, 'EMAIL_ALREADY_REGISTERED'),
            },
          ),
        );
        await _tap(tester, _button('Crear usuario').first);
        await _enter(tester, 'user-nombres', 'Nora');
        await _enter(tester, 'user-apellidos', 'Prueba');
        await _enter(tester, 'user-correo', 'admin@example.com');
        await _enter(tester, 'user-contrasena', 'clave-segura-1');
        await _enter(tester, 'user-nacimiento', '17051990');
        await _tap(tester, _button('Crear usuario').last);
        expect(
          find.text('Ya existe un usuario con ese correo. Usa otro correo.'),
          findsOneWidget,
        );
        expect(find.text('La cuenta nace con el correo verificado.'), findsOne);
      });
    });

    group('webhooks ($name)', () {
      testWidgets('suscripciones y entregas con su estado', (tester) async {
        await _open(tester, '/admin/webhooks', size: size);
        expect(find.text('partner:booking'), findsWidgets);
        expect(find.text('2 evento(s)'), findsOneWidget);
        expect(find.text('2 sin entregar'), findsOneWidget);
        expect(find.text('Sin entregar'), findsWidgets);
        expect(find.text('Pendiente'), findsWidgets);
        expect(find.text('Entregada'), findsWidgets);
        expect(find.text('HTTP 503'), findsWidgets);
        expect(find.textContaining('connect ECONNREFUSED'), findsOneWidget);
        expect(find.text('45 entrega(s) · página 1 de 3'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('los eventos de una suscripción se despliegan', (
        tester,
      ) async {
        await _open(tester, '/admin/webhooks', size: size);
        expect(find.text('booking.cancelled'), findsWidgets);
        await _tapText(tester, '2 evento(s)');
        expect(find.text('booking.confirmed'), findsOneWidget);
      });

      testWidgets('?estado=DEAD abre filtrado por lo que no llegó', (
        tester,
      ) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/webhooks?estado=DEAD',
          size: size,
        );
        final q = requestsTo(
          adapter,
          'GET',
          'admin/webhooks/entregas',
        ).first.queryParameters;
        expect(q['estado'], 'DEAD');
        expect(q['pagina'], 1);
        expect(q['limite'], 20);
        expect(find.text('1 activo'), findsOneWidget);
        // Solo la entrega muerta.
        expect(find.text('Reintentar'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('un estado desconocido en la URL se ignora', (tester) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/webhooks?estado=NADA',
          size: size,
        );
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/webhooks/entregas',
          ).first.queryParameters.containsKey('estado'),
          isFalse,
        );
      });

      testWidgets('reintentar una entrega la devuelve a la cola', (
        tester,
      ) async {
        final (_, adapter) = await _open(tester, '/admin/webhooks', size: size);
        await _tap(tester, _button('Reintentar').first);
        expect(
          requestsTo(adapter, 'POST', 'admin/webhooks/entregas/d-1/reintentar'),
          hasLength(1),
        );
        expect(
          find.textContaining('booking.cancelled (BMV9XB): La entrega volvió'),
          findsOneWidget,
        );
      });

      testWidgets('reintentar una entrega ya entregada se explica', (
        tester,
      ) async {
        await _open(
          tester,
          '/admin/webhooks',
          size: size,
          api: _api(
            extra: {
              'POST admin/webhooks/entregas/d-1/reintentar': (o) =>
                  problem(409, 'CONFLICT'),
            },
          ),
        );
        await _tap(tester, _button('Reintentar').first);
        expect(
          find.textContaining('Esta entrega ya fue confirmada'),
          findsOneWidget,
        );
      });

      testWidgets('ver las entregas de una suscripción las filtra', (
        tester,
      ) async {
        final (_, adapter) = await _open(tester, '/admin/webhooks', size: size);
        await _tap(tester, _button('Ver entregas').first);
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/webhooks/entregas',
          ).last.queryParameters['suscripcionId'],
          's-1',
        );
        expect(
          find.textContaining('Solo las entregas de la suscripción'),
          findsOne,
        );
        await _tapText(tester, 'Ver todas');
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/webhooks/entregas',
          ).last.queryParameters.containsKey('suscripcionId'),
          isFalse,
        );
      });

      testWidgets('las reglas de reintento se despliegan', (tester) async {
        await _open(tester, '/admin/webhooks', size: size);
        await _tapText(tester, 'Cuándo se reintenta una entrega');
        expect(
          find.textContaining('1 min, 5 min, 30 min, 2 h y 6 h'),
          findsOne,
        );
      });
    });

    group('trazabilidad ($name)', () {
      testWidgets('línea de tiempo y pasos de una saga', (tester) async {
        await _open(tester, '/admin/auditoria', size: size);
        expect(find.text('acceso.login'), findsOneWidget);
        expect(find.textContaining('compra-vuelo'), findsOneWidget);
        expect(find.text('Compensada'), findsOneWidget);
        expect(find.text('Saga'), findsWidgets);
        expect(find.text('(2 pasos)'), findsOneWidget);
        await _tap(
          tester,
          find.bySemanticsLabel('Ver los pasos de la saga compra-vuelo'),
        );
        expect(find.text('AUTORIZAR_PAGO'), findsOneWidget);
        expect(find.text('REVALIDAR_PRECIO'), findsOneWidget);
        expect(find.text('El precio cambió'), findsOneWidget);
        expect(find.text('1,4 s'), findsOneWidget);
        expect(find.text('Falló'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('filtra por orden y pide el cursor «antes»', (tester) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/auditoria',
          size: size,
        );
        await _tapText(tester, 'Cargar más');
        expect(find.text('acceso.logout'), findsOneWidget);
        expect(find.text('Cargar más'), findsNothing);
        final more = requestsTo(
          adapter,
          'GET',
          'admin/trazabilidad',
        ).last.queryParameters;
        expect(more['antes'], '2026-11-30T18:04:38.804Z');
        expect(more['limite'], 50);

        await _enter(tester, 'traza-numero', ' ORD-888E4T58TB ');
        await _tapText(tester, 'Buscar');
        final q = requestsTo(
          adapter,
          'GET',
          'admin/trazabilidad',
        ).last.queryParameters;
        expect(q['numero'], 'ORD-888E4T58TB');
        expect(q.containsKey('antes'), isFalse);
        expect(find.text('1 activo'), findsOneWidget);
        expect(find.text('Ver flujo de ORD-888E4T58TB'), findsOneWidget);
      });

      testWidgets('abre filtrada por la solicitud de la URL', (tester) async {
        final (container, adapter) = await _open(
          tester,
          '/admin/auditoria?correlationId=corr-9',
          size: size,
        );
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/trazabilidad',
          ).first.queryParameters['correlationId'],
          'corr-9',
        );
        expect(find.text('corr-9'), findsOneWidget);
        expect(find.text('Filtrando por la solicitud '), findsNothing);
        expect(find.textContaining('Filtrando por la solicitud'), findsOne);
        await _tap(tester, find.byTooltip('Quitar el filtro de solicitud'));
        expect(currentLocation(container), '/admin/auditoria');
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/trazabilidad',
          ).last.queryParameters.containsKey('correlationId'),
          isFalse,
        );
      });

      testWidgets('un id de solicitud en una fila filtra por él', (
        tester,
      ) async {
        final (container, adapter) = await _open(
          tester,
          '/admin/auditoria',
          size: size,
        );
        await _tap(tester, find.text('corr-2'));
        expect(
          currentLocation(container),
          '/admin/auditoria?correlationId=corr-2',
        );
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/trazabilidad',
          ).last.queryParameters['correlationId'],
          'corr-2',
        );
      });

      testWidgets('exporta el CSV con los filtros aplicados', (tester) async {
        final saver = FakeFileSaver();
        final (_, adapter) = await _open(
          tester,
          '/admin/auditoria',
          size: size,
          saver: saver,
        );
        await _tapText(tester, 'Exportar CSV');
        expect(
          requestsTo(adapter, 'GET', 'admin/trazabilidad/export.csv'),
          hasLength(1),
        );
        expect(
          saver.saved.single.filename,
          matches(RegExp(r'^trazabilidad-\d{4}-\d{2}-\d{2}\.csv$')),
        );
        expect(saver.saved.single.content, 'tipo,estado\nacceso.login,OK\n');
      });

      testWidgets('el flujo muestra el grafo y la lista de pasos', (
        tester,
      ) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/auditoria',
          size: size,
        );
        await _tap(tester, _button('Ver flujo').first);
        expect(find.text('Flujo de comunicación'), findsOneWidget);
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/trazabilidad/flujo',
          ).single.queryParameters,
          {'correlationId': 'corr-1'},
        );
        expect(find.textContaining('Reúne 2 solicitudes'), findsOneWidget);

        // El grafo: 3 nodos y 4 flechas (incluido el lazo api -> api).
        final paint = tester.widget<CustomPaint>(
          find.byKey(const ValueKey('trace-graph')),
        );
        final painter = paint.painter! as TraceGraphPainter;
        expect(painter.layout.nodes.map((n) => n.id), ['web', 'api', 'pagos']);
        expect(painter.edges, hasLength(4));
        expect(painter.edges.map((e) => e.edge.orden), [1, 2, 3, 4]);
        expect(painter.edges.last.geometry.c2, isNotNull);

        // La lista alternativa tiene los mismos pasos, en orden.
        expect(find.text('Pasos del flujo'), findsOneWidget);
        expect(
          find.textContaining('1. Cliente web → API Vuelos: Solicitud'),
          findsOneWidget,
        );
        expect(
          find.textContaining('2. API Vuelos → Pagos: AUTORIZAR_PAGO'),
          findsOneWidget,
        );
        expect(
          find.textContaining('3. Pagos → API Vuelos: PagoAutorizado'),
          findsOneWidget,
        );
        expect(
          find.textContaining('4. API Vuelos → API Vuelos: Auditoría'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('elegir un paso muestra el detalle de la flecha', (
        tester,
      ) async {
        await _open(tester, '/admin/auditoria', size: size);
        await _tap(tester, _button('Ver flujo').first);
        expect(find.textContaining('Elige una flecha'), findsOneWidget);
        await _tap(
          tester,
          find.textContaining('2. API Vuelos → Pagos: AUTORIZAR_PAGO'),
        );
        expect(find.text('Detalle de la flecha'), findsOneWidget);
        expect(find.text('API Vuelos → Pagos'), findsOneWidget);
        expect(find.text('Saga'), findsWidgets);
        expect(find.text('15 ms'), findsWidgets);
        expect(find.text('Error'), findsWidgets);
        expect(find.textContaining('Elige una flecha'), findsNothing);
      });

      testWidgets('el grafo anuncia cada flecha a los lectores', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _open(tester, '/admin/auditoria', size: size);
        await _tap(tester, _button('Ver flujo').first);
        final labels = <String>[];
        void walk(SemanticsNode node) {
          labels.add(node.label);
          node.visitChildren((c) {
            walk(c);
            return true;
          });
        }

        walk(tester.getSemantics(find.byKey(const ValueKey('trace-graph'))));
        expect(labels, contains('Componente Pagos'));
        expect(
          labels,
          contains('Paso 2: API Vuelos a Pagos, AUTORIZAR_PAGO. Estado: Error'),
        );
        expect(labels.where((l) => l.startsWith('Paso ')), hasLength(4));
        expect(labels.where((l) => l.startsWith('Componente ')), hasLength(3));
        handle.dispose();
      });

      testWidgets('el mapa general dibuja los enlaces con su total', (
        tester,
      ) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/auditoria',
          size: size,
        );
        await _tapText(tester, 'Mapa general');
        expect(find.text('Mapa general de comunicación'), findsOneWidget);
        expect(
          requestsTo(adapter, 'GET', 'admin/trazabilidad/mapa'),
          hasLength(1),
        );
        expect(find.text('Enlaces'), findsOneWidget);
        expect(
          find.textContaining('Cliente web → API Vuelos: 11 llamadas'),
          findsOne,
        );
        expect(
          find.textContaining('API Vuelos → Booking: 9 llamadas, 2 con error'),
          findsOneWidget,
        );
        final paint = tester.widget<CustomPaint>(
          find.byKey(const ValueKey('trace-graph')),
        );
        final painter = paint.painter! as TraceGraphPainter;
        expect(painter.layout.nodes, hasLength(3));
        expect(painter.edges, hasLength(2));
        expect(painter.edges.last.edge.errores, 2);
        expect(tester.takeException(), isNull);
      });

      testWidgets('sin actividad explica qué hacer', (tester) async {
        await _open(
          tester,
          '/admin/auditoria',
          size: size,
          api: _api(
            extra: {
              'GET admin/trazabilidad': (o) =>
                  jsonResponse({'items': <Object>[], 'siguiente': null}),
            },
          ),
        );
        expect(
          find.text('No hay actividad registrada con estos filtros'),
          findsOneWidget,
        );
      });
    });

    group('observabilidad ($name)', () {
      testWidgets('indicadores, estados y pendientes', (tester) async {
        await _open(tester, '/admin/observabilidad', size: size);
        expect(find.text('Todo en orden'), findsOneWidget);
        expect(find.text('Órdenes'), findsWidgets);
        expect(find.text('3 emitidas'), findsOneWidget);
        expect(find.text(r'$239.20'), findsOneWidget);
        expect(find.text('3 órdenes cobradas'), findsOneWidget);
        expect(find.text('20 %'), findsOneWidget);
        expect(find.text('31,8 %'), findsOneWidget);
        expect(find.text('1,2 %'), findsOneWidget);
        expect(find.text('1480768 de 2171340 asientos libres'), findsOne);
        expect(find.text('Pagos por estado'), findsOneWidget);
        expect(find.text('Capturado'), findsOneWidget);
        expect(find.text('Convertida en reserva'), findsOneWidget);
        expect(find.text('Pendientes de reconciliación'), findsOneWidget);
        expect(find.text('Emitida, falta cobrar'), findsOneWidget);
        expect(
          find.textContaining('CREAR', findRichText: true),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('lo pendiente se cuenta y la ventana cambia la consulta', (
        tester,
      ) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/observabilidad',
          size: size,
          api: _api(
            extra: {
              'GET admin/observabilidad/resumen': (o) =>
                  jsonResponse(obsResumenJson(capturaPendiente: 4)),
            },
          ),
        );
        expect(find.text('4 por revisar'), findsOneWidget);
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/observabilidad/resumen',
          ).first.queryParameters,
          {'ventana': '24h'},
        );
        await _tapText(tester, 'Últimos 7 días');
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/observabilidad/resumen',
          ).last.queryParameters,
          {'ventana': '7d'},
        );
      });

      testWidgets('«En vivo» aclara que parte de cero y se puede pausar', (
        tester,
      ) async {
        await _open(tester, '/admin/observabilidad', size: size);
        expect(find.text('En vivo'), findsWidgets);
        expect(
          find.text(
            'Contadores de este proceso: parten de cero en cada reinicio del '
            'servidor.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('En vivo · actualizado'), findsOneWidget);
        expect(find.text('1 h 2 min'), findsOneWidget);
        expect(find.text('Errores 5xx'), findsOneWidget);
        await _tap(tester, _button('Pausar'));
        expect(find.textContaining('En pausa · actualizado'), findsOneWidget);
        expect(_button('Reanudar'), findsOneWidget);
        await _tap(tester, _button('Reanudar'));
        expect(find.textContaining('En vivo · actualizado'), findsOneWidget);
      });

      testWidgets('rutas, procesos, errores e integración con Booking', (
        tester,
      ) async {
        await _open(tester, '/admin/observabilidad', size: size);
        expect(find.text('Rutas más usadas'), findsOneWidget);
        expect(find.textContaining('/auth/login'), findsWidgets);
        expect(find.text('Reconciliación de pagos y avisos'), findsOneWidget);
        expect(find.text('Falló: timeout'), findsOneWidget);
        expect(find.text('Entrega de webhooks'), findsOneWidget);
        expect(find.text('VALIDATION_FAILED'), findsOneWidget);
        expect(find.text('ClienteRegistrado'), findsOneWidget);
        expect(find.text('Integración con Booking'), findsWidgets);
        expect(find.text('Suscrito'), findsOneWidget);
        expect(find.text('Activo (por HTTP)'), findsOneWidget);
        expect(find.textContaining('8 enviados · 1 rechazados'), findsOne);
        expect(find.text('Ver entregas de webhooks'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('la gráfica de latencia tiene su tabla de datos', (
        tester,
      ) async {
        await _open(tester, '/admin/observabilidad', size: size);
        expect(find.text('Latencia de las rutas más usadas'), findsOneWidget);
        expect(find.textContaining('5xx'), findsWidgets);
        await _tap(tester, find.text('Ver datos en tabla'));
        expect(find.text('Prom. (ms)'), findsOneWidget);
        expect(find.text('190'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('un error del resumen se explica y deja reintentar', (
        tester,
      ) async {
        await _open(
          tester,
          '/admin/observabilidad',
          size: size,
          api: _api(
            extra: {
              'GET admin/observabilidad/resumen': (o) =>
                  problem(500, 'INTERNAL'),
            },
          ),
        );
        expect(find.text('Reintentar'), findsOneWidget);
        // «En vivo» sigue funcionando por su lado.
        expect(find.text('1 h 2 min'), findsOneWidget);
      });
    });
  }

  testWidgets('el enlace de integración lleva a los webhooks', (tester) async {
    final (container, _) = await _open(tester, '/admin/observabilidad');
    await _tapText(tester, 'Ver entregas de webhooks');
    expect(currentLocation(container), '/admin/webhooks');
  });

  testWidgets('un cliente sin rol ADMIN no pide nada de sistema', (
    tester,
  ) async {
    final (_, adapter) = await pumpApp(
      tester,
      api: _api(),
      token: makeJwt(),
      location: '/admin/usuarios',
    );
    expect(
      find.text('Esta sección es solo para administradores'),
      findsOneWidget,
    );
    expect(adapter.requests.where((r) => r.path.startsWith('admin/')), isEmpty);
  });
}
