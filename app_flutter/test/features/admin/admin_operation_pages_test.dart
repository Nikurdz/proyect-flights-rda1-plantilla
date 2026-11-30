import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/checkout/presentation/seat_map.dart';
import 'package:ram_alliance_app/features/search/presentation/airport_picker.dart';

import '../../support/app_host.dart';
import '../../support/fakes.dart';
import '../../support/pump_host.dart';
import 'admin_fixtures.dart';

typedef _Handler = ResponseBody Function(RequestOptions o);

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

_Handler _api({Map<String, _Handler> extra = const {}}) => (o) {
  final custom = extra['${o.method} ${o.path}'];
  if (custom != null) return custom(o);
  switch ('${o.method} ${o.path}') {
    case 'GET admin/vuelos':
      return jsonResponse({
        'items': [
          vueloJson('f1', 'LA2473', reservados: 2, libres: 3),
          vueloJson('f2', 'AV412', estado: 'DELAYED'),
        ],
      });
    case 'GET admin/vuelos/f1/asientos':
      return jsonResponse(asientosJson('f1'));
    case 'POST admin/vuelos':
      return jsonResponse(vueloJson('f9', 'LA900'), status: 201);
    case 'PATCH admin/vuelos/f1':
      return jsonResponse(vueloJson('f1', 'LA2473'));
    case 'DELETE admin/vuelos/f2':
      return jsonResponse({}, status: 204);
    case 'POST admin/vuelos/f1/cancelar':
      return jsonResponse({'reservasAfectadas': 2, 'estado': 'CANCELLED'});
    case 'POST admin/vuelos/f1/reprogramar':
      return jsonResponse({'reservasAfectadas': 2, 'estado': 'SCHEDULED'});
    case 'PATCH admin/vuelos/f1/estado':
      return jsonResponse({
        'previousStatus': 'SCHEDULED',
        'affectedBookings': 2,
      });
    case 'GET localidades':
      return jsonResponse(localidadesJson());
    case 'GET admin/aeropuertos':
      return jsonResponse({
        'items': [
          aeropuertoJson('LOH', 'Loja'),
          aeropuertoJson('UIO', 'Quito'),
        ],
        'total': 49,
        'pagina': (o.queryParameters['pagina'] as int?) ?? 1,
        'limite': 25,
      });
    case 'POST admin/aeropuertos':
      return jsonResponse(aeropuertoJson('LOH', 'Loja'), status: 201);
  }
  return jsonResponse({}, status: 404);
};

Future<(ProviderContainer, FakeAdapter)> _open(
  WidgetTester tester,
  String location, {
  Size size = wideSize,
  _Handler? api,
}) => pumpApp(
  tester,
  api: api ?? _api(),
  token: adminToken(),
  location: location,
  size: size,
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String label) =>
    _tap(tester, find.text(label));

Future<void> _enter(WidgetTester tester, String key, String text) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.enterText(finder, text);
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Finder _timeField() => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.hintText == 'HH:MM',
);

/// Elige un aeropuerto en el selector con ese rótulo.
Future<void> _pickAirport(
  WidgetTester tester,
  String label,
  String query,
  String option,
) async {
  // El diálogo se abre encima de la página, que también tiene selectores.
  final picker = find
      .ancestor(of: find.text(label).last, matching: find.byType(AirportPicker))
      .first;
  final field = find.descendant(of: picker, matching: find.byType(TextField));
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, query);
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining(option).first);
  await tester.pumpAndSettle();
}

