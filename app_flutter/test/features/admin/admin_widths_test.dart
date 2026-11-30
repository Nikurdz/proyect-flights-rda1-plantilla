import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:ram_alliance_app/core/time/ecuador_time.dart';

import '../../support/app_host.dart';
import '../../support/fakes.dart';
import 'admin_fixtures.dart';
import 'admin_system_fixtures.dart';

ResponseBody _api(RequestOptions o) {
  switch (o.path) {
    case 'admin/dashboard':
      return jsonResponse(dashboardJson());
    case 'admin/ordenes':
      return jsonResponse({
        'items': [ordenJson('ORD-A1')],
        'nextCursor': 'c2',
      });
    case 'admin/reservas':
      return jsonResponse({
        'items': [reservaJson('b1', 'AAA111')],
        'total': 1,
        'pagina': 1,
        'limite': 20,
      });
    case 'admin/vuelos':
      return jsonResponse({
        'items': [vueloJson('f1', 'LA2473', estado: 'DELAYED')],
      });
    case 'admin/aeropuertos':
      return jsonResponse({
        'items': [aeropuertoJson('LOH', 'Loja')],
        'total': 1,
        'pagina': 1,
        'limite': 25,
      });
    case 'localidades':
      return jsonResponse(localidadesJson());
    case 'admin/facturas':
      return jsonResponse(facturasJson());
    case 'admin/facturacion-booking':
      return jsonResponse(conciliacionJson());
    case 'admin/facturacion-booking/resumen':
      return jsonResponse(conciliacionResumenJson(truncado: true));
    case 'admin/usuarios':
      return jsonResponse(usuariosJson());
    case 'admin/webhooks/suscripciones':
      return jsonResponse(suscripcionesJson());
    case 'admin/webhooks/entregas':
      return jsonResponse(entregasJson());
    case 'admin/trazabilidad':
      return jsonResponse(trazaJson());
    case 'admin/observabilidad/resumen':
      return jsonResponse(obsResumenJson(capturaPendiente: 2));
    case 'admin/observabilidad/runtime':
      return jsonResponse(obsRuntimeJson());
  }
  return jsonResponse({}, status: 404);
}

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  // Móvil pequeño, móvil grande, tableta en vertical y los dos de escritorio:
  // ninguna página del back office desborda en ningún ancho.
  const sizes = [
    Size(320, 640),
    Size(412, 900),
    Size(600, 900),
    Size(800, 900),
    Size(1024, 900),
    Size(1440, 900),
  ];
  const routes = [
    '/admin/dashboard',
    '/admin/ordenes',
    '/admin/reservas',
    '/admin/vuelos',
    '/admin/aeropuertos',
    '/admin/facturacion',
    '/admin/facturacion-booking',
    '/admin/usuarios',
    '/admin/webhooks?estado=DEAD',
    '/admin/auditoria',
    '/admin/observabilidad',
  ];

  for (final size in sizes) {
    testWidgets('sin desbordes a ${size.width.toInt()} px', (tester) async {
      for (final route in routes) {
        await pumpApp(
          tester,
          api: _api,
          token: adminToken(),
          location: route,
          size: size,
        );
        expect(tester.takeException(), isNull, reason: '$route a $size');
      }
    });
  }
}
