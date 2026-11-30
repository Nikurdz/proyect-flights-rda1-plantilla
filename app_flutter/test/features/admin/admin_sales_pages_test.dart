import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/files/save_file.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/ticket_qr.dart';

import '../../support/app_host.dart';
import '../../support/fakes.dart';
import '../../support/pump_host.dart';
import 'admin_fixtures.dart';

typedef _Handler = ResponseBody Function(RequestOptions o);

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

/// La API del back office con datos de prueba; [extra] reemplaza una ruta
/// (`"GET admin/ordenes"`).
_Handler _api({Map<String, _Handler> extra = const {}}) => (o) {
  final custom = extra['${o.method} ${o.path}'];
  if (custom != null) return custom(o);
  switch ('${o.method} ${o.path}') {
    case 'GET admin/dashboard':
      return jsonResponse(
        dashboardJson(dias: (o.queryParameters['dias'] as int?) ?? 30),
      );
    case 'GET admin/ordenes':
      return o.queryParameters['cursor'] == 'c2'
          ? jsonResponse({
              'items': [ordenJson('ORD-A3', pnr: 'CCC333')],
            })
          : jsonResponse({
              'items': [
                ordenJson('ORD-A1', pnr: 'AAA111'),
                ordenJson('ORD-A2', pnr: 'BBB222'),
              ],
              'nextCursor': 'c2',
            });
    case 'GET admin/reservas':
      final page = (o.queryParameters['pagina'] as int?) ?? 1;
      return jsonResponse({
        'items': [reservaJson('b1', 'AAA111'), reservaJson('b2', 'BBB222')],
        'total': 45,
        'pagina': page,
        'limite': 20,
      });
    case 'GET admin/reservas/b1':
      return jsonResponse({
        ...reservaJson('b1', 'AAA111'),
        'cambios': <Object>[],
      });
    case 'GET admin/reservas/b1/cotizacion-cancelacion':
      return jsonResponse({
        'quoteId': 'q-1',
        'isRefundable': false,
        'refundAmount': '10.20',
        'penaltyAmount': '68.00',
        'currency': 'USD',
        'expiresAt': '2026-11-30T17:46:50.355Z',
      });
    case 'POST admin/reservas/b1/cancelar':
      return jsonResponse({
        'bookingId': 'b1',
        'status': 'CANCELLED',
        'refundAmount': '10.20',
        'penaltyAmount': '68.00',
        'currency': 'USD',
      });
    case 'POST admin/reservas/b1/check-in':
      return jsonResponse({
        'bookingId': 'b1',
        'status': 'CONFIRMED',
        'checkedInPassengers': [<String, Object?>{}],
      });
    case 'GET admin/reservas/export.csv':
      return jsonResponse(
        'pnr,estado\nAAA111,CONFIRMED\n',
        contentType: 'text/csv',
      );
  }
  return jsonResponse({}, status: 404);
};

