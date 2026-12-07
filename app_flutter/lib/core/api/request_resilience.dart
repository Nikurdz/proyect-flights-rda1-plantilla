import 'dart:math';

import 'package:dio/dio.dart';

final _random = Random.secure();

String _hex(int bytes) {
  while (true) {
    final value = [
      for (var i = 0; i < bytes; i++)
        _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    // W3C: un identificador de solo ceros no es válido.
    if (value.replaceAll('0', '').isNotEmpty) return value;
  }
}

/// Identificador de traza W3C (32 hex), estable entre reintentos de una misma
/// petición lógica.
String newTraceId() => _hex(16);

/// Identificador de tramo W3C (16 hex), uno por intento.
String newSpanId() => _hex(8);

/// Cabecera `traceparent` (`00-<traza>-<tramo>-01`).
String traceparentOf(String traceId, String spanId) => '00-$traceId-$spanId-01';

/// Reintentos automáticos tras el primer intento.
const maxAutoRetries = 2;

/// Tope de la espera que pide `Retry-After`.
const maxRetryAfter = Duration(seconds: 5);

/// Espera previa al reintento número [retry] (1 = el primero): exponencial
/// con jitter (entre la mitad y el total), o el `Retry-After` del servidor
/// acotado por [maxRetryAfter].
Duration retryDelayFor(int retry, {Duration? retryAfter, Random? random}) {
  if (retryAfter != null) {
    return retryAfter > maxRetryAfter ? maxRetryAfter : retryAfter;
  }
  final base = 400 * (1 << (retry - 1));
  final jitter = 0.5 + (random ?? _random).nextDouble() * 0.5;
  return Duration(milliseconds: (base * jitter).round());
}

/// `Retry-After` en segundos (la forma de fecha HTTP se ignora).
Duration? parseRetryAfter(String? value) {
  final seconds = int.tryParse((value ?? '').trim());
  if (seconds == null || seconds < 0) return null;
  return Duration(seconds: seconds);
}

/// El 409 de la idempotencia: la misma clave aún se está procesando.
bool isRequestInProgress(int status, String? code, String? title) =>
    status == 409 &&
    code == 'CONFLICT' &&
    (title ?? '').toLowerCase() == 'request already in progress';

/// Si un fallo justifica reintentar: solo es seguro con GET/HEAD o con una
/// `Idempotency-Key` (se reutiliza la misma), y solo para fallos transitorios
/// (red, tiempo agotado, 502/503/504, 429 o "petición en curso"). Un error de
/// negocio (402, 422, 409 SEAT_TAKEN…) nunca se reintenta.
bool shouldRetry({
  required String method,
  required bool hasIdempotencyKey,
  required DioException error,
  required String? responseCode,
  required String? responseTitle,
}) {
  final m = method.toUpperCase();
  final safe = m == 'GET' || m == 'HEAD' || hasIdempotencyKey;
  if (!safe) return false;
  final response = error.response;
  if (response == null) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError ||
      DioExceptionType.unknown => true,
      _ => false,
    };
  }
  final status = response.statusCode ?? 0;
  // `…_COMPENSATED` es un resultado de negocio guardado (no cobró nada): no es
  // un fallo transitorio aunque venga con estado 502.
  if (responseCode != null && responseCode.endsWith('_COMPENSATED')) {
    return false;
  }
  return status == 502 ||
      status == 503 ||
      status == 504 ||
      status == 429 ||
      isRequestInProgress(status, responseCode, responseTitle);
}
