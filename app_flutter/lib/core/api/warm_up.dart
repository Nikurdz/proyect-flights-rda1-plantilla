import 'dart:async';

import 'package:dio/dio.dart';

/// Despierta la API al abrir la app.
///
/// El backend en Azure escala a cero y tarda unos 6 s en arrancar. Una sonda a
/// `GET /health/live` (no toca la base de datos) lo despierta mientras la
/// persona elige su búsqueda, para que «Elegir» no pague ese arranque.
///
/// Usa un `Dio` aparte, sin pasar por el [ApiClient]: así no cuenta como
/// petición lenta ni muestra el aviso de «servidor despertando». Los errores
/// se ignoran: es solo un empujón.
void warmUpApi(String apiBase, {Dio? dio}) {
  final client =
      dio ??
      Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          validateStatus: (_) => true,
        ),
      );
  unawaited(
    client
        .get<void>('$apiBase/health/live')
        .then<void>((_) {}, onError: (Object _) {}),
  );
}
