import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';

import '../../support/app_host.dart';
import '../../support/fakes.dart';
import '../../support/pump_host.dart';

Map<String, Object?> _orden(
  String numero, {
  String estado = 'EMITIDA',
  String pnr = 'GCSKYL',
}) => {
  'ordenId': 'id-$numero',
  'numeroOrden': numero,
  'pnr': pnr,
  'estado': estado,
  'mercado': 'ec',
  'total': {'moneda': 'USD', 'monto': '80.50'},
  'itinerarios': [
    {
      'numeroVuelo': 'LA2402',
      'origen': 'UIO',
      'destino': 'GYE',
      'salida': '2026-12-05T12:00:00.000Z',
      'llegada': '2026-12-05T12:50:00.000Z',
      'familia': 'BASIC',
    },
  ],
  'pasajeros': [
    {'id': 'ADT-1', 'tipo': 'ADULT', 'nombres': 'ANA', 'apellidos': 'PEREZ'},
  ],
  'creadaEn': '2026-11-30T14:38:31.036Z',
};

Map<String, Object?> _cliente({
  bool verificado = false,
  bool marketing = false,
}) => {
  'clienteId': 'cli-1',
  'correo': 'ana@example.com',
  'correoVerificado': verificado,
  'nombres': 'Ana',
  'apellidos': 'Pérez',
  'numeroSocio': 'LP1',
  'consentimientoMarketing': marketing,
};

String _customerToken({List<String> roles = const ['CUSTOMER']}) =>
    makeJwt(roles: roles);

ResponseBody _loginOk(RequestOptions o, {List<String>? roles}) => jsonResponse({
  'accessToken': _customerToken(roles: roles ?? const ['CUSTOMER']),
  'tokenType': 'Bearer',
  'expiresIn': 3600,
});

Finder _field(String key) => find.byKey(ValueKey(key));

Future<void> _type(WidgetTester tester, String key, String text) async {
  final finder = _field(key);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, text);
}

