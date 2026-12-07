import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';

import '../../support/app_host.dart';
import '../../support/fakes.dart';
import '../../support/pump_host.dart';

Map<String, Object?> _exp(
  String id, {
  bool gratis = true,
  String nombre = 'Tour Centro Histórico',
}) => {
  'id': id,
  'proveedor': 'Atracciones Quito',
  'tipo': 'TOUR',
  'nombre': nombre,
  'descripcion': 'Recorrido guiado por el centro histórico de Quito.',
  'duracion': '3 horas',
  'precio': {'moneda': 'USD', 'monto': '19.99'},
  'imagenUrl': null,
  'cancelacionGratis': gratis,
  'categorias': ['Cultura'],
};

Map<String, Object?> _reserva(
  String id, {
  String estado = 'CONFIRMADA',
  bool gratis = true,
}) => {
  'id': id,
  'estado': estado,
  'experiencia': {
    'id': 'exp-1',
    'nombre': 'Tour Centro Histórico',
    'proveedor': 'Atracciones Quito',
  },
  'fecha': '2099-01-15',
  'hora': '10:30',
  'cantidad': 2,
  'total': {'moneda': 'USD', 'monto': '39.98'},
  'referenciaProveedor': 'ATQ-778',
  'factura': '001-001-000000123',
  'motivo': null,
  'cancelacionGratis': gratis,
  'creadaEn': '2026-11-30T14:38:31.036Z',
};

const Map<String, Object> _mercado = {
  'codigo': 'ec',
  'pais': 'EC',
  'nombre': 'Ecuador',
  'identificacionesFiscales': [
    {'tipo': 'CEDULA', 'etiqueta': 'Cédula (10 dígitos)', 'patron': r'\d{10}'},
    {'tipo': 'RUC', 'etiqueta': 'RUC (13 dígitos)', 'patron': r'\d{13}'},
  ],
};

Finder _field(String key) => find.byKey(ValueKey(key));