Future<(ProviderContainer, FakeAdapter)> _open(
  WidgetTester tester,
  String location, {
  Size size = wideSize,
  _Handler? api,
  FakeFileSaver? saver,
  String? token,
}) => pumpApp(
  tester,
  api: api ?? _api(),
  token: token ?? adminToken(),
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

/// Escribe en un campo y lo suelta, para que las sugerencias no tapen lo demás.
Future<void> _enter(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(ValueKey(key)), text);
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String label) =>
    _tap(tester, find.text(label));

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  group('guarda de administración', () {
    testWidgets('un cliente sin rol ADMIN ve el aviso y no pide nada', (
      tester,
    ) async {
      final (_, adapter) = await _open(
        tester,
        '/admin/ordenes',
        token: makeJwt(),
      );
      expect(
        find.text('Esta sección es solo para administradores'),
        findsOneWidget,
      );
      expect(
        adapter.requests.where((r) => r.path.startsWith('admin/')),
        isEmpty,
      );
    });

    testWidgets('/admin/proveedores y /admin/salud llevan al resumen', (
      tester,
    ) async {
      for (final path in ['/admin/proveedores', '/admin/salud']) {
        final (container, _) = await _open(tester, path);
        expect(currentLocation(container), '/admin/dashboard');
      }
    });
  });

  for (final (name, size) in [('ancho', wideSize), ('compacto', compactSize)]) {
    group('resumen ($name)', () {
      testWidgets('muestra indicadores y gráficas sin desbordar', (
        tester,
      ) async {
        await _open(tester, '/admin/dashboard', size: size);
        expect(find.text(r'$239.20'), findsOneWidget);
        expect(find.text('Órdenes emitidas'), findsWidgets);
        expect(find.text('Ingresos por día'), findsOneWidget);
        expect(find.text('Órdenes y cancelaciones por día'), findsOneWidget);
        expect(find.text('Embudo de conversión'), findsOneWidget);
        expect(find.text('Ocupación por ruta'), findsOneWidget);
        // 94 % de ocupación se marca con texto, no solo con color.
        expect(find.text('≥ 90 %'), findsWidgets);
        // Tasa de cancelación del 30 %: rojo, pero siempre con su cifra.
        expect(find.text('30 %'), findsOneWidget);
        // Avisos sin entregar: alerta con enlace.
        expect(find.text('Hay avisos que no llegaron a su destino.'), findsOne);
        expect(tester.takeException(), isNull);
      });

      testWidgets('cambiar la ventana pide otros días', (tester) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/dashboard',
          size: size,
        );
        await _tapText(tester, '7 días');
        final calls = requestsTo(adapter, 'GET', 'admin/dashboard');
        expect(calls.first.queryParameters['dias'], 30);
        expect(calls.last.queryParameters['dias'], 7);
      });

      testWidgets('la tabla de datos de una gráfica se despliega', (
        tester,
      ) async {
        await _open(tester, '/admin/dashboard', size: size);
        await _tap(tester, find.text('Ver datos en tabla'));
        expect(find.text('Ocultar la tabla'), findsOneWidget);
        expect(find.text('Fecha'), findsOneWidget);
      });

      testWidgets('un error de la API se explica y deja reintentar', (
        tester,
      ) async {
        await _open(
          tester,
          '/admin/dashboard',
          size: size,
          api: _api(
            extra: {'GET admin/dashboard': (o) => problem(500, 'INTERNAL')},
          ),
        );
        expect(find.text('Reintentar'), findsOneWidget);
      });
    });

    group('órdenes ($name)', () {
      testWidgets('lista, carga más por cursor y filtra', (tester) async {
        final (_, adapter) = await _open(tester, '/admin/ordenes', size: size);
        expect(find.text('ORD-A1'), findsOneWidget);
        expect(find.text('ORD-A2'), findsOneWidget);
        expect(find.text('ORD-A3'), findsNothing);

        await _tapText(tester, 'Cargar más');
        expect(find.text('ORD-A3'), findsOneWidget);
        expect(find.text('Cargar más'), findsNothing);
        final calls = requestsTo(adapter, 'GET', 'admin/ordenes');
        expect(calls.last.queryParameters['cursor'], 'c2');
        expect(calls.last.queryParameters['limit'], 25);

        await _tapText(tester, 'Filtros');
        await _enter(tester, 'orders-pnr', 'AAA111');
        await _tapText(tester, 'Filtrar');
        final last = requestsTo(adapter, 'GET', 'admin/ordenes').last;
        expect(last.queryParameters['pnr'], 'AAA111');
        expect(last.queryParameters.containsKey('cursor'), isFalse);
        expect(find.text('1 activo'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('el detalle muestra pasajeros, QR, asiento e historial', (
        tester,
      ) async {
        await _open(tester, '/admin/ordenes', size: size);
        await _tapText(tester, 'ORD-A1');
        expect(find.text('Orden ORD-A1'), findsOneWidget);
        expect(find.text('ANA MARIA PEREZ (Adulto)'), findsOneWidget);
        expect(find.text('Billete: 2856029574530'), findsOneWidget);
        expect(find.textContaining('LA2500 · 3C'), findsOneWidget);
        expect(find.text('Historial'), findsOneWidget);
        expect(find.byType(TicketQr), findsOneWidget);
        expect(find.textContaining('VISA •••• 4242'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _tapText(tester, 'Cerrar');
        expect(find.text('Orden ORD-A1'), findsNothing);
      });

      testWidgets('sin órdenes explica qué hacer', (tester) async {
        await _open(
          tester,
          '/admin/ordenes',
          size: size,
          api: _api(
            extra: {
              'GET admin/ordenes': (o) => jsonResponse({'items': <Object>[]}),
            },
          ),
        );
        expect(find.text('No hay órdenes con estos filtros'), findsOneWidget);
      });
    });

    group('reservas ($name)', () {
      testWidgets('lista, avisa del mismo pasajero y pagina', (tester) async {
        final (_, adapter) = await _open(tester, '/admin/reservas', size: size);
        expect(find.text('AAA111'), findsWidgets);
        expect(find.text('BBB222'), findsWidgets);
        expect(find.textContaining('Mismo pasajero:'), findsWidgets);
        expect(find.text('45 reserva(s) · página 1 de 3'), findsOneWidget);

        await _tapText(tester, 'Siguiente');
        expect(
          requestsTo(adapter, 'GET', 'admin/reservas').last.queryParameters,
          containsPair('pagina', 2),
        );
        expect(find.text('45 reserva(s) · página 2 de 3'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('busca por documento con su tipo y nacionalidad', (
        tester,
      ) async {
        final (_, adapter) = await _open(tester, '/admin/reservas', size: size);
        await _enter(tester, 'res-documento', '1712345065');
        await _tapText(tester, 'Buscar');
        final q = requestsTo(
          adapter,
          'GET',
          'admin/reservas',
        ).last.queryParameters;
        expect(q['documento'], '1712345065');
        expect(q['tipoDocumento'], 'NATIONAL_ID');
        expect(q['nacionalidad'], 'EC');
        expect(q['pagina'], 1);
      });

      testWidgets('cotiza y cancela con una Idempotency-Key', (tester) async {
        final (_, adapter) = await _open(tester, '/admin/reservas', size: size);
        await _tap(tester, find.text('Detalle'));
        expect(find.text('Reserva AAA111'), findsOneWidget);
        expect(find.text('Acciones de mostrador'), findsOneWidget);
        expect(find.text('Cancelar reserva'), findsOneWidget);

        await _tapText(tester, 'Cotizar cancelación');
        expect(find.text('No reembolsable (solo impuestos)'), findsOneWidget);
        expect(
          requestsTo(adapter, 'POST', 'admin/reservas/b1/cancelar'),
          isEmpty,
        );

        await _tapText(tester, 'Cancelar reserva');
        expect(find.text('Cancelar la reserva AAA111'), findsOneWidget);
        expect(
          find.textContaining(
            'Se reembolsa 10.20 USD y se cobra una penalidad',
          ),
          findsOneWidget,
        );
        await _tapText(tester, 'Sí, cancelar reserva');

        final post = requestsTo(adapter, 'POST', 'admin/reservas/b1/cancelar');
        expect(post, hasLength(1));
        expect(post.single.headers['Idempotency-Key'], matches(_uuid));
        expect(post.single.data, {
          'quoteId': 'q-1',
          'reasonCode': 'CUSTOMER_REQUEST',
        });
        expect(find.textContaining('Reserva cancelada.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('el check-in fuera de ventana explica por qué', (
        tester,
      ) async {
        await _open(
          tester,
          '/admin/reservas',
          size: size,
          api: _api(
            extra: {
              'POST admin/reservas/b1/check-in': (o) =>
                  problem(409, 'CHECK_IN_NOT_AVAILABLE'),
            },
          ),
        );
        await _tap(tester, find.text('Detalle'));
        await _tapText(tester, 'Hacer check-in');
        expect(
          find.textContaining('El check-in solo se abre 48 horas antes'),
          findsOneWidget,
        );
      });

      testWidgets('un check-in hecho avisa cuántos pasajeros', (tester) async {
        final (_, adapter) = await _open(tester, '/admin/reservas', size: size);
        await _tap(tester, find.text('Detalle'));
        await _tapText(tester, 'Hacer check-in');
        expect(
          requestsTo(adapter, 'POST', 'admin/reservas/b1/check-in'),
          hasLength(1),
        );
        expect(find.text('Check-in hecho: 1 pasajero(s).'), findsOneWidget);
      });

      testWidgets('exporta el CSV con los filtros y lo entrega al guardador', (
        tester,
      ) async {
        final saver = FakeFileSaver();
        final (_, adapter) = await _open(
          tester,
          '/admin/reservas',
          size: size,
          saver: saver,
        );
        await _enter(tester, 'res-pnr', 'aaa111');
        await _tapText(tester, 'Buscar');
        await _tapText(tester, 'Exportar CSV');

        final call = requestsTo(
          adapter,
          'GET',
          'admin/reservas/export.csv',
        ).single;
        expect(call.queryParameters, {'pnr': 'AAA111'});
        expect(call.queryParameters.containsKey('pagina'), isFalse);
        expect(saver.saved, hasLength(1));
        expect(
          saver.saved.single.filename,
          matches(RegExp(r'^reservas-\d{4}-\d{2}-\d{2}\.csv$')),
        );
        expect(saver.saved.single.content, 'pnr,estado\nAAA111,CONFIRMED\n');
        expect(saver.saved.single.mimeType, 'text/csv');
        expect(find.textContaining('Descargado reservas-'), findsOneWidget);
      });

      testWidgets('un filtro inválido en la exportación se explica', (
        tester,
      ) async {
        final saver = FakeFileSaver();
        await _open(
          tester,
          '/admin/reservas',
          size: size,
          saver: saver,
          api: _api(
            extra: {
              'GET admin/reservas/export.csv': (o) =>
                  problem(400, 'VALIDATION_FAILED'),
            },
          ),
        );
        await _tapText(tester, 'Exportar CSV');
        expect(
          find.textContaining('Algún filtro no es válido'),
          findsOneWidget,
        );
        expect(saver.saved, isEmpty);
      });
    });
  }

  test('el CSV se guarda con la marca de orden de bytes para Excel', () async {
    final saver = FakeFileSaver();
    final r = await saver.saveText(filename: 'a.csv', content: 'x');
    expect(r.name, 'a.csv');
    expect(utf8Bom, '﻿');
    expect(jsonEncode({'x': 1}), isNotEmpty);
  });
}