Future<void> _openMenu(WidgetTester tester, String code, String item) async {
  final menu = find.byTooltip('Acciones del vuelo $code');
  await tester.ensureVisible(menu.first);
  await tester.pumpAndSettle();
  await tester.tap(menu.first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  for (final (name, size) in [('ancho', wideSize), ('compacto', compactSize)]) {
    group('vuelos ($name)', () {
      testWidgets('lista los vuelos con su estado y avisa los pocos libres', (
        tester,
      ) async {
        await _open(tester, '/admin/vuelos', size: size);
        expect(find.text('LA2473'), findsOneWidget);
        expect(find.text('AV412'), findsOneWidget);
        expect(find.textContaining('Retrasado · est.'), findsOneWidget);
        expect(find.textContaining('puerta B12'), findsOneWidget);
        expect(find.text('3 / 96'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('el código abre la cabina con los asientos reservados', (
        tester,
      ) async {
        final (_, adapter) = await _open(tester, '/admin/vuelos', size: size);
        await _tapText(tester, 'LA2473');
        expect(
          requestsTo(adapter, 'GET', 'admin/vuelos/f1/asientos'),
          hasLength(1),
        );
        expect(find.byType(SeatMap), findsOneWidget);
        expect(find.text('Reservados'), findsOneWidget);
        expect(find.text('BMV9XB'), findsOneWidget);
        expect(find.text('ORD-888E4T58TB'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('editar envía solo los cuatro campos editables', (
        tester,
      ) async {
        final (_, adapter) = await _open(tester, '/admin/vuelos', size: size);
        await _openMenu(tester, 'LA2473', 'Editar');
        expect(find.text('Editar vuelo LA2473'), findsOneWidget);
        await _enter(tester, 'edit-price', '80,5');
        await _tapText(tester, 'Guardar cambios');
        final patch = requestsTo(adapter, 'PATCH', 'admin/vuelos/f1').single;
        expect(patch.data, {
          'aerolinea': 'LATAM Airlines',
          'precioBaseUsd': 80.5,
          'duracionMinutos': 60,
          'capacidadTotal': 96,
        });
        expect(find.text('Vuelo LA2473 actualizado.'), findsOneWidget);
      });

      testWidgets('editar muestra el motivo si la capacidad no cabe', (
        tester,
      ) async {
        await _open(
          tester,
          '/admin/vuelos',
          size: size,
          api: _api(
            extra: {'PATCH admin/vuelos/f1': (o) => problem(409, 'CONFLICT')},
          ),
        );
        await _openMenu(tester, 'LA2473', 'Editar');
        await _tapText(tester, 'Guardar cambios');
        expect(
          find.textContaining('la capacidad no puede ser menor'),
          findsOneWidget,
        );
        expect(find.text('Editar vuelo LA2473'), findsOneWidget);
      });

      testWidgets('la validación de editar bloquea el envío', (tester) async {
        final (_, adapter) = await _open(tester, '/admin/vuelos', size: size);
        await _openMenu(tester, 'LA2473', 'Editar');
        await _enter(tester, 'edit-capacity', '401');
        await _tapText(tester, 'Guardar cambios');
        expect(
          find.text('La capacidad debe estar entre 1 y 400 asientos.'),
          findsOneWidget,
        );
        expect(requestsTo(adapter, 'PATCH', 'admin/vuelos/f1'), isEmpty);
      });

      testWidgets('eliminar un vuelo con reservas ofrece cancelarlo', (
        tester,
      ) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/vuelos',
          size: size,
          api: _api(
            extra: {
              'DELETE admin/vuelos/f2': (o) => problem(409, 'FLIGHT_IN_USE'),
              'POST admin/vuelos/f2/cancelar': (o) =>
                  jsonResponse({'reservasAfectadas': 0}),
            },
          ),
        );
        await _openMenu(tester, 'AV412', 'Eliminar');
        expect(find.text('Eliminar vuelo AV412'), findsOneWidget);
        await _tapText(tester, 'Eliminar vuelo');
        expect(
          find.textContaining('Usa «Cancelar vuelo»: lo cierra a la venta'),
          findsOneWidget,
        );
        await _tapText(tester, 'Cancelar vuelo en su lugar');
        expect(find.text('Cancelar vuelo AV412'), findsOneWidget);
        await _tapText(tester, 'Cancelar vuelo');
        expect(
          requestsTo(adapter, 'POST', 'admin/vuelos/f2/cancelar'),
          hasLength(1),
        );
        expect(find.textContaining('Vuelo AV412 cancelado.'), findsOneWidget);
      });

      testWidgets('eliminar un vuelo sin uso lo borra', (tester) async {
        final (_, adapter) = await _open(tester, '/admin/vuelos', size: size);
        await _openMenu(tester, 'AV412', 'Eliminar');
        await _tapText(tester, 'Eliminar vuelo');
        expect(requestsTo(adapter, 'DELETE', 'admin/vuelos/f2'), hasLength(1));
        expect(find.text('Vuelo AV412 eliminado.'), findsOneWidget);
      });

      testWidgets('cancelar un vuelo envía el motivo', (tester) async {
        final (_, adapter) = await _open(tester, '/admin/vuelos', size: size);
        await _openMenu(tester, 'LA2473', 'Cancelar vuelo');
        await tester.enterText(find.byType(TextField).last, 'Mantenimiento');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancelar vuelo').last);
        await tester.pumpAndSettle();
        final post = requestsTo(
          adapter,
          'POST',
          'admin/vuelos/f1/cancelar',
        ).single;
        expect(post.data, {'motivo': 'Mantenimiento'});
        expect(
          find.text('Vuelo LA2473 cancelado. Reservas afectadas: 2.'),
          findsOneWidget,
        );
      });

      testWidgets('reprogramar pide confirmar con la hora de Ecuador', (
        tester,
      ) async {
        final (_, adapter) = await _open(tester, '/admin/vuelos', size: size);
        await _openMenu(tester, 'LA2473', 'Reprogramar');
        expect(find.text('Reprogramar vuelo LA2473'), findsOneWidget);
        // Fecha futura lejana, hora 08:30 de Ecuador.
        await _enter(tester, 'reschedule-salida', '15122031');
        await tester.enterText(
          find.byKey(const ValueKey('reschedule-salida-hora')),
          '0830',
        );
        await tester.pumpAndSettle();
        await _tapText(tester, 'Continuar');
        expect(find.text('¿Reprogramar el vuelo LA2473?'), findsOneWidget);
        expect(
          requestsTo(adapter, 'POST', 'admin/vuelos/f1/reprogramar'),
          isEmpty,
        );
        await _tapText(tester, 'Reprogramar vuelo');
        final post = requestsTo(
          adapter,
          'POST',
          'admin/vuelos/f1/reprogramar',
        ).single;
        expect((post.data as Map)['nuevaSalida'], '2031-12-15T13:30:00.000Z');
        expect(
          find.textContaining('Reservas actualizadas: 2.'),
          findsOneWidget,
        );
      });

      testWidgets('cambiar el estado a retrasado exige la salida estimada', (
        tester,
      ) async {
        final (_, adapter) = await _open(tester, '/admin/vuelos', size: size);
        await _openMenu(tester, 'LA2473', 'Cambiar estado');
        await _tapText(tester, 'Guardar estado');
        expect(find.text('Elige el estado.'), findsOneWidget);
        expect(requestsTo(adapter, 'PATCH', 'admin/vuelos/f1/estado'), isEmpty);

        await _tapText(tester, 'Elige un estado');
        await tester.tap(find.text('Embarcando').last);
        await tester.pumpAndSettle();
        await _enter(tester, 'status-estimated-hora', '0915');
        await _tapText(tester, 'Guardar estado');
        final patch = requestsTo(
          adapter,
          'PATCH',
          'admin/vuelos/f1/estado',
        ).single;
        expect((patch.data as Map)['status'], 'BOARDING');
        expect(find.textContaining('Programado → Embarcando'), findsOneWidget);
      });

      testWidgets('crear un vuelo: errores, sugerencias y envío', (
        tester,
      ) async {
        final (_, adapter) = await _open(tester, '/admin/vuelos', size: size);
        await _tapText(tester, 'Nuevo vuelo');
        expect(find.text('Nuevo vuelo'), findsWidgets);

        // Vacío: se explica cada campo y no se envía nada.
        await _tapText(tester, 'Crear vuelo');
        expect(
          find.text(
            'Usa 2 letras o dígitos y de 1 a 4 números, por ejemplo LA900.',
          ),
          findsOneWidget,
        );
        expect(find.text('Elige el aeropuerto de origen.'), findsOneWidget);
        expect(requestsTo(adapter, 'POST', 'admin/vuelos'), isEmpty);

        await _enter(tester, 'flight-code', 'la900');
        await _enter(tester, 'flight-airline', 'LATAM Airlines');
        await _pickAirport(tester, 'Origen', 'Quito', 'Quito, Ecuador');
        await _pickAirport(
          tester,
          'Destino',
          'Guayaquil',
          'Guayaquil, Ecuador',
        );

        // Sugerencias por distancia: solo rellenan al pulsar «Usar».
        expect(find.textContaining('Sugerido: 50 min'), findsOneWidget);
        expect(find.textContaining('Sugerido: 55.00 USD'), findsOneWidget);
        await _tap(tester, find.text('Usar').first);
        await _tap(tester, find.text('Usar').first);
        expect(find.textContaining('Sugerido:'), findsNothing);

        await _enter(tester, 'flight-salida', '15122031');
        await tester.enterText(_timeField().first, '0830');
        await tester.pumpAndSettle();
        await _tapText(tester, 'Crear vuelo');

        final post = requestsTo(adapter, 'POST', 'admin/vuelos').single;
        expect(post.headers['Idempotency-Key'], matches(_uuid));
        final body = post.data as Map;
        expect(body['codigoVuelo'], 'LA900');
        expect(body['origen'], 'UIO');
        expect(body['destino'], 'GYE');
        expect(body['salida'], '2031-12-15T13:30:00.000Z');
        expect(body['precioBaseUsd'], 55);
        expect(body['capacidad'], 180);
        expect(body['duracionMinutos'], isA<int>());
        expect(find.text('Vuelo LA900 creado.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });

    group('aeropuertos ($name)', () {
      testWidgets('lista, busca con espera y pagina', (tester) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/aeropuertos',
          size: size,
        );
        expect(find.text('LOH'), findsOneWidget);
        expect(find.text('49 aeropuerto(s) · página 1 de 2'), findsOneWidget);

        await tester.enterText(find.byKey(const ValueKey('airports-q')), 'loj');
        await tester.pump(const Duration(milliseconds: 100));
        // Aún no se pide: sigue escribiendo.
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/aeropuertos',
          ).where((r) => r.queryParameters.containsKey('q')),
          isEmpty,
        );
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/aeropuertos',
          ).last.queryParameters['q'],
          'loj',
        );

        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await _tapText(tester, 'Siguiente');
        expect(
          requestsTo(
            adapter,
            'GET',
            'admin/aeropuertos',
          ).last.queryParameters['pagina'],
          2,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('crear pide revisar y envía confirmar: true', (tester) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/aeropuertos',
          size: size,
        );
        await _tapText(tester, 'Nuevo aeropuerto');
        await _enter(tester, 'airport-iata', 'loh');
        await _enter(tester, 'airport-ciudad', 'Loja');
        await _enter(tester, 'airport-nombre', 'Camilo Ponce Enríquez');
        await _tapText(tester, 'Revisar y continuar');

        expect(find.text('Confirmar nuevo aeropuerto'), findsOneWidget);
        expect(
          find.textContaining('no se podrá borrar ni editar'),
          findsOneWidget,
        );
        expect(requestsTo(adapter, 'POST', 'admin/aeropuertos'), isEmpty);

        await _tapText(tester, 'Crear aeropuerto');
        final post = requestsTo(adapter, 'POST', 'admin/aeropuertos').single;
        expect(post.data, {
          'iata': 'LOH',
          'ciudad': 'Loja',
          'nombre': 'Camilo Ponce Enríquez',
          'pais': 'EC',
          'paisNombre': 'Ecuador',
          'zonaHoraria': 'America/Guayaquil',
          'confirmar': true,
        });
        expect(find.textContaining('Aeropuerto LOH creado.'), findsOneWidget);
      });

      testWidgets('un IATA o una zona inválidos se explican sin enviar', (
        tester,
      ) async {
        final (_, adapter) = await _open(
          tester,
          '/admin/aeropuertos',
          size: size,
        );
        await _tapText(tester, 'Nuevo aeropuerto');
        await _enter(tester, 'airport-iata', 'LO');
        await _enter(tester, 'airport-ciudad', 'Loja');
        await _enter(tester, 'airport-nombre', 'Camilo');
        await _enter(tester, 'airport-zona', 'Mi/Zona');
        await _tapText(tester, 'Revisar y continuar');
        expect(
          find.text(
            'El código IATA son exactamente 3 letras, por ejemplo LOH.',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'No es una zona IANA válida, por ejemplo America/Guayaquil.',
          ),
          findsOneWidget,
        );
        expect(find.text('Confirmar nuevo aeropuerto'), findsNothing);
        expect(requestsTo(adapter, 'POST', 'admin/aeropuertos'), isEmpty);
      });

      testWidgets('un código repetido (409) se avisa y deja volver', (
        tester,
      ) async {
        await _open(
          tester,
          '/admin/aeropuertos',
          size: size,
          api: _api(
            extra: {'POST admin/aeropuertos': (o) => problem(409, 'CONFLICT')},
          ),
        );
        await _tapText(tester, 'Nuevo aeropuerto');
        await _enter(tester, 'airport-iata', 'UIO');
        await _enter(tester, 'airport-ciudad', 'Quito');
        await _enter(tester, 'airport-nombre', 'Mariscal Sucre');
        await _tapText(tester, 'Revisar y continuar');
        await _tapText(tester, 'Crear aeropuerto');
        expect(
          find.text('Ya existe un aeropuerto con ese código.'),
          findsOneWidget,
        );
        await _tapText(tester, 'Volver');
        expect(find.text('Nuevo aeropuerto'), findsWidgets);
      });
    });
  }
}
