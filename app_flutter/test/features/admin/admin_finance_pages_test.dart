import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/files/save_file.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';

import '../../support/app_host.dart';
import '../../support/fakes.dart';
import '../../support/pump_host.dart';
import 'admin_fixtures.dart';
import 'admin_system_fixtures.dart';

typedef _Handler = ResponseBody Function(RequestOptions o);

/// La API de finanzas con datos de prueba; [extra] reemplaza una ruta
/// (`"GET admin/facturas"`).
_Handler _api({Map<String, _Handler> extra = const {}}) => (o) {
  final custom = extra['${o.method} ${o.path}'];
  if (custom != null) return custom(o);
  switch ('${o.method} ${o.path}') {
    case 'GET admin/facturas':
      return jsonResponse(facturasJson());
    case 'GET admin/facturas/FAC-TVNH7WDX2L':
      return jsonResponse(facturaJson('FAC-TVNH7WDX2L', detalles: true));
    case 'GET admin/facturacion-booking':
      return jsonResponse(
        conciliacionJson(pagina: (o.queryParameters['pagina'] as int?) ?? 1),
      );
    case 'GET admin/facturacion-booking/resumen':
      return jsonResponse(conciliacionResumenJson());
    case 'GET admin/facturacion-booking/export.csv':
      return jsonResponse('pnr,total\nAAA111,78.20\n', contentType: 'text/csv');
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

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  for (final (name, size) in [('ancho', wideSize), ('compacto', compactSize)]) {
    group('facturas ($name)', () {
      testWidgets('lista, total emitido, estado y origen', (tester) async {
        await _open(tester, '/admin/facturacion', size: size);
        expect(find.text('FAC-TVNH7WDX2L'), findsOneWidget);
        expect(find.text('FAC-JVB4MJXC7C'), findsOneWidget);
        expect(find.text('Total emitido'), findsOneWidget);
        expect(find.text(r'$78.20'), findsWidgets);
        expect(find.text('Emitida'), findsWidgets);
        expect(find.text('Anulada'), findsWidgets);
        expect(find.textContaining('Experiencia'), findsWidgets);
        expect(
          find.textContaining('Se muestran las 50 más recientes'),
          findsOne,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('el filtro de estado pide solo esas facturas', (
        tester,
      ) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/facturacion',
          size: size,
        );
        expect(
          requestsTo(adapter, 'GET', 'admin/facturas').first.queryParameters,
          {'limite': 50},
        );
        await _tap(tester, find.byType(DropdownButton<String>).first);
        await _tap(tester, find.text('Anulada').last);
        expect(
          requestsTo(adapter, 'GET', 'admin/facturas').last.queryParameters,
          {'estado': 'ANULADA', 'limite': 50},
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('el detalle muestra líneas, IVA y totales', (tester) async {
        await _open(tester, '/admin/facturacion', size: size);
        await _tapText(tester, 'FAC-TVNH7WDX2L');
        expect(find.text('Factura FAC-TVNH7WDX2L'), findsOneWidget);
        expect(find.text('Vuelo LA2500 UIO-GYE · adulto'), findsOneWidget);
        expect(find.text('Maleta extra'), findsOneWidget);
        expect(find.text('Tarifa'), findsOneWidget);
        expect(find.text('Equipaje'), findsOneWidget);
        expect(find.text('Subtotal'), findsWidgets);
        expect(find.text('Total'), findsWidgets);
        expect(find.text(r'$23.00'), findsWidgets);
        expect(find.textContaining('1013ca54-42af'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _tap(tester, find.byTooltip('Cerrar'));
        expect(find.text('Factura FAC-TVNH7WDX2L'), findsNothing);
      });

      testWidgets('un error se explica y deja reintentar', (tester) async {
        await _open(
          tester,
          '/admin/facturacion',
          size: size,
          api: _api(
            extra: {'GET admin/facturas': (o) => problem(500, 'INTERNAL')},
          ),
        );
        expect(find.text('Reintentar'), findsOneWidget);
      });

      testWidgets('sin facturas explica qué hacer', (tester) async {
        await _open(
          tester,
          '/admin/facturacion',
          size: size,
          api: _api(
            extra: {
              'GET admin/facturas': (o) => jsonResponse({
                'items': <Object>[],
                'totalEmitido': {'moneda': 'USD', 'monto': '0.00'},
              }),
            },
          ),
        );
        expect(find.text('No hay facturas con estos filtros'), findsOneWidget);
      });
    });

    group('conciliación de Booking ($name)', () {
      testWidgets('totales, alerta de IVA y nota de crédito', (tester) async {
        await _open(tester, '/admin/facturacion-booking', size: size);
        expect(
          find.textContaining('no es un documento fiscal'),
          findsOneWidget,
        );
        for (final label in [
          'Ventas',
          'Base',
          'IVA',
          'Total cobrado',
          'Reembolsos',
          'Penalidades',
          'Equipaje + cambios de fecha',
          'Neto',
          'Alertas de IVA',
        ]) {
          expect(find.text(label), findsWidgets, reason: label);
        }
        // 1.50 + 0.25 de equipaje y cambios de fecha.
        expect(find.text(r'$1.75'), findsOneWidget);
        expect(find.text('IVA no cuadra'), findsOneWidget);
        expect(
          find.textContaining('Nuestro IVA 9.00 · 15 % de la base 10.20'),
          findsOneWidget,
        );
        expect(find.text('NC-BBB222'), findsOneWidget);
        expect(find.textContaining('Penalidad 68.00'), findsOneWidget);
        expect(find.text('Resumen por día de Ecuador'), findsWidgets);
        expect(find.text('40 venta(s) · página 1 de 2'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('arranca con el mes de Ecuador y pagina', (tester) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/facturacion-booking',
          size: size,
        );
        final today = todayEcuador();
        final first = requestsTo(
          adapter,
          'GET',
          'admin/facturacion-booking',
        ).first.queryParameters;
        expect(first['desde'], '${today.substring(0, 7)}-01');
        expect(first['hasta'], today);
        expect(first['pagina'], 1);
        expect(first['limite'], 25);
        await _tapText(tester, 'Siguiente');
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/facturacion-booking',
          ).last.queryParameters['pagina'],
          2,
        );
        expect(find.text('40 venta(s) · página 2 de 2'), findsOneWidget);
      });

      testWidgets('buscar por socio y solo con IVA descuadrado', (
        tester,
      ) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/facturacion-booking',
          size: size,
        );
        await tester.enterText(
          find.byKey(const ValueKey('conc-socio')),
          'booking',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await _tap(tester, find.byKey(const ValueKey('conc-solo-alertas')));
        await _tapText(tester, 'Buscar');
        final q = requestsTo(
          adapter,
          'GET',
          'admin/facturacion-booking/resumen',
        ).last.queryParameters;
        expect(q['partnerId'], 'booking');
        expect(q['soloAlertas'], 'true');
        expect(q.containsKey('pagina'), isFalse);
        expect(find.text('2 activos'), findsOneWidget);
        await _tapText(tester, 'Limpiar');
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/facturacion-booking',
          ).last.queryParameters.containsKey('partnerId'),
          isFalse,
        );
      });

      testWidgets('exporta el CSV con los filtros aplicados', (tester) async {
        final saver = FakeFileSaver();
        final (_, adapter) = await _open(
          tester,
          '/admin/facturacion-booking',
          size: size,
          saver: saver,
        );
        await _tapText(tester, 'Exportar CSV');
        final call = requestsTo(
          adapter,
          'GET',
          'admin/facturacion-booking/export.csv',
        ).single;
        expect(call.queryParameters.containsKey('pagina'), isFalse);
        expect(call.queryParameters['desde'], isNotNull);
        expect(saver.saved, hasLength(1));
        expect(
          saver.saved.single.filename,
          matches(RegExp(r'^facturacion-booking-\d{4}-\d{2}-\d{2}\.csv$')),
        );
        expect(saver.saved.single.content, 'pnr,total\nAAA111,78.20\n');
        expect(
          find.textContaining('Descargado facturacion-booking-'),
          findsOne,
        );
      });

      testWidgets('un filtro inválido en el CSV se explica', (tester) async {
        final saver = FakeFileSaver();
        await _open(
          tester,
          '/admin/facturacion-booking',
          size: size,
          saver: saver,
          api: _api(
            extra: {
              'GET admin/facturacion-booking/export.csv': (o) =>
                  problem(400, 'VALIDATION_FAILED'),
            },
          ),
        );
        await _tapText(tester, 'Exportar CSV');
        expect(find.textContaining('Algún filtro no es válido'), findsOne);
        expect(saver.saved, isEmpty);
      });

      testWidgets('avisa si el resumen se truncó', (tester) async {
        await _open(
          tester,
          '/admin/facturacion-booking',
          size: size,
          api: _api(
            extra: {
              'GET admin/facturacion-booking/resumen': (o) =>
                  jsonResponse(conciliacionResumenJson(truncado: true)),
            },
          ),
        );
        expect(
          find.textContaining('primeras 5000 ventas del periodo'),
          findsOneWidget,
        );
      });

      testWidgets('sin ventas explica qué hacer', (tester) async {
        await _open(
          tester,
          '/admin/facturacion-booking',
          size: size,
          api: _api(
            extra: {
              'GET admin/facturacion-booking': (o) => jsonResponse({
                'items': <Object>[],
                'total': 0,
                'pagina': 1,
                'limite': 25,
              }),
            },
          ),
        );
        expect(
          find.text('No hay ventas de Booking con estos filtros'),
          findsOneWidget,
        );
      });
    });
  }

  testWidgets('el CSV de un fallo de red no se guarda', (tester) async {
    final saver = FakeFileSaver();
    await _open(
      tester,
      '/admin/facturacion-booking',
      saver: saver,
      api: _api(
        extra: {
          'GET admin/facturacion-booking/export.csv': (o) =>
              problem(500, 'INTERNAL'),
        },
      ),
    );
    await _tapText(tester, 'Exportar CSV');
    expect(saver.saved, isEmpty);
    expect(find.byType(RamButton), findsWidgets);
  });
}