Future<void> _type(WidgetTester tester, String key, String text) async {
  final finder = _field(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.enterText(finder, text);
  await tester.pump();
}

Future<void> _tapButton(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(TextButton, label).last;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  group('catálogo', () {
    testWidgets('sin proveedores sincronizados muestra el estado vacío', (
      tester,
    ) async {
      final (_, adapter) = await pumpApp(
        tester,
        api: (o) => o.path == 'experiencias'
            ? jsonResponse({'items': <Object>[], 'total': 0})
            : jsonResponse({}, status: 404),
        location: '/experiencias',
      );
      expect(find.text('Aún no hay experiencias disponibles'), findsOneWidget);
      expect(
        find.text(
          'Vuelve pronto: nuestros socios están preparando su catálogo.',
        ),
        findsOneWidget,
      );
      final call = callsTo(adapter, 'GET', 'experiencias').single;
      expect(call.queryParameters, {'limite': 12, 'desde': 0});
    });

    testWidgets('busca con espera y pagina de 12 en 12', (tester) async {
      final (_, adapter) = await pumpApp(
        tester,
        api: (o) {
          if (o.path != 'experiencias') return jsonResponse({}, status: 404);
          if (o.queryParameters['q'] == 'zzz') {
            return jsonResponse({'items': <Object>[], 'total': 0});
          }
          final desde = o.queryParameters['desde'] as int;
          return jsonResponse({
            'items': [
              _exp('exp-${desde + 1}', nombre: 'Tour ${desde + 1}'),
              _exp('exp-${desde + 2}', nombre: 'Tour ${desde + 2}'),
            ],
            'total': 25,
          });
        },
        location: '/experiencias',
      );
      expect(find.text('Tour 1'), findsOneWidget);
      expect(find.text('Cancelación gratuita'), findsNWidgets(2));
      expect(find.text('Mostrando 1 a 12 de 25 experiencias'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Anterior'))
            .onPressed,
        isNull,
      );

      await _tapButton(tester, 'Siguiente');
      expect(find.text('Tour 13'), findsOneWidget);
      expect(find.text('Mostrando 13 a 24 de 25 experiencias'), findsOneWidget);
      expect(
        callsTo(adapter, 'GET', 'experiencias').last.queryParameters['desde'],
        12,
      );

      // Escribir busca solo tras 350 ms y vuelve a la primera página.
      await tester.enterText(_field('exp-search'), 'zzz');
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        callsTo(adapter, 'GET', 'experiencias').last.queryParameters['q'],
        isNull,
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      final last = callsTo(adapter, 'GET', 'experiencias').last;
      expect(last.queryParameters['q'], 'zzz');
      expect(last.queryParameters['desde'], 0);
      expect(
        find.text('No encontramos experiencias con esa búsqueda'),
        findsOneWidget,
      );
      expect(find.text('Prueba con otra palabra.'), findsOneWidget);
    });

    testWidgets('un fallo se muestra con «Reintentar»', (tester) async {
      var calls = 0;
      await pumpApp(
        tester,
        api: (o) {
          if (o.path != 'experiencias') return jsonResponse({}, status: 404);
          calls++;
          return calls == 1
              ? problem(500, 'INTERNAL_ERROR')
              : jsonResponse({
                  'items': [_exp('exp-1')],
                  'total': 1,
                });
        },
        location: '/experiencias',
      );
      expect(find.text('Reintentar'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Tour Centro Histórico'), findsOneWidget);
      expect(find.text('Mostrando 1 a 1 de 1 experiencia'), findsOneWidget);
    });

    testWidgets('una tarjeta lleva al detalle', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        api: (o) => o.path == 'experiencias'
            ? jsonResponse({
                'items': [_exp('exp-1')],
                'total': 1,
              })
            : jsonResponse(_exp('exp-1')),
        location: '/experiencias',
      );
      await _tapButton(tester, 'Ver y reservar');
      expect(currentLocation(container), '/experiencias/exp-1');
      expect(find.text('Volver a experiencias'), findsOneWidget);
    });
  });

  group('reserva', () {
    ResponseBody api(
      RequestOptions o, {
      ResponseBody Function(RequestOptions)? reservar,
    }) {
      if (o.path == 'experiencias/exp-1') return jsonResponse(_exp('exp-1'));
      if (o.path == 'mercados/ec') return jsonResponse(_mercado);
      if (o.path == 'auth/invitado') {
        return jsonResponse({
          'accessToken': makeJwt(kind: 'guest', sub: 'guest:1'),
          'tokenType': 'Bearer',
          'expiresIn': 3600,
        });
      }
      if (o.path == 'experiencias/exp-1/reservas') {
        return reservar?.call(o) ?? jsonResponse(_reserva('r-1'), status: 201);
      }
      return jsonResponse({}, status: 404);
    }

    Future<void> fillAndPay(WidgetTester tester) async {
      await _type(tester, 'res-fecha', '15/01/2099');
      await _type(tester, 'res-hora', '10:30');
      await _type(tester, 'res-cantidad', '2');
      await _type(tester, 'res-nombre', 'Ana Paz');
      await _type(tester, 'res-correo', 'ana@example.com');
      await _type(tester, 'res-numero', '1712345678');
      await _type(tester, 'res-razon', 'Ana Paz');
      await _type(tester, 'res-direccion', 'Av. Amazonas 123');
      await _type(tester, 'card-number', '4111111111111111');
      await _type(tester, 'card-holder', 'Ana Paz');
      await _type(tester, 'card-expiry', '1230');
      await _type(tester, 'card-cvv', '123');
      await _tapButton(tester, 'Pagar y reservar');
    }

    testWidgets('muestra la experiencia, el total estimado y pide lo que '
        'falta', (tester) async {
      final (_, adapter) = await pumpApp(
        tester,
        api: api,
        location: '/experiencias/exp-1',
      );
      expect(find.text('Tour Centro Histórico'), findsOneWidget);
      expect(find.text('Ofrece Atracciones Quito'), findsOneWidget);
      expect(find.text(r'$39.98'), findsNothing);
      await _type(tester, 'res-cantidad', '3');
      expect(find.text(r'$59.97'), findsOneWidget);

      await _tapButton(tester, 'Pagar y reservar');
      expect(find.text('Elige la fecha de la experiencia.'), findsOneWidget);
      expect(find.text('Ingresa tu nombre completo.'), findsOneWidget);
      expect(find.text('Ingresa el nombre o razón social.'), findsOneWidget);
      expect(callsTo(adapter, 'POST', 'experiencias/exp-1/reservas'), isEmpty);
    });

    testWidgets('el número fiscal debe cuadrar con el patrón del mercado', (
      tester,
    ) async {
      final (_, adapter) = await pumpApp(
        tester,
        api: api,
        location: '/experiencias/exp-1',
      );
      await _type(tester, 'res-fecha', '15/01/2099');
      await _type(tester, 'res-nombre', 'Ana Paz');
      await _type(tester, 'res-correo', 'ana@example.com');
      await _type(tester, 'res-numero', '12345');
      await _type(tester, 'res-razon', 'Ana Paz');
      await _type(tester, 'res-direccion', 'Av. Amazonas 123');
      await _type(tester, 'card-number', '4111111111111111');
      await _type(tester, 'card-holder', 'Ana Paz');
      await _type(tester, 'card-expiry', '1230');
      await _type(tester, 'card-cvv', '123');
      await _tapButton(tester, 'Pagar y reservar');
      expect(
        find.text(
          'El número no corresponde al tipo de identificación elegido.',
        ),
        findsOneWidget,
      );
      expect(callsTo(adapter, 'POST', 'experiencias/exp-1/reservas'), isEmpty);
    });

    testWidgets('paga con un invitado, envía la Idempotency-Key y solo el '
        'token de la tarjeta', (tester) async {
      final (container, adapter) = await pumpApp(
        tester,
        api: api,
        location: '/experiencias/exp-1',
      );
      await fillAndPay(tester);

      expect(callsTo(adapter, 'POST', 'auth/invitado'), hasLength(1));
      final call = callsTo(
        adapter,
        'POST',
        'experiencias/exp-1/reservas',
      ).single;
      expect(
        call.headers['Idempotency-Key'],
        matches(RegExp(r'^[0-9a-f-]{36}$')),
      );
      final body = call.data! as Map<String, dynamic>;
      expect(body['fecha'], '2099-01-15');
      expect(body['hora'], '10:30');
      expect(body['cantidad'], 2);
      expect(body['facturacion'], {
        'tipoIdentificacion': 'CEDULA',
        'numeroIdentificacion': '1712345678',
        'razonSocial': 'Ana Paz',
        'direccion': 'Av. Amazonas 123',
        'pais': 'EC',
      });
      expect(body['medio'], {
        'tipo': 'TARJETA',
        'token': 'tok_visa_ok',
        'marca': 'VISA',
      });
      expect(call.data.toString(), isNot(contains('4111')));
      expect(container.read(sessionProvider).session?.isGuest, isTrue);

      expect(find.text('¡Reserva realizada!'), findsOneWidget);
      expect(find.text('Confirmada'), findsOneWidget);
      expect(find.text('ATQ-778'), findsOneWidget);
      expect(
        find.text('Factura electrónica 001-001-000000123'),
        findsOneWidget,
      );
      expect(find.text('Ver mis experiencias'), findsOneWidget);
    });

    testWidgets('reintentar el mismo pago reutiliza la clave; tras un '
        'rechazo se estrena otra', (tester) async {
      var attempt = 0;
      final (_, adapter) = await pumpApp(
        tester,
        api: (o) => api(
          o,
          reservar: (o) {
            attempt++;
            // Los tres primeros intentos (1 + 2 reintentos automáticos) caen.
            if (attempt <= 3) return networkDown(o);
            if (attempt == 4) return problem(402, 'PAYMENT_DECLINED');
            return jsonResponse(_reserva('r-1'), status: 201);
          },
        ),
        location: '/experiencias/exp-1',
      );
      await fillAndPay(tester);
      expect(find.text('No se pudo completar la reserva'), findsOneWidget);
      // El código de seguridad se vació; se vuelve a escribir y se reintenta.
      await _type(tester, 'card-cvv', '123');
      await _tapButton(tester, 'Pagar y reservar');
      await _type(tester, 'card-cvv', '123');
      await _tapButton(tester, 'Pagar y reservar');

      final keys = [
        for (final r in callsTo(adapter, 'POST', 'experiencias/exp-1/reservas'))
          r.headers['Idempotency-Key'],
      ];
      expect(keys, hasLength(5));
      expect(
        keys.take(4).toSet(),
        hasLength(1),
        reason: 'mismo pago tras un fallo de red',
      );
      expect(keys[4], isNot(keys[3]), reason: 'un rechazo guarda su resultado');
      expect(find.text('¡Reserva realizada!'), findsOneWidget);
    });

    testWidgets('una reserva compensada lo explica sin cobro', (tester) async {
      await pumpApp(
        tester,
        api: (o) => api(
          o,
          reservar: (o) =>
              problem(502, 'EXTERNAL_RESERVATION_FAILED_COMPENSATED'),
        ),
        location: '/experiencias/exp-1',
      );
      await fillAndPay(tester);
      expect(find.textContaining('no se te cobró nada'), findsOneWidget);
    });
  });

  group('mis experiencias', () {
    testWidgets('sin sesión invita a iniciar sesión y no pide reservas', (
      tester,
    ) async {
      final (container, adapter) = await pumpApp(
        tester,
        api: (o) => jsonResponse({}, status: 404),
        location: '/mis-experiencias',
      );
      expect(
        find.text('Inicia sesión para ver tus experiencias'),
        findsOneWidget,
      );
      expect(
        adapter.requests.where((r) => r.path == 'reservas-externas'),
        isEmpty,
      );
      await _tapButton(tester, 'Iniciar sesión');
      expect(currentLocation(container), '/login?next=%2Fmis-experiencias');
    });

    testWidgets('un invitado ve sus reservas de esta sesión', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        api: (o) => o.path == 'reservas-externas'
            ? jsonResponse({
                'items': [_reserva('r-1', gratis: false)],
              })
            : jsonResponse({}, status: 404),
        token: makeJwt(kind: 'guest', sub: 'guest:1'),
        location: '/mis-experiencias',
      );
      expect(currentLocation(container), '/mis-experiencias');
      expect(find.text('Tour Centro Histórico'), findsOneWidget);
      expect(
        find.text('Esta experiencia no admite cancelación gratuita'),
        findsOneWidget,
      );
      expect(find.text('Cancelar reserva'), findsNothing);
    });

    testWidgets('sin reservas muestra el estado vacío', (tester) async {
      await pumpApp(
        tester,
        api: (o) => jsonResponse({'items': <Object>[]}),
        token: makeJwt(),
        location: '/mis-experiencias',
      );
      expect(find.text('Aún no tienes experiencias'), findsOneWidget);
    });

    testWidgets('cancela una reserva con cancelación gratuita', (tester) async {
      var cancelled = false;
      final (_, adapter) = await pumpApp(
        tester,
        api: (o) {
          if (o.path == 'reservas-externas/r-1/cancelar') {
            cancelled = true;
            return jsonResponse(_reserva('r-1', estado: 'CANCELADA'));
          }
          if (o.path == 'reservas-externas') {
            return jsonResponse({
              'items': [
                _reserva('r-1', estado: cancelled ? 'CANCELADA' : 'CONFIRMADA'),
              ],
            });
          }
          return jsonResponse({}, status: 404);
        },
        token: makeJwt(),
        location: '/mis-experiencias',
      );
      expect(find.text('Confirmada'), findsOneWidget);
      await _tapButton(tester, 'Cancelar reserva');
      expect(find.text('Conservar reserva'), findsOneWidget);
      await tester.enterText(_field('cancel-motivo'), 'Cambié de planes');
      await _tapButton(tester, 'Sí, cancelar');

      final call = callsTo(
        adapter,
        'POST',
        'reservas-externas/r-1/cancelar',
      ).single;
      expect(call.data, {'motivo': 'Cambié de planes'});
      expect(call.headers['Idempotency-Key'], isNotEmpty);
      expect(find.text('Cancelada'), findsOneWidget);
      expect(find.text('Cancelar reserva'), findsNothing);
    });

    testWidgets('si no se puede cancelar lo dice y conserva la reserva', (
      tester,
    ) async {
      await pumpApp(
        tester,
        api: (o) {
          if (o.path == 'reservas-externas/r-1/cancelar') {
            return problem(409, 'EXTERNAL_RESERVATION_NOT_REFUNDABLE');
          }
          return jsonResponse({
            'items': [_reserva('r-1')],
          });
        },
        token: makeJwt(),
        location: '/mis-experiencias',
      );
      await _tapButton(tester, 'Cancelar reserva');
      await _tapButton(tester, 'Sí, cancelar');
      expect(
        find.text(
          'Esta experiencia no admite cancelación gratuita, por eso no se '
          'puede cancelar aquí.',
        ),
        findsOneWidget,
      );
      expect(find.text('Conservar reserva'), findsOneWidget);
    });
  });
}
