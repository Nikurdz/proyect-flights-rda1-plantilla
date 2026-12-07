import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/api/request_resilience.dart';
import 'package:ram_alliance_app/core/api/wake_up_monitor.dart';
import 'package:ram_alliance_app/core/config/app_config.dart';
import 'package:ram_alliance_app/core/util/uuid.dart';

const _skipAuthKey = 'skipAuth';
const _idempotencyKey = 'idempotencyKey';
const _wakeIdKey = '_wakeId';
const _keepSessionKey = 'keepSessionOn401';
const _correlationKey = '_correlationId';
const _traceKey = '_traceId';

/// `traceparent` en cada petición. En el navegador es una petición entre
/// orígenes y la API debe listar `traceparent` en `allowedHeaders` de CORS:
/// hasta entonces la web no lo envía (`--dart-define=SEND_TRACEPARENT=true`
/// lo activa). En Android y Windows no hay CORS y siempre se envía.
const _defaultSendTraceparent = bool.fromEnvironment(
  'SEND_TRACEPARENT',
  defaultValue: !kIsWeb,
);

/// Cliente HTTP de la API. Equivale a `frontend/src/api/client.ts`:
///
/// * `Authorization: Bearer` con el token de la sesión (salvo `skipAuth`).
/// * `Idempotency-Key` cuando la llamada lo pide.
/// * Cualquier error llega como [ProblemDetails] (JSON de error, red caída
///   = 503 `SERVICE_UNAVAILABLE`).
/// * 401 con sesión: se cierra la sesión (`onUnauthorized`).
/// * Aviso de "servidor despertando" a los 4 s sin respuesta.
class ApiClient {
  ApiClient({
    required AppConfig config,
    required this._readToken,
    required this._onUnauthorized,
    this._wakeUp,
    HttpClientAdapter? adapter,
    Future<void> Function(Duration)? sleep,
    bool sendTraceparent = _defaultSendTraceparent,
  }) : dio = Dio(
         BaseOptions(
           baseUrl: '${config.apiBase}/',
           connectTimeout: const Duration(seconds: 60),
           receiveTimeout: const Duration(seconds: 60),
           headers: {'Accept': 'application/json'},
         ),
       ),
       _sleep = sleep ?? Future<void>.delayed,
       _traceHeader = sendTraceparent {
    if (adapter != null) dio.httpClientAdapter = adapter;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onResponse: _onResponse,
        onError: _onError,
      ),
    );
  }

  final Dio dio;
  final String? Function() _readToken;
  final void Function() _onUnauthorized;
  final WakeUpMonitor? _wakeUp;
  final Future<void> Function(Duration) _sleep;
  final bool _traceHeader;
  var _nextId = 0;

  void _onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final skipAuth = options.extra[_skipAuthKey] == true;
    if (!skipAuth && !options.headers.containsKey('Authorization')) {
      final token = _readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    final key = options.extra[_idempotencyKey];
    if (key is String && key.isNotEmpty) {
      options.headers['Idempotency-Key'] = key;
    }
    final correlationId = options.extra[_correlationKey] as String?;
    options.headers['X-Correlation-Id'] = correlationId ?? generateUuid();
    if (_traceHeader) {
      final traceId = options.extra[_traceKey] as String?;
      options.headers['traceparent'] = traceparentOf(
        traceId ?? newTraceId(),
        newSpanId(),
      );
    }
    final id = _nextId++;
    options.extra[_wakeIdKey] = id;
    _wakeUp?.begin(id);
    handler.next(options);
  }

  void _endWake(RequestOptions options) {
    final id = options.extra[_wakeIdKey];
    if (id is int) _wakeUp?.end(id);
  }

  void _onResponse(Response<dynamic> response, ResponseInterceptorHandler h) {
    _endWake(response.requestOptions);
    h.next(response);
  }

  void _onError(DioException error, ErrorInterceptorHandler handler) {
    _endWake(error.requestOptions);
    if (error.type == DioExceptionType.cancel) {
      handler.next(error);
      return;
    }
    final response = error.response;
    final ProblemDetails problem;
    if (response == null) {
      problem = ProblemDetails.unavailable();
    } else {
      final status = response.statusCode ?? 500;
      // Cualquier contenido que no sea JSON (una página HTML de un proxy, texto) se
      // descarta a propósito: no es para personas y el estado ya lo dice.
      final problem0 = ProblemDetails.fromPayload(
        _jsonBody(response),
        status: status,
        correlationId: response.headers.value('x-correlation-id'),
      );
      problem = problem0;
      final skipAuth = error.requestOptions.extra[_skipAuthKey] == true;
      final keep = error.requestOptions.extra[_keepSessionKey] == true;
      if (status == 401 && !skipAuth && !keep) _onUnauthorized();
    }
    handler.reject(
      DioException(
        requestOptions: error.requestOptions,
        response: response,
        type: error.type,
        error: problem,
      ),
    );
  }

  static Object? _jsonBody(Response<dynamic> response) {
    final contentType = response.headers.value('content-type') ?? '';
    if (!contentType.contains('json')) return null;
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    if (data is String && data.isNotEmpty) {
      try {
        return jsonDecode(data);
      } on FormatException {
        return null;
      }
    }
    return null;
  }

  /// Hace la petición y devuelve el cuerpo JSON (o `null` si no hay: 204).
  ///
  /// Reintenta (hasta [maxAutoRetries] veces, con espera exponencial y jitter)
  /// los fallos transitorios de un GET/HEAD o de una llamada con
  /// [idempotencyKey], siempre con la misma clave y los mismos identificadores
  /// de correlación y traza. [onRetry] recibe el número de intento que
  /// empieza (2 = primer reintento).
  ///
  /// Lanza [ProblemDetails] ante cualquier fallo.
  Future<Object?> request(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
    String? idempotencyKey,
    bool skipAuth = false,
    bool keepSessionOn401 = false,
    void Function(int attempt)? onRetry,
  }) async {
    final hasKey = idempotencyKey != null && idempotencyKey.isNotEmpty;
    final extra = <String, Object?>{
      if (skipAuth) _skipAuthKey: true,
      if (keepSessionOn401) _keepSessionKey: true,
      _idempotencyKey: ?idempotencyKey,
      _correlationKey: generateUuid(),
      _traceKey: newTraceId(),
    };
    var retries = 0;
    while (true) {
      try {
        final response = await dio.request<Object?>(
          path.replaceFirst(RegExp('^/+'), ''),
          data: body,
          queryParameters: query,
          options: Options(method: method, extra: Map.of(extra)),
        );
        final data = response.data;
        if (data is String) {
          if (data.isEmpty) return null;
          try {
            return jsonDecode(data);
          } on FormatException {
            return null;
          }
        }
        return data;
      } on DioException catch (e) {
        final error = e.error;
        final problem = error is ProblemDetails ? error : null;
        if (retries < maxAutoRetries &&
            shouldRetry(
              method: method,
              hasIdempotencyKey: hasKey,
              error: e,
              responseCode: problem?.code,
              responseTitle: problem?.title,
            )) {
          retries++;
          await _sleep(
            retryDelayFor(
              retries,
              retryAfter: parseRetryAfter(
                e.response?.headers.value('retry-after'),
              ),
            ),
          );
          onRetry?.call(retries + 1);
          continue;
        }
        if (problem != null) throw problem;
        throw ProblemDetails.unavailable();
      }
    }
  }

  /// GET que devuelve el cuerpo como texto, sin interpretarlo (un CSV).
  Future<String> getText(String path, {Map<String, Object?>? query}) async {
    try {
      final response = await dio.get<String>(
        path.replaceFirst(RegExp('^/+'), ''),
        queryParameters: query,
        options: Options(
          responseType: ResponseType.plain,
          headers: {'Accept': 'text/csv, application/json'},
        ),
      );
      return response.data ?? '';
    } on DioException catch (e) {
      final error = e.error;
      if (error is ProblemDetails) throw error;
      throw ProblemDetails.unavailable();
    }
  }

  Future<Object?> get(
    String path, {
    Map<String, Object?>? query,
    bool skipAuth = false,
  }) => request('GET', path, query: query, skipAuth: skipAuth);

  Future<Object?> post(
    String path, {
    Object? body,
    String? idempotencyKey,
    bool skipAuth = false,
    bool keepSessionOn401 = false,
    void Function(int attempt)? onRetry,
  }) => request(
    'POST',
    path,
    body: body,
    idempotencyKey: idempotencyKey,
    skipAuth: skipAuth,
    keepSessionOn401: keepSessionOn401,
    onRetry: onRetry,
  );
}
