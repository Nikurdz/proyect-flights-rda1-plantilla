import 'package:dio/dio.dart';

import 'e2e_fixtures.dart';
import 'fakes.dart';

/// API simulada de los escenarios e2e (el equivalente de `mockApi` de
/// `frontend/e2e/support/api.ts`, que usa `page.route`): responde con los
/// fixtures y anota cada llamada para comprobar lo que hizo la app. Una ruta
/// sin simular responde 404 y queda en [log], para que un cambio de la app no
/// pase en silencio.
class E2eApi {
  /// Una entrada «MÉTODO /ruta» por llamada, en orden.
  final List<String> log = [];

  /// Los cuerpos enviados, por «MÉTODO /ruta».
  final Map<String, List<Object?>> bodies = {};

  /// Si es `true`, la compra responde 402 (pago rechazado).
  bool declinePayment = false;

  /// Cuántas veces la compra responde 503 antes de aprobarse (fallo
  /// transitorio de la API: la app reintenta sola con la misma clave).
  int failPurchaseTimes = 0;

  /// La `Idempotency-Key` de cada intento de compra, en orden.
  final List<String?> purchaseKeys = [];

  static const offerId = '33333333-3333-4333-8333-333333333333';

  Map<String, Object?> _offer([List<String>? faltantes]) {
    final base = Map<String, Object?>.from(fixtureOferta()! as Map);
    base['venceEn'] = DateTime.now()
        .toUtc()
        .add(const Duration(minutes: 15))
        .toIso8601String();
    if (faltantes != null) base['faltantes'] = faltantes;
    return base;
  }

  /// Como [handle], pero la compra tarda un poco, como en la red real: sin
  /// latencia la navegación posterior al pago ocurre en el mismo instante del
  /// toque.
  Future<ResponseBody> handleWithLatency(RequestOptions o) async {
    if (o.method == 'POST' && o.path.endsWith('/compra')) {
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    }
    return handle(o);
  }

  ResponseBody handle(RequestOptions o) {
    final path = '/${o.path}'.replaceAll(RegExp('^/+'), '/');
    final method = o.method;
    log.add('$method $path');
    if (o.data != null) {
      bodies.putIfAbsent('$method $path', () => []).add(o.data);
    }

    if (method == 'GET' && path == '/localidades') {
      return jsonResponse(fixtureLocalidades());
    }
    if (method == 'GET' && path == '/disponibilidad') {
      return jsonResponse(fixtureDisponibilidad());
    }
    if (method == 'GET' &&
        RegExp(r'^/itinerarios/[^/]+/tarifas$').hasMatch(path)) {
      return jsonResponse(fixtureTarifas());
    }
    if (method == 'GET' && path == '/mercados/ec') {
      return jsonResponse(fixtureMercado());
    }
    if (method == 'GET' && path == '/ordenes/ORD-E2E0000001') {
      return jsonResponse(fixtureOrden());
    }
    if (method == 'POST' && path == '/auth/invitado') {
      return jsonResponse({
        'accessToken': makeJwt(kind: 'guest', sub: 'guest:e2e', roles: []),
        'tokenType': 'Bearer',
        'expiresIn': 3600,
      });
    }
    if (method == 'POST' && path == '/ofertas') {
      return jsonResponse(_offer(), status: 201);
    }
    if (method == 'GET' && path == '/ofertas/$offerId') {
      return jsonResponse(_offer());
    }
    if (method == 'GET' && path == '/ofertas/$offerId/asientos') {
      return jsonResponse(fixtureMapaAsientos());
    }
    if (method == 'GET' && path == '/ofertas/$offerId/medios-pago') {
      return jsonResponse([
        {
          'tipo': 'TARJETA',
          'marcas': ['VISA', 'MASTERCARD', 'AMEX', 'DINERS'],
          'cuotasPermitidas': [1],
        },
      ]);
    }
    if (method == 'PUT' && path == '/ofertas/$offerId/pasajeros') {
      return jsonResponse(_offer(['FACTURACION', 'CONDICIONES']));
    }
    if (method == 'PUT' && path == '/ofertas/$offerId/facturacion') {
      return jsonResponse(_offer(['CONDICIONES']));
    }
    if (method == 'POST' && path == '/ofertas/$offerId/condiciones') {
      return jsonResponse(_offer(const []));
    }
    if (method == 'POST' && path == '/ofertas/$offerId/revalidacion') {
      const price = {'moneda': 'USD', 'monto': '86.00'};
      return jsonResponse({
        'vigente': true,
        'cambioDePrecio': false,
        'precioAnterior': price,
        'precioNuevo': price,
        'venceEn': _offer()['venceEn'],
      });
    }
    if (method == 'POST' && path == '/ofertas/$offerId/compra') {
      if (o.headers['Idempotency-Key'] == null) {
        return _problem(400, 'IDEMPOTENCY_KEY_REQUIRED');
      }
      purchaseKeys.add(o.headers['Idempotency-Key'] as String?);
      if (failPurchaseTimes > 0) {
        failPurchaseTimes--;
        return _problem(503, 'SERVICE_UNAVAILABLE');
      }
      if (declinePayment) return _problem(402, 'PAYMENT_DECLINED');
      return jsonResponse(fixtureOrden(), status: 201);
    }
    return _problem(404, 'NOT_FOUND');
  }
}

ResponseBody _problem(int status, String code) => jsonResponse({
  'type': 'about:blank',
  'title': code,
  'status': status,
  'code': code,
}, status: status);
