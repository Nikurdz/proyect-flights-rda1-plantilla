import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';

import '../support/fakes.dart';

void main() {
  test('application/problem+json se convierte en ProblemDetails', () async {
    final adapter = FakeAdapter(
      (_) => jsonResponse(
        {
          'type': 'about:blank',
          'title': 'Validation failed',
          'status': 422,
          'code': 'VALIDATION_FAILED',
          'detail': 'internal english text',
          'invalidParams': [
            {
              'name': 'pasajeros.0.fechaNacimiento',
              'reason': 'must not be in the future',
            },
            {'name': 'correo', 'reason': 'email must be an email'},
          ],
        },
        status: 422,
        contentType: 'application/problem+json',
        headers: {'x-correlation-id': 'corr-123'},
      ),
    );
    final client = testClient(adapter);

    Object? error;
    try {
      await client.get('x');
    } on ProblemDetails catch (e) {
      error = e;
    }

    expect(error, isA<ProblemDetails>());
    final p = error! as ProblemDetails;
    expect(p.status, 422);
    expect(p.code, 'VALIDATION_FAILED');
    expect(p.title, 'Validation failed');
    expect(p.correlationId, 'corr-123');
    expect(p.message, contains('Revisa los campos'));
    expect(p.invalidParams, hasLength(2));
    expect(p.invalidParams.first.label, 'Fecha de nacimiento');
    expect(
      p.invalidParams.first.reason,
      'La fecha de nacimiento no puede ser futura.',
    );
    expect(p.invalidParams.last.label, 'Correo electrónico');
  });

  test('un error de red es 503 SERVICE_UNAVAILABLE', () async {
    final adapter = FakeAdapter(
      (o) => throw DioException.connectionError(
        requestOptions: o,
        reason: 'sin red',
      ),
    );
    final client = testClient(adapter);
    await expectLater(
      client.get('x'),
      throwsA(
        isA<ProblemDetails>()
            .having((p) => p.status, 'status', 503)
            .having((p) => p.code, 'code', 'SERVICE_UNAVAILABLE'),
      ),
    );
  });

  test('una página HTML de error se descarta y queda el estado', () async {
    final adapter = FakeAdapter(
      (_) => jsonResponse(
        '<html>Bad gateway</html>',
        status: 502,
        contentType: 'text/html',
      ),
    );
    await expectLater(
      testClient(adapter).get('x'),
      throwsA(
        isA<ProblemDetails>()
            .having((p) => p.status, 'status', 502)
            .having((p) => p.code, 'code', 'UNKNOWN_ERROR')
            .having((p) => p.message, 'message', contains('de nuestro lado')),
      ),
    );
  });

  test('401 con sesión cierra la sesión; con skipAuth no', () async {
    var closed = 0;
    final adapter = FakeAdapter(
      (_) => jsonResponse(
        {'code': 'UNAUTHORIZED'},
        status: 401,
        contentType: 'application/problem+json',
      ),
    );
    final client = testClient(
      adapter,
      token: 't',
      onUnauthorized: () => closed++,
    );

    await expectLater(
      client.get('mis/ordenes'),
      throwsA(isA<ProblemDetails>()),
    );
    expect(closed, 1);

    await expectLater(
      client.post('auth/login', skipAuth: true),
      throwsA(isA<ProblemDetails>()),
    );
    expect(closed, 1);
  });

  test('envía Bearer e Idempotency-Key; sin Bearer con skipAuth', () async {
    final adapter = FakeAdapter((_) => jsonResponse({'ok': true}));
    final client = testClient(adapter, token: 'jwt-123');

    await client.post('ofertas', body: {'a': 1}, idempotencyKey: 'key-1');
    await client.post('auth/invitado', skipAuth: true);

    final first = adapter.requests[0];
    expect(first.headers['Authorization'], 'Bearer jwt-123');
    expect(first.headers['Idempotency-Key'], 'key-1');
    expect(first.uri.toString(), 'http://test/api/v1/ofertas');
    final second = adapter.requests[1];
    expect(second.headers.containsKey('Authorization'), isFalse);
    expect(second.headers.containsKey('Idempotency-Key'), isFalse);
  });

  test('204 y cuerpo vacío devuelven null', () async {
    final adapter = FakeAdapter((_) => jsonResponse('', status: 204));
    expect(await testClient(adapter).post('x'), isNull);
  });

  test('una respuesta correcta devuelve el JSON decodificado', () async {
    final adapter = FakeAdapter(
      (_) => jsonResponse([
        {'iata': 'UIO'},
      ]),
    );
    final data = await testClient(adapter)
        .get('localidades', query: {'q': 'ui'});
    expect(data, [
      {'iata': 'UIO'},
    ]);
    expect(adapter.requests.single.uri.query, 'q=ui');
  });

  group('mensajes en español', () {
    test('por código y por estado', () {
      expect(friendlyErrorMessage('SEAT_TAKEN'), contains('asientos'));
      expect(friendlyErrorMessage(null, 404), 'No encontramos lo que buscas.');
      expect(friendlyErrorMessage(null, 429), contains('muchas solicitudes'));
      expect(friendlyErrorMessage(null, 400), contains('Revisa los datos'));
    });

    test('etiquetas de campo', () {
      expect(fieldLabel('contrasena'), 'Contraseña');
      expect(fieldLabel('algo.raro'), 'Dato');
    });
  });
}
