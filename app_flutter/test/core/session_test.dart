import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/auth/session.dart';

import '../support/fakes.dart';

void main() {
  test('cliente con rol ADMIN', () {
    final s = Session.fromToken(
      makeJwt(roles: ['CUSTOMER', 'ADMIN'], sub: 'cli-9'),
    )!;
    expect(s.kind, SessionKind.customer);
    expect(s.isCustomer, isTrue);
    expect(s.isAdmin, isTrue);
    expect(s.ownerId, 'cli-9');
    expect(s.roles, containsAll(['CUSTOMER', 'ADMIN']));
  });

  test('cliente sin ADMIN no es admin', () {
    final s = Session.fromToken(makeJwt())!;
    expect(s.isCustomer, isTrue);
    expect(s.isAdmin, isFalse);
  });

  test('invitado nunca es admin, aunque el token traiga el rol', () {
    final s = Session.fromToken(
      makeJwt(kind: 'guest', roles: ['ADMIN'], sub: 'guest:abc'),
    )!;
    expect(s.isGuest, isTrue);
    expect(s.isAdmin, isFalse);
    expect(s.ownerId, 'guest:abc');
  });

  test('un kind desconocido se trata como invitado', () {
    expect(Session.fromToken(makeJwt(kind: 'otro'))!.kind, SessionKind.guest);
  });

  test('token vencido, ilegible o vacío no es sesión', () {
    expect(
      Session.fromToken(makeJwt(validFor: const Duration(seconds: -5))),
      isNull,
    );
    expect(Session.fromToken('basura'), isNull);
    expect(Session.fromToken('a.@@@.c'), isNull);
    expect(Session.fromToken(''), isNull);
    expect(Session.fromToken(null), isNull);
  });

  test('respeta el reloj recibido', () {
    final token = makeJwt(validFor: const Duration(minutes: 10));
    final later = DateTime.now().add(const Duration(minutes: 11));
    expect(Session.fromToken(token, now: later), isNull);
  });

  test('decodifica base64url con tildes en el payload', () {
    final s = Session.fromToken(makeJwt(sub: 'cliente-ñandú'))!;
    expect(s.ownerId, 'cliente-ñandú');
  });
}
