import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/config/app_config.dart';

/// JWT sin firma válida (la app no la verifica): solo para pruebas.
String makeJwt({
  String kind = 'customer',
  List<String> roles = const ['CUSTOMER'],
  String sub = 'cli-1',
  Duration validFor = const Duration(hours: 1),
  DateTime? now,
}) {
  String enc(Map<String, Object?> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  final exp =
      (now ?? DateTime.now()).add(validFor).millisecondsSinceEpoch ~/ 1000;
  return '${enc({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${enc({'sub': sub, 'kind': kind, 'roles': roles, 'exp': exp})}.firma';
}

/// Adaptador de dio que responde con [handler] sin tocar la red.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return await handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponse(
  Object? body, {
  int status = 200,
  String contentType = 'application/json',
  Map<String, String> headers = const {},
}) => ResponseBody.fromString(
  body is String ? body : jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [contentType],
    for (final e in headers.entries) e.key: [e.value],
  },
);

ApiClient testClient(
  FakeAdapter adapter, {
  String? token,
  String? Function()? readToken,
  void Function()? onUnauthorized,
  Future<void> Function(Duration)? sleep,
}) => ApiClient(
  config: const AppConfig(
    apiUrl: 'http://test/api/v1',
    showTestCards: false,
    publicWebUrl: '',
  ),
  readToken: readToken ?? () => token,
  onUnauthorized: onUnauthorized ?? () {},
  adapter: adapter,
  // Sin esperas reales: los reintentos automáticos no frenan las pruebas.
  sleep: sleep ?? (_) async {},
  sendTraceparent: true,
);

/// Carga Instrument Sans: sin ella las pruebas usan Ahem (cada letra es un
/// cuadrado enorme) y el diseño se desborda.
Future<void> loadAppFont() async {
  final bytes = File('assets/fonts/InstrumentSans-Variable.ttf')
      .readAsBytesSync();
  final loader = FontLoader('InstrumentSans')
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}
