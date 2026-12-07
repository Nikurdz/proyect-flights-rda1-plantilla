import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/checkout/domain/checkout_logic.dart';
import 'package:ram_alliance_app/features/checkout/presentation/card_fieldset.dart';
import 'package:ram_alliance_app/features/checkout/presentation/payment_form.dart';

import '../../support/fakes.dart';
import '../../support/pump_host.dart';

const _oferta = OfertaView(
  ofertaId: 'oferta-1',
  estado: 'EN_PAGO',
  trayectos: [
    TrayectoOferta(
      itinerarioId: 'tray-1',
      numeroVuelo: 'LA2402',
      origen: 'UIO',
      destino: 'GYE',
      salida: '2026-12-05T12:00:00.000Z',
      llegada: '2026-12-05T12:50:00.000Z',
    ),
  ],
);

const Map<String, Object> _orden = {
  'ordenId': 'ord-1',
  'numeroOrden': 'ORD-TEST',
  'pnr': 'ABC123',
  'estado': 'EMITIDA',
  'total': {'moneda': 'USD', 'monto': '80.50'},
};

class _Api {
  _Api({this.compra});

  /// Respuestas sucesivas de `POST …/compra`.
  final List<ResponseBody Function(RequestOptions)>? compra;
  var _next = 0;

  ResponseBody call(RequestOptions o) {
    if (o.path.endsWith('revalidacion')) {
      return jsonResponse({
        'vigente': true,
        'cambioDePrecio': false,
        'precioAnterior': {'moneda': 'USD', 'monto': '80.50'},
        'precioNuevo': {'moneda': 'USD', 'monto': '80.50'},
      });
    }
    if (o.path.endsWith('medios-pago')) {
      return jsonResponse([
        {
          'tipo': 'TARJETA',
          'marcas': ['VISA'],
          'cuotasPermitidas': [1, 3, 6],
        },
      ]);
    }
    if (o.path.endsWith('compra')) {
      final handlers = compra ?? [(_) => jsonResponse(_orden, status: 201)];
      final handler =
          handlers[_next < handlers.length ? _next : handlers.length - 1];
      _next++;
      return handler(o);
    }
    return jsonResponse({}, status: 404);
  }
}

Future<void> _pay(WidgetTester tester) async {
  await tester.tap(find.text('Pagar y emitir mis boletos'));
  await tester.pumpAndSettle();
}

