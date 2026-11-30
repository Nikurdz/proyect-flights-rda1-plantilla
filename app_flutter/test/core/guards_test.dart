import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/auth/session.dart';
import 'package:ram_alliance_app/core/router/guards.dart';

import '../support/fakes.dart';

Session? sessionOf(String kind, [List<String> roles = const ['CUSTOMER']]) =>
    Session.fromToken(makeJwt(kind: kind, roles: roles));

String? redirect(Session? s, String location) =>
    appRedirect(session: s, location: Uri.parse(location));

void main() {
  final guest = sessionOf('guest');
  final customer = sessionOf('customer');
  final admin = sessionOf('customer', ['CUSTOMER', 'ADMIN']);

  group('rutas de cliente', () {
    test('sin cuenta van al login con next', () {
      expect(redirect(null, '/mis-ordenes'), '/login?next=%2Fmis-ordenes');
      expect(redirect(guest, '/mi-cuenta'), '/login?next=%2Fmi-cuenta');
    });

    test('conservan la consulta en next', () {
      expect(
        redirect(null, '/mis-ordenes?pagina=2'),
        '/login?next=${Uri.encodeComponent('/mis-ordenes?pagina=2')}',
      );
    });

    test('un cliente entra', () {
      expect(redirect(customer, '/mis-ordenes'), isNull);
      expect(redirect(customer, '/mi-cuenta'), isNull);
    });
  });

  test('/mis-experiencias no redirige: la propia página pide sesión', () {
    for (final s in [null, guest, customer]) {
      expect(redirect(s, '/mis-experiencias'), isNull);
    }
  });

  group('administración', () {
    test('sin cuenta de cliente va al login', () {
      expect(redirect(null, '/admin/ordenes'), startsWith('/login?next='));
      expect(redirect(guest, '/admin'), startsWith('/login?next='));
    });

    test('un cliente sin ADMIN llega (verá el aviso de acceso)', () {
      expect(redirect(customer, '/admin/ordenes'), isNull);
    });

    test('/admin y los alias antiguos van al resumen', () {
      expect(redirect(admin, '/admin'), '/admin/dashboard');
      expect(redirect(admin, '/admin/'), '/admin/dashboard');
      expect(redirect(admin, '/admin/proveedores'), '/admin/dashboard');
      expect(redirect(admin, '/admin/salud'), '/admin/dashboard');
      expect(redirect(admin, '/admin/usuarios'), isNull);
    });
  });

  test('las rutas públicas nunca redirigen', () {
    for (final path in [
      '/',
      '/login',
      '/resultados?origin=UIO',
      '/verificar/v1.abc.PNR.firma',
      '/checkout/123',
      '/recuperar-orden',
      '/ayuda',
    ]) {
      expect(redirect(null, path), isNull, reason: path);
    }
  });

  group('safeNext', () {
    test('acepta solo rutas internas', () {
      expect(safeNext('/mis-ordenes?x=1'), '/mis-ordenes?x=1');
      expect(safeNext(null), '/');
      expect(safeNext(''), '/');
      expect(safeNext('https://malo.example'), '/');
      expect(safeNext('//malo.example'), '/');
      expect(safeNext(r'/\malo'), '/');
    });
  });
}