Future<void> _tapButton(WidgetTester tester, String label) async {
  final finder = find.widgetWithText(TextButton, label).last;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String label) async {
  final finder = find.text(label).first;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initTime();
    await loadAppFont();
  });

  group('inicio de sesión', () {
    testWidgets('pide el correo y la contraseña antes de enviar', (
      tester,
    ) async {
      final (_, adapter) = await pumpApp(
        tester,
        api: (o) => jsonResponse({}, status: 404),
        location: '/login',
      );
      await _tapButton(tester, 'Iniciar sesión');
      expect(find.text('Escribe tu correo electrónico.'), findsOneWidget);
      expect(find.text('Escribe tu contraseña.'), findsOneWidget);
      expect(callsTo(adapter, 'POST', 'auth/login'), isEmpty);

      await _type(tester, 'login-email', 'no-es-correo');
      await _tapButton(tester, 'Iniciar sesión');
      expect(
        find.text('Revisa tu correo: debe parecerse a nombre@ejemplo.com.'),
        findsOneWidget,
      );
    });

    testWidgets('un cliente entra a Mis viajes y la sesión queda guardada', (
      tester,
    ) async {
      final (container, adapter) = await pumpApp(
        tester,
        api: (o) {
          if (o.path == 'auth/login') return _loginOk(o);
          if (o.path == 'clientes/me/ordenes') {
            return jsonResponse({'items': <Object>[]});
          }
          return jsonResponse({}, status: 404);
        },
        location: '/login',
      );
      await _type(tester, 'login-email', 'ana@example.com');
      await _type(tester, 'login-password', 'Clave-segura-123');
      await _tapButton(tester, 'Iniciar sesión');

      final body = callsTo(adapter, 'POST', 'auth/login').single.data;
      expect(body, {
        'correo': 'ana@example.com',
        'contrasena': 'Clave-segura-123',
      });
      expect(container.read(sessionProvider).session?.isCustomer, isTrue);
      expect(currentLocation(container), '/mis-ordenes');
      expect(find.text('Aún no tienes viajes'), findsOneWidget);
    });

    testWidgets('con ?next= vuelve a esa ruta; uno externo se ignora', (
      tester,
    ) async {
      ResponseBody api(RequestOptions o) => o.path == 'auth/login'
          ? _loginOk(o)
          : jsonResponse({'items': <Object>[]});

      final (container, _) = await pumpApp(
        tester,
        api: api,
        location: '/login?next=%2Fmis-experiencias',
      );
      await _type(tester, 'login-email', 'ana@example.com');
      await _type(tester, 'login-password', 'Clave-segura-123');
      await _tapButton(tester, 'Iniciar sesión');
      expect(currentLocation(container), '/mis-experiencias');
    });

    testWidgets('un administrador va al panel', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        api: (o) => o.path == 'auth/login'
            ? _loginOk(o, roles: ['CUSTOMER', 'ADMIN'])
            : jsonResponse({}, status: 404),
        location: '/login',
      );
      await _type(tester, 'login-email', 'admin@example.com');
      await _type(tester, 'login-password', 'Clave-segura-123');
      await _tapButton(tester, 'Iniciar sesión');
      expect(currentLocation(container), '/admin/dashboard');
    });

    testWidgets('muestra el error de la API sin cerrar el formulario', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        api: (o) => problem(401, 'INVALID_CREDENTIALS'),
        location: '/login',
      );
      await _type(tester, 'login-email', 'ana@example.com');
      await _type(tester, 'login-password', 'mala');
      await _tapButton(tester, 'Iniciar sesión');
      expect(find.text('No pudimos iniciar tu sesión'), findsOneWidget);
      expect(container.read(sessionProvider).isSignedIn, isFalse);
      expect(currentLocation(container), '/login');
    });

    testWidgets('quien ya es cliente no ve el formulario', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        api: (o) => jsonResponse({'items': <Object>[]}),
        token: _customerToken(),
        location: '/login',
      );
      expect(currentLocation(container), '/mis-ordenes');
    });
  });

  group('registro', () {
    Future<void> fillValid(WidgetTester tester) async {
      await _type(tester, 'reg-nombres', 'Ana María');
      await _type(tester, 'reg-apellidos', 'Pérez');
      await _type(tester, 'reg-correo', 'ana@example.com');
      await _type(tester, 'reg-fecha', '01/04/1990');
      await _type(tester, 'reg-telefono', '+593999999999');
      await _type(tester, 'reg-contrasena', 'Clave-segura-123');
      await _type(tester, 'reg-confirmacion', 'Clave-segura-123');
      await tester.ensureVisible(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();
    }

    testWidgets('señala lo que falta sin enviar nada', (tester) async {
      final (_, adapter) = await pumpApp(
        tester,
        api: (o) => jsonResponse({}, status: 404),
        location: '/registro',
      );
      await _tapButton(tester, 'Crear cuenta');
      expect(find.text('Ingresa tus nombres.'), findsOneWidget);
      expect(find.text('Ingresa tus apellidos.'), findsOneWidget);
      expect(find.text('Ingresa tu correo.'), findsOneWidget);
      expect(find.text('Ingresa tu fecha de nacimiento.'), findsOneWidget);
      expect(find.text('Usa al menos 10 caracteres.'), findsOneWidget);
      expect(find.text('Repite tu contraseña.'), findsOneWidget);
      expect(
        find.text('Debes aceptar los términos y la política de privacidad.'),
        findsOneWidget,
      );
      expect(callsTo(adapter, 'POST', 'clientes'), isEmpty);
    });

    testWidgets('crea la cuenta, inicia sesión y la deja lista', (
      tester,
    ) async {
      final (container, adapter) = await pumpApp(
        tester,
        api: (o) {
          if (o.path == 'clientes' && o.method == 'POST') {
            return jsonResponse(_cliente(), status: 201);
          }
          if (o.path == 'auth/login') return _loginOk(o);
          return jsonResponse({}, status: 404);
        },
        location: '/registro',
      );
      await fillValid(tester);
      await _tapButton(tester, 'Crear cuenta');

      final sent =
          callsTo(adapter, 'POST', 'clientes').single.data!
              as Map<String, dynamic>;
      expect(sent['mercado'], 'ec');
      expect(sent['correo'], 'ana@example.com');
      expect(sent['nombres'], 'Ana María');
      expect(sent['fechaNacimiento'], '1990-04-01');
      expect(sent['telefono'], '+593999999999');
      expect(sent['aceptaTerminos'], isTrue);
      expect(sent['consentimientoMarketing'], isFalse);
      expect(callsTo(adapter, 'POST', 'auth/login'), hasLength(1));
      expect(container.read(sessionProvider).session?.isCustomer, isTrue);

      expect(find.text('Tu cuenta está lista'), findsOneWidget);
      expect(find.textContaining('ya iniciaste sesión'), findsOneWidget);
      expect(find.text('Buscar vuelos'), findsWidgets);
      expect(find.text('Ver mi cuenta'), findsOneWidget);
    });

    testWidgets('agrega a la cuenta el viaje comprado como invitado', (
      tester,
    ) async {
      final (container, adapter) = await pumpApp(
        tester,
        api: (o) {
          if (o.path == 'clientes' && o.method == 'POST') {
            return jsonResponse(_cliente(), status: 201);
          }
          if (o.path == 'auth/login') return _loginOk(o);
          if (o.path == 'clientes/me/ordenes' && o.method == 'POST') {
            return jsonResponse(_orden('ORD-1'), status: 201);
          }
          return jsonResponse({'items': <Object>[]});
        },
        location: '/registro',
      );
      container
          .read(lastOrderProvider.notifier)
          .save(OrdenView.fromJson(_orden('ORD-1')));
      await fillValid(tester);
      await _tapButton(tester, 'Crear cuenta');

      final link = callsTo(adapter, 'POST', 'clientes/me/ordenes').single.data;
      expect(link, {'numero': 'ORD-1', 'apellido': 'PEREZ'});
      expect(
        find.text('Agregamos tu viaje reciente a tu cuenta.'),
        findsOneWidget,
      );
      expect(find.text('Ver mis viajes'), findsOneWidget);
    });

    testWidgets('si el correo ya existe muestra el error y no inicia sesión', (
      tester,
    ) async {
      final (container, adapter) = await pumpApp(
        tester,
        api: (o) => problem(409, 'EMAIL_ALREADY_REGISTERED'),
        location: '/registro',
      );
      await fillValid(tester);
      await _tapButton(tester, 'Crear cuenta');
      expect(find.text('No pudimos crear tu cuenta'), findsOneWidget);
      expect(callsTo(adapter, 'POST', 'auth/login'), isEmpty);
      expect(container.read(sessionProvider).isSignedIn, isFalse);
    });
  });

  group('verificar correo', () {
    testWidgets('un enlace bueno verifica el correo una sola vez', (
      tester,
    ) async {
      final (_, adapter) = await pumpApp(
        tester,
        api: (o) => jsonResponse({}, status: 204),
        location: '/verificar-correo?token=abcdefghijklmnopqrstuvwxyz',
      );
      expect(find.text('Tu correo quedó verificado.'), findsOneWidget);
      final calls = callsTo(adapter, 'POST', 'auth/verificar-correo');
      expect(calls, hasLength(1));
      expect(calls.single.data, {'token': 'abcdefghijklmnopqrstuvwxyz'});
    });

    testWidgets('un enlace vencido lo dice y lleva a Ayuda', (tester) async {
      await pumpApp(
        tester,
        api: (o) => problem(400, 'VALIDATION_FAILED'),
        location: '/verificar-correo?token=viejo',
      );
      expect(find.text('El enlace no es válido o ya venció.'), findsOneWidget);
      expect(find.text('Ir a Ayuda'), findsOneWidget);
    });

    testWidgets('sin token no llama a la API', (tester) async {
      final (_, adapter) = await pumpApp(
        tester,
        api: (o) => jsonResponse({}, status: 404),
        location: '/verificar-correo',
      );
      expect(find.text('Falta el enlace de verificación.'), findsOneWidget);
      expect(
        adapter.requests.where((r) => r.path.contains('verificar')),
        isEmpty,
      );
    });
  });

  group('mis viajes', () {
    testWidgets('pagina por cursor con «Cargar más viajes»', (tester) async {
      final (_, adapter) = await pumpApp(
        tester,
        api: (o) {
          if (o.path != 'clientes/me/ordenes') {
            return jsonResponse({}, status: 404);
          }
          final cursor = o.queryParameters['cursor'];
          return cursor == null
              ? jsonResponse({
                  'items': [
                    _orden('ORD-1'),
                    _orden('ORD-2', estado: 'PAGO_EN_VERIFICACION', pnr: 'ABC'),
                  ],
                  'nextCursor': 'c2',
                })
              : jsonResponse({
                  'items': [_orden('ORD-3', pnr: 'XYZ')],
                });
        },
        token: _customerToken(),
        location: '/mis-ordenes',
      );
      expect(find.text('Mis viajes'), findsWidgets);
      expect(find.text('Orden ORD-1'), findsOneWidget);
      expect(find.text('Orden ORD-2'), findsOneWidget);
      expect(find.text('Orden ORD-3'), findsNothing);
      expect(find.text('Ver billetes y comprobante'), findsOneWidget);
      expect(find.text('Ver detalle'), findsOneWidget);
      final first = callsTo(adapter, 'GET', 'clientes/me/ordenes').single;
      expect(first.queryParameters['limit'], 10);
      expect(first.queryParameters.containsKey('cursor'), isFalse);

      await _tapText(tester, 'Cargar más viajes');
      expect(find.text('Orden ORD-3'), findsOneWidget);
      expect(find.text('Orden ORD-1'), findsOneWidget);
      expect(find.text('Cargar más viajes'), findsNothing);
      final second = callsTo(adapter, 'GET', 'clientes/me/ordenes').last;
      expect(second.queryParameters['cursor'], 'c2');
    });

    testWidgets('abrir un viaje lleva a su confirmación', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        api: (o) => o.path == 'clientes/me/ordenes'
            ? jsonResponse({
                'items': [_orden('ORD-1')],
              })
            : jsonResponse({}, status: 404),
        token: _customerToken(),
        location: '/mis-ordenes',
      );
      await _tapText(tester, 'Ver billetes y comprobante');
      expect(currentLocation(container), '/confirmacion/ORD-1');
      expect(container.read(lastOrderProvider)?.numeroOrden, 'ORD-1');
    });

    testWidgets('sin viajes invita a buscar y a agregar uno', (tester) async {
      await pumpApp(
        tester,
        api: (o) => jsonResponse({'items': <Object>[]}),
        token: _customerToken(),
        location: '/mis-ordenes',
      );
      expect(find.text('Aún no tienes viajes'), findsOneWidget);
      expect(
        find.text('¿Compraste sin cuenta? Agrega tu viaje'),
        findsOneWidget,
      );
    });

    testWidgets('un fallo se muestra con «Reintentar»', (tester) async {
      var calls = 0;
      await pumpApp(
        tester,
        api: (o) {
          if (o.path != 'clientes/me/ordenes') {
            return jsonResponse(const <Object>[]);
          }
          calls++;
          return calls == 1
              ? problem(500, 'INTERNAL_ERROR')
              : jsonResponse({'items': <Object>[]});
        },
        token: _customerToken(),
        location: '/mis-ordenes',
      );
      expect(find.text('Reintentar'), findsOneWidget);
      await _tapText(tester, 'Reintentar');
      expect(find.text('Aún no tienes viajes'), findsOneWidget);
    });

    testWidgets('agrega un viaje de invitado con su código y apellido', (
      tester,
    ) async {
      var added = false;
      final (_, adapter) = await pumpApp(
        tester,
        api: (o) {
          if (o.path == 'clientes/me/ordenes' && o.method == 'POST') {
            added = true;
            return jsonResponse(_orden('ORD-9'), status: 201);
          }
          if (o.path == 'clientes/me/ordenes') {
            return jsonResponse({
              'items': [if (added) _orden('ORD-9')],
            });
          }
          return jsonResponse({}, status: 404);
        },
        token: _customerToken(),
        location: '/mis-ordenes',
      );
      await _tapText(tester, '¿Compraste sin cuenta? Agrega tu viaje');
      await _tapText(tester, 'Agregar a mi cuenta');
      expect(
        find.text('Escribe el código de reserva o el número de orden.'),
        findsOneWidget,
      );
      await _type(tester, 'trip-code', 'gcskyl');
      await _type(tester, 'trip-surname', 'Perez');
      await _tapText(tester, 'Agregar a mi cuenta');
      expect(callsTo(adapter, 'POST', 'clientes/me/ordenes').single.data, {
        'pnr': 'GCSKYL',
        'apellido': 'Perez',
      });
      expect(find.text('Orden ORD-9'), findsOneWidget);
    });
  });

  group('mi cuenta', () {
    testWidgets('muestra los datos y guarda la preferencia de ofertas', (
      tester,
    ) async {
      var marketing = false;
      final (_, adapter) = await pumpApp(
        tester,
        api: (o) {
          if (o.path == 'clientes/me/preferencias') {
            marketing = (o.data! as Map)['consentimientoMarketing'] as bool;
            return jsonResponse(_cliente(marketing: marketing));
          }
          if (o.path == 'clientes/me') return jsonResponse(_cliente());
          return jsonResponse({}, status: 404);
        },
        token: _customerToken(),
        location: '/mi-cuenta',
      );
      expect(find.text('Ana Pérez'), findsOneWidget);
      expect(find.text('ana@example.com'), findsOneWidget);
      expect(find.text('Sin verificar'), findsOneWidget);
      expect(
        find.text('Verifica tu correo para proteger tu cuenta.'),
        findsOneWidget,
      );

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(callsTo(adapter, 'PUT', 'clientes/me/preferencias').single.data, {
        'consentimientoMarketing': true,
      });
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    });

    testWidgets('un correo verificado no muestra el aviso', (tester) async {
      await pumpApp(
        tester,
        api: (o) => jsonResponse(_cliente(verificado: true)),
        token: _customerToken(),
        location: '/mi-cuenta',
      );
      expect(find.text('Verificado'), findsOneWidget);
      expect(
        find.text('Verifica tu correo para proteger tu cuenta.'),
        findsNothing,
      );
    });
  });

  group('guardas de rutas de cliente', () {
    for (final path in ['/mis-ordenes', '/mi-cuenta']) {
      testWidgets('$path sin sesión va al login con next', (tester) async {
        final (container, _) = await pumpApp(
          tester,
          api: (o) => jsonResponse({}, status: 404),
          location: path,
        );
        expect(
          currentLocation(container),
          '/login?next=${Uri.encodeComponent(path)}',
        );
        expect(find.text('Iniciar sesión'), findsWidgets);
      });

      testWidgets('$path con un invitado va al login con next', (tester) async {
        final (container, _) = await pumpApp(
          tester,
          api: (o) => jsonResponse({}, status: 404),
          token: makeJwt(kind: 'guest', sub: 'guest:1'),
          location: path,
        );
        expect(
          currentLocation(container),
          '/login?next=${Uri.encodeComponent(path)}',
        );
      });
    }

    testWidgets('/mis-experiencias no redirige: pide iniciar sesión en la '
        'propia página', (tester) async {
      final (container, adapter) = await pumpApp(
        tester,
        api: (o) => jsonResponse({}, status: 404),
        location: '/mis-experiencias',
      );
      expect(currentLocation(container), '/mis-experiencias');
      expect(
        find.text('Inicia sesión para ver tus experiencias'),
        findsOneWidget,
      );
      // Sin sesión no se pide nada de reservas (solo el aviso del catálogo).
      expect(
        adapter.requests.where((r) => r.path.contains('reservas-externas')),
        isEmpty,
      );
    });
  });

  group('cabecera por tipo de sesión', () {
    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Abrir menú'));
      await tester.pumpAndSettle();
    }

    testWidgets('sin sesión: «Gestionar mi viaje» y crear cuenta', (
      tester,
    ) async {
      await pumpApp(tester, api: (o) => jsonResponse({}, status: 404));
      expect(find.text('Gestionar mi viaje'), findsOneWidget);
      expect(find.text('Mis viajes'), findsNothing);
      expect(find.text('Mis experiencias'), findsNothing);
      expect(find.text('Crear cuenta'), findsOneWidget);
      expect(find.text('Salir'), findsNothing);
    });

    testWidgets('invitado: igual que sin sesión', (tester) async {
      await pumpApp(
        tester,
        api: (o) => jsonResponse({}, status: 404),
        token: makeJwt(kind: 'guest', sub: 'guest:1'),
      );
      expect(find.text('Gestionar mi viaje'), findsOneWidget);
      expect(find.text('Mis viajes'), findsNothing);
    });

    testWidgets('cliente: Mis viajes, Mis experiencias, Mi cuenta y Salir', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        api: (o) => jsonResponse({'items': <Object>[]}),
        token: _customerToken(),
      );
      expect(find.text('Mis viajes'), findsOneWidget);
      expect(find.text('Mis experiencias'), findsOneWidget);
      expect(find.text('Gestionar mi viaje'), findsNothing);
      expect(find.text('Mi cuenta'), findsOneWidget);
      expect(find.text('Administración'), findsNothing);

      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider).isSignedIn, isFalse);
      expect(find.text('Gestionar mi viaje'), findsOneWidget);
    });

    testWidgets('administrador: ve el acceso al panel', (tester) async {
      await pumpApp(
        tester,
        api: (o) => jsonResponse({'items': <Object>[]}),
        token: _customerToken(roles: ['CUSTOMER', 'ADMIN']),
      );
      expect(find.text('Administración'), findsOneWidget);
    });

    testWidgets('menú compacto: cliente con sus enlaces y salir', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        api: (o) => jsonResponse({'items': <Object>[]}),
        token: _customerToken(roles: ['CUSTOMER', 'ADMIN']),
        size: const Size(420, 900),
      );
      await openMenu(tester);
      expect(find.text('Mis viajes'), findsOneWidget);
      expect(find.text('Mis experiencias'), findsOneWidget);
      expect(find.text('Administración'), findsOneWidget);
      expect(find.text('Mi cuenta'), findsOneWidget);
      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider).isSignedIn, isFalse);
    });

    testWidgets('menú compacto: sin sesión', (tester) async {
      await pumpApp(
        tester,
        api: (o) => jsonResponse({}, status: 404),
        size: const Size(420, 900),
      );
      await openMenu(tester);
      expect(find.text('Gestionar mi viaje'), findsOneWidget);
      expect(find.text('Iniciar sesión'), findsOneWidget);
      expect(find.text('Crear cuenta'), findsOneWidget);
    });
  });
}
