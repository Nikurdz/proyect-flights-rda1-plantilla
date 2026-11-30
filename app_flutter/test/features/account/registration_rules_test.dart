import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/account/domain/registration_rules.dart';

/// Port de `frontend/tests/unit/registration.test.ts`.
const _valid = RegistrationDraft(
  correo: 'ana@example.com',
  contrasena: 'Clave-segura-123',
  confirmacion: 'Clave-segura-123',
  nombres: 'Ana María',
  apellidos: 'Pérez Tapia',
  fechaNacimiento: '1990-04-01',
  telefono: '+593999999999',
  aceptaTerminos: true,
);

RegistrationDraft _with({
  String? correo,
  String? contrasena,
  String? confirmacion,
  String? nombres,
  String? fechaNacimiento,
  String? telefono,
  bool? aceptaTerminos,
}) => RegistrationDraft(
  correo: correo ?? _valid.correo,
  contrasena: contrasena ?? _valid.contrasena,
  confirmacion: confirmacion ?? _valid.confirmacion,
  nombres: nombres ?? _valid.nombres,
  apellidos: _valid.apellidos,
  fechaNacimiento: fechaNacimiento ?? _valid.fechaNacimiento,
  telefono: telefono ?? _valid.telefono,
  aceptaTerminos: aceptaTerminos ?? _valid.aceptaTerminos,
);

void main() {
  setUpAll(initTime);

  test('acepta un registro completo y válido', () {
    expect(validateRegistration(_valid), isEmpty);
  });

  test('el teléfono es opcional pero internacional si se da', () {
    expect(validateRegistration(_with(telefono: '')), isEmpty);
    final errors = validateRegistration(_with(telefono: '0999999999'));
    expect(errors.keys, ['telefono']);
    expect(errors['telefono'], contains('formato internacional'));
  });

  test('la contraseña pide 10+ caracteres, letra y número, repetida igual', () {
    String? of(String pass, [String? again]) => validateRegistration(
      _with(contrasena: pass, confirmacion: again ?? pass),
    )['contrasena'];

    expect(of('corta1'), contains('al menos 10'));
    expect(of('soloLetrasLargas'), contains('número'));
    expect(of('12345678901'), contains('letra'));
    expect(of('a1' * 70), contains('como máximo 128'));
    final mismatch = validateRegistration(
      _with(confirmacion: 'Otra-clave-456'),
    );
    expect(mismatch.keys, ['confirmacion']);
    expect(mismatch['confirmacion'], contains('no coinciden'));
    expect(
      validateRegistration(_with(confirmacion: ''))['confirmacion'],
      'Repite tu contraseña.',
    );
  });

  test('exige aceptar los términos', () {
    final errors = validateRegistration(_with(aceptaTerminos: false));
    expect(errors.keys, ['aceptaTerminos']);
    expect(errors['aceptaTerminos'], contains('aceptar'));
  });

  test('el correo y el nombre son obligatorios y válidos', () {
    expect(
      validateRegistration(_with(correo: ''))['correo'],
      'Ingresa tu correo.',
    );
    expect(
      validateRegistration(_with(correo: 'sin-arroba'))['correo'],
      'Ingresa un correo válido.',
    );
    expect(
      validateRegistration(_with(nombres: '  '))['nombres'],
      'Ingresa tus nombres.',
    );
  });

  test('exige mayoría de edad y una fecha de nacimiento plausible', () {
    // «Hoy» es el día de Ecuador, no el de la máquina: CI corre en UTC.
    final today = todayEcuador().split('-');
    String years(int n) => '${int.parse(today[0]) - n}-${today[1]}-${today[2]}';

    expect(validateRegistration(_with(fechaNacimiento: years(18))), isEmpty);
    expect(
      validateRegistration(
        _with(fechaNacimiento: years(17)),
      )['fechaNacimiento'],
      contains('mayor de 18'),
    );
    expect(
      validateRegistration(_with(fechaNacimiento: '')),
      contains('fechaNacimiento'),
    );
    expect(
      validateRegistration(_with(fechaNacimiento: '1850-01-01')),
      contains('fechaNacimiento'),
    );
    expect(
      validateRegistration(
        _with(fechaNacimiento: '2001-02-31'),
      )['fechaNacimiento'],
      'Ingresa una fecha válida.',
    );
  });

  test('calcula los años cumplidos', () {
    expect(ageOn('2000-06-15', DateTime.utc(2026, 6, 14, 17)), 25);
    expect(ageOn('2000-06-15', DateTime.utc(2026, 6, 15, 17)), 26);
    // 2026-06-16T02:00Z todavía es el 15 en Ecuador (UTC-5).
    expect(ageOn('2000-06-16', DateTime.utc(2026, 6, 16, 2)), 25);
  });

  test('solo se siguen rutas internas', () {
    expect(safeInternalPath('/mis-ordenes'), '/mis-ordenes');
    expect(safeInternalPath('//evil.com'), isNull);
    expect(safeInternalPath('https://evil.com'), isNull);
    expect(safeInternalPath(null), isNull);
  });
}
