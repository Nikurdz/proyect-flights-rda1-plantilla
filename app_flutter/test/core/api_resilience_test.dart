import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/api/request_resilience.dart';

import '../support/fakes.dart';

ResponseBody _problem(
  int status,
  String code, {
  String? title,
  Map<String, String> headers = const {},
}) => jsonResponse(
  {'title': title ?? code, 'status': status, 'code': code},
  status: status,
  contentType: 'application/problem+json',
  headers: headers,
);

void main() {
  const key = '11111111-1111-4111-8111-111111111111';
  final traceparentRe = RegExp(r'^00-[0-9a-f]{32}-[0-9a-f]{16}-01$');

  test(
    'cada petición lleva X-Correlation-Id (UUID) y traceparent W3C',
    () async {
      final adapter = FakeAdapter((_) => jsonResponse({'ok': true}));
      await testClient(adapter).get('x');
      final h = adapter.requests.single.headers;
      expect(
        h['X-Correlation-Id'],
        matches(RegExp('^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab]')),
      );
      expect(h['traceparent'], matches(traceparentRe));
    },
  );

  test('dos peticiones lógicas no comparten correlación ni traza', () async {
    final adapter = FakeAdapter((_) => jsonResponse({'ok': true}));
    final client = testClient(adapter);
    await client.get('a');
    await client.get('b');
    final [a, b] = adapter.requests;
    expect(a.headers['X-Correlation-Id'], isNot(b.headers['X-Correlation-Id']));
    expect(
      (a.headers['traceparent']! as String).split('-')[1],
      isNot((b.headers['traceparent']! as String).split('-')[1]),
    );
  });

  test(
    '503 y luego éxito: reintenta con la misma clave, correlación y traza',
    () async {
      var n = 0;
      final delays = <Duration>[];
      final attempts = <int>[];
      final adapter = FakeAdapter(
        (_) => n++ == 0
            ? _problem(503, 'SERVICE_UNAVAILABLE')
            : jsonResponse({'ok': true}, status: 201),
      );
      final client = testClient(adapter, sleep: (d) async => delays.add(d));
      final res = await client.post(
        'compra',
        body: {'a': 1},
        idempotencyKey: key,
        onRetry: attempts.add,
      );
      expect(res, {'ok': true});
      expect(adapter.requests, hasLength(2));
      final [first, second] = adapter.requests;
      expect(second.headers['Idempotency-Key'], key);
      expect(first.headers['Idempotency-Key'], key);
      expect(
        second.headers['X-Correlation-Id'],
        first.headers['X-Correlation-Id'],
      );
      final t1 = (first.headers['traceparent']! as String).split('-');
      final t2 = (second.headers['traceparent']! as String).split('-');
      expect(t2[1], t1[1], reason: 'misma traza');
      expect(t2[2], isNot(t1[2]), reason: 'tramo nuevo por intento');
      expect(delays, hasLength(1));
      expect(delays.single.inMilliseconds, inInclusiveRange(200, 400));
      expect(attempts, [2]);
    },
  );

  test('máximo 2 reintentos y luego falla con el último error', () async {
    final adapter = FakeAdapter((_) => _problem(502, 'BAD_GATEWAY'));
    final client = testClient(adapter);
    await expectLater(
      client.post('compra', idempotencyKey: key),
      throwsA(isA<ProblemDetails>().having((p) => p.status, 'status', 502)),
    );
    expect(adapter.requests, hasLength(3));
  });

  for (final (status, code) in [
    (402, 'PAYMENT_DECLINED'),
    (422, 'VALIDATION_FAILED'),
    (409, 'SEAT_TAKEN'),
    (409, 'CONFLICT'),
    (500, 'INTERNAL_ERROR'),
  ]) {
    test('$status $code no se reintenta', () async {
      final adapter = FakeAdapter((_) => _problem(status, code));
      await expectLater(
        testClient(adapter).post('compra', idempotencyKey: key),
        throwsA(isA<ProblemDetails>()),
      );
      expect(adapter.requests, hasLength(1));
    });
  }

  test('un POST sin Idempotency-Key no se reintenta', () async {
    final adapter = FakeAdapter((_) => _problem(503, 'SERVICE_UNAVAILABLE'));
    await expectLater(
      testClient(adapter).post('algo', body: {}),
      throwsA(isA<ProblemDetails>()),
    );
    expect(adapter.requests, hasLength(1));
  });

  test('un GET sí se reintenta ante un error de red', () async {
    var n = 0;
    final adapter = FakeAdapter(
      (o) => n++ < 2
          ? throw DioException(
              requestOptions: o,
              type: DioExceptionType.connectionTimeout,
            )
          : jsonResponse({'ok': true}),
    );
    expect(await testClient(adapter).get('x'), {'ok': true});
    expect(adapter.requests, hasLength(3));
  });

  test('429 respeta Retry-After (con tope)', () async {
    var n = 0;
    final delays = <Duration>[];
    final adapter = FakeAdapter(
      (_) => n++ == 0
          ? _problem(429, 'RATE_LIMIT_EXCEEDED', headers: {'retry-after': '2'})
          : n == 2
          ? _problem(
              429,
              'RATE_LIMIT_EXCEEDED',
              headers: {'retry-after': '120'},
            )
          : jsonResponse({'ok': true}),
    );
    await testClient(adapter, sleep: (d) async => delays.add(d)).get('x');
    expect(delays, [const Duration(seconds: 2), maxRetryAfter]);
  });

  test(
    '409 "Request already in progress" se reintenta con la misma clave',
    () async {
      var n = 0;
      final adapter = FakeAdapter(
        (_) => n++ == 0
            ? _problem(
                409,
                'CONFLICT',
                title: 'Request already in progress',
                headers: {'retry-after': '1'},
              )
            : jsonResponse({'ok': true}, status: 201),
      );
      await testClient(adapter).post('compra', idempotencyKey: key);
      expect(adapter.requests, hasLength(2));
      expect(adapter.requests.last.headers['Idempotency-Key'], key);
    },
  );

  test('un 401 con keepSessionOn401 no cierra la sesión', () async {
    var out = 0;
    final adapter = FakeAdapter((_) => _problem(401, 'UNAUTHORIZED'));
    final client = testClient(adapter, onUnauthorized: () => out++);
    await expectLater(
      client.post('c', idempotencyKey: key, keepSessionOn401: true),
      throwsA(isA<ProblemDetails>().having((p) => p.status, 's', 401)),
    );
    await expectLater(client.get('x'), throwsA(isA<ProblemDetails>()));
    expect(out, 1);
  });

  test('retryDelayFor crece de forma exponencial con jitter', () {
    final d1 = retryDelayFor(1).inMilliseconds;
    final d2 = retryDelayFor(2).inMilliseconds;
    expect(d1, inInclusiveRange(200, 400));
    expect(d2, inInclusiveRange(400, 800));
  });
}