Future<void> _fillCard(WidgetTester tester, String number) async {
  await tester.enterText(find.byKey(const ValueKey('card-number')), number);
  await tester.enterText(
    find.byKey(const ValueKey('card-holder')),
    'Ana Pérez',
  );
  await tester.enterText(find.byKey(const ValueKey('card-expiry')), '1230');
  await tester.enterText(find.byKey(const ValueKey('card-cvv')), '123');
  await tester.pump();
}

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  CardFormController card() =>
      CardFormController()..now = () => DateTime(2026, 11, 30);

  testWidgets('con la tarjeta vacía muestra los errores y no cobra', (
    tester,
  ) async {
    final api = _Api();
    final (_, adapter) = await pumpHost(
      tester,
      PaymentForm(
        oferta: _oferta,
        card: card(),
        onSuccess: (_) {},
        onBack: () {},
        onOfferUpdated: (_) {},
      ),
      api: api.call,
    );
    await _pay(tester);

    expect(find.text('Ingresa el número de tu tarjeta.'), findsOneWidget);
    expect(
      find.text('Ingresa el nombre tal como aparece en la tarjeta.'),
      findsOneWidget,
    );
    expect(find.text('Usa el formato MM/AA.'), findsOneWidget);
    expect(find.text('Son 3 dígitos.'), findsOneWidget);
    expect(callsTo(adapter, 'POST', 'compra'), isEmpty);
  });

  testWidgets('Luhn y marca: avisa un error de tecleo y una marca no vendida', (
    tester,
  ) async {
    await pumpHost(
      tester,
      PaymentForm(
        oferta: _oferta,
        card: card(),
        onSuccess: (_) {},
        onBack: () {},
        onOfferUpdated: (_) {},
      ),
      api: _Api().call,
    );
    await _fillCard(tester, '4111111111111112');
    await _pay(tester);
    expect(
      find.text('El número no es válido. Revisa que no tenga errores.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('card-number')),
      '6011000990139424',
    );
    await tester.pump();
    expect(
      find.textContaining('Esta marca de tarjeta no está disponible'),
      findsOneWidget,
    );
  });

  testWidgets(
    'las tarjetas de prueba solo aparecen si la compilación lo pide',
    (tester) async {
      await pumpHost(
        tester,
        PaymentForm(
          oferta: _oferta,
          card: card(),
          onSuccess: (_) {},
          onBack: () {},
          onOfferUpdated: (_) {},
        ),
        api: _Api().call,
      );
      expect(find.text('Ver tarjetas de prueba'), findsNothing);
    },
  );

  testWidgets('paga con un número aprobado y entrega la orden', (tester) async {
    OrdenView? paid;
    var n = 0;
    final (_, adapter) = await pumpHost(
      tester,
      PaymentForm(
        oferta: _oferta,
        card: card(),
        attempt: PaymentAttempt(newKey: () => 'key-${n++}'),
        onSuccess: (o) => paid = o,
        onBack: () {},
        onOfferUpdated: (_) {},
      ),
      api: _Api().call,
    );
    await _fillCard(tester, '4111111111111111');
    await _pay(tester);

    final calls = callsTo(adapter, 'POST', 'ofertas/oferta-1/compra');
    expect(calls, hasLength(1));
    expect(calls.single.headers['Idempotency-Key'], isNotEmpty);
    final body = bodyOf(calls.single)! as Map<String, dynamic>;
    expect(body, {
      'medio': {'tipo': 'TARJETA', 'token': 'tok_visa_ok', 'marca': 'VISA'},
      'cuotas': 1,
    });
    // El número, el titular y el código nunca salen del dispositivo.
    final sent = '${calls.single.data}';
    expect(sent, isNot(contains('4111')));
    expect(sent, isNot(contains('Pérez')));
    expect(paid?.numeroOrden, 'ORD-TEST');
  });

  testWidgets('las cuotas salen del medio de pago de la oferta', (
    tester,
  ) async {
    final (_, adapter) = await pumpHost(
      tester,
      PaymentForm(
        oferta: _oferta,
        card: card(),
        onSuccess: (_) {},
        onBack: () {},
        onOfferUpdated: (_) {},
      ),
      api: _Api().call,
    );
    expect(find.text('Pago en 1 cuota'), findsOneWidget);
    await tester.tap(find.text('Pago en 1 cuota'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('6 cuotas').last);
    await tester.pumpAndSettle();
    await _fillCard(tester, '4111111111111111');
    await _pay(tester);
    final body =
        bodyOf(callsTo(adapter, 'POST', 'compra').single)!
            as Map<String, dynamic>;
    expect(body['cuotas'], 6);
  });

  testWidgets(
    'tras un fallo de red el mismo pago reutiliza la clave de idempotencia',
    (tester) async {
      var n = 0;
      // Tres intentos (uno y dos reintentos automáticos) caen; el cuarto pasa.
      final api = _Api(
        compra: [
          networkDown,
          networkDown,
          networkDown,
          (_) => jsonResponse(_orden, status: 201),
        ],
      );
      OrdenView? paid;
      final (_, adapter) = await pumpHost(
        tester,
        PaymentForm(
          oferta: _oferta,
          card: card(),
          attempt: PaymentAttempt(newKey: () => 'key-${n++}'),
          onSuccess: (o) => paid = o,
          onBack: () {},
          onOfferUpdated: (_) {},
        ),
        api: api.call,
      );
      await _fillCard(tester, '4111111111111111');
      await _pay(tester);
      // Un fallo transitorio no es un pago rechazado: avisa que puede seguir
      // procesándose y deja reintentar el mismo pago.
      expect(find.text('No pudimos confirmar tu pago'), findsOneWidget);
      expect(find.text('No se pudo completar el pago'), findsNothing);
      expect(paid, isNull);
      expect(callsTo(adapter, 'POST', 'compra'), hasLength(3));

      await tester.tap(find.text('Reintentar el pago'));
      await tester.pumpAndSettle();

      final keys = [
        for (final r in callsTo(adapter, 'POST', 'compra'))
          r.headers['Idempotency-Key'],
      ];
      expect(keys, hasLength(4));
      expect(
        keys.toSet(),
        hasLength(1),
        reason: 'el mismo pago, la misma clave',
      );
      expect(paid?.numeroOrden, 'ORD-TEST');
    },
  );

  testWidgets('un 503 se recupera solo y muestra el reintento', (tester) async {
    final api = _Api(
      compra: [
        (_) => problem(503, 'SERVICE_UNAVAILABLE'),
        (_) => jsonResponse(_orden, status: 201),
      ],
    );
    OrdenView? paid;
    final (_, adapter) = await pumpHost(
      tester,
      PaymentForm(
        oferta: _oferta,
        card: card(),
        onSuccess: (o) => paid = o,
        onBack: () {},
        onOfferUpdated: (_) {},
      ),
      api: api.call,
    );
    await _fillCard(tester, '4111111111111111');
    await _pay(tester);
    expect(callsTo(adapter, 'POST', 'compra'), hasLength(2));
    expect(find.text('No pudimos confirmar tu pago'), findsNothing);
    expect(paid?.numeroOrden, 'ORD-TEST');
  });

  testWidgets(
    'un 401 en la compra no es un pago fallido: ofrece recuperar la orden',
    (tester) async {
      final api = _Api(compra: [(_) => problem(401, 'UNAUTHORIZED')]);
      final (container, adapter) = await pumpHost(
        tester,
        PaymentForm(
          oferta: _oferta,
          card: card(),
          onSuccess: (_) {},
          onBack: () {},
          onOfferUpdated: (_) {},
        ),
        api: api.call,
        token: makeJwt(),
      );
      await _fillCard(tester, '4111111111111111');
      await _pay(tester);

      expect(
        find.text('Tu sesión expiró; tu compra pudo haberse completado'),
        findsOneWidget,
      );
      expect(find.text('No se pudo completar el pago'), findsNothing);
      expect(find.text('Recuperar mi orden'), findsOneWidget);
      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(
        container.read(sessionProvider).token,
        isNotNull,
        reason: 'la pantalla no pierde la sesión',
      );
      expect(callsTo(adapter, 'POST', 'compra'), hasLength(1));
    },
  );

  testWidgets(
    'un rechazo del banco y otra tarjeta: clave nueva y mensaje en español',
    (tester) async {
      var n = 0;
      final api = _Api(
        compra: [
          (_) => problem(402, 'PAYMENT_DECLINED'),
          (_) => jsonResponse(_orden, status: 201),
        ],
      );
      OrdenView? paid;
      final (_, adapter) = await pumpHost(
        tester,
        PaymentForm(
          oferta: _oferta,
          card: card(),
          attempt: PaymentAttempt(newKey: () => 'key-${n++}'),
          onSuccess: (o) => paid = o,
          onBack: () {},
          onOfferUpdated: (_) {},
        ),
        api: api.call,
        showTestCards: true,
      );

      await tester.tap(find.text('Ver tarjetas de prueba'));
      await tester.pumpAndSettle();
      expect(find.text('Rechazada por el banco'), findsOneWidget);
      await tester.tap(find.text('Rechazada por el banco'));
      await tester.pumpAndSettle();
      await _pay(tester);

      expect(
        find.text(
          'El banco rechazó el pago. Tu reserva sigue vigente: prueba con otra tarjeta.',
        ),
        findsOneWidget,
      );

      // Otra tarjeta aprobada.
      await tester.tap(find.text('4111 1111 1111 1111'));
      await tester.pumpAndSettle();
      await _pay(tester);

      final calls = callsTo(adapter, 'POST', 'compra');
      expect(calls, hasLength(2));
      expect(
        (bodyOf(calls.first)! as Map)['medio'],
        containsPair('token', 'tok_declined'),
      );
      expect(
        (bodyOf(calls.last)! as Map)['medio'],
        containsPair('token', 'tok_visa_ok'),
      );
      expect(
        calls.first.headers['Idempotency-Key'],
        isNot(calls.last.headers['Idempotency-Key']),
      );
      expect(paid?.numeroOrden, 'ORD-TEST');
    },
  );

  testWidgets('el bloqueo antifraude ofrece empezar con una búsqueda nueva', (
    tester,
  ) async {
    final api = _Api(
      compra: [(_) => problem(422, 'PAYMENT_REJECTED_BY_FRAUD')],
    );
    await pumpHost(
      tester,
      PaymentForm(
        oferta: _oferta,
        card: card(),
        onSuccess: (_) {},
        onBack: () {},
        onOfferUpdated: (_) {},
      ),
      api: api.call,
    );
    await _fillCard(tester, '4100000000000019');
    await _pay(tester);
    expect(find.text('Nueva búsqueda'), findsOneWidget);
    expect(
      find.textContaining('el control de seguridad la bloquea'),
      findsOneWidget,
    );
  });
}
