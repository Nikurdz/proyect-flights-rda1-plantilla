import 'package:ram_alliance_app/core/time/ecuador_time.dart';

final _e164 = RegExp(r'^\+[1-9]\d{6,14}$');
final _emailShape = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final _ymd = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Edad mínima para crear una cuenta (términos de uso).
const minAge = 18;

/// Años cumplidos entre una fecha de nacimiento (AAAA-MM-DD) y un instante de
/// referencia, contados sobre el día de Ecuador de ese instante.
int ageOn(String birthDate, [DateTime? reference]) {
  final birth = birthDate.split('-').map(int.parse).toList();
  final today = ecuadorDay(
    (reference ?? DateTime.now()).toUtc().toIso8601String(),
  ).split('-').map(int.parse).toList();
  var age = today[0] - birth[0];
  final hadBirthday =
      today[1] > birth[1] || (today[1] == birth[1] && today[2] >= birth[2]);
  if (!hadBirthday) age -= 1;
  return age;
}

/// Un día AAAA-MM-DD que existe en el calendario.
bool isRealDay(String value) {
  if (!_ymd.hasMatch(value)) return false;
  final p = value.split('-').map(int.parse).toList();
  final d = DateTime.utc(p[0], p[1], p[2]);
  return d.year == p[0] && d.month == p[1] && d.day == p[2];
}

/// Lo que recoge el formulario de registro.
class RegistrationDraft {
  const RegistrationDraft({
    this.correo = '',
    this.contrasena = '',
    this.confirmacion = '',
    this.nombres = '',
    this.apellidos = '',
    this.fechaNacimiento = '',
    this.telefono = '',
    this.aceptaTerminos = false,
    this.consentimientoMarketing = false,
  });

  final String correo;
  final String contrasena;
  final String confirmacion;
  final String nombres;
  final String apellidos;
  final String fechaNacimiento;
  final String telefono;
  final bool aceptaTerminos;
  final bool consentimientoMarketing;
}

/// Las mismas reglas que la API (la persona se entera antes de enviar) más ser
/// mayor de edad, que exigen los términos de uso. Devuelve el primer error de
/// cada campo (clave = nombre del campo); vacío si todo está bien.
Map<String, String> validateRegistration(RegistrationDraft d, {DateTime? now}) {
  final errors = <String, String>{};

  final correo = d.correo.trim();
  if (correo.isEmpty) {
    errors['correo'] = 'Ingresa tu correo.';
  } else if (!_emailShape.hasMatch(correo)) {
    errors['correo'] = 'Ingresa un correo válido.';
  } else if (correo.length > 150) {
    errors['correo'] = 'Es demasiado largo.';
  }

  final pass = d.contrasena;
  if (pass.length < 10) {
    errors['contrasena'] = 'Usa al menos 10 caracteres.';
  } else if (pass.length > 128) {
    errors['contrasena'] = 'Usa como máximo 128 caracteres.';
  } else if (!RegExp('[A-Za-z]').hasMatch(pass)) {
    errors['contrasena'] = 'Incluye al menos una letra.';
  } else if (!RegExp(r'\d').hasMatch(pass)) {
    errors['contrasena'] = 'Incluye al menos un número.';
  }

  if (d.confirmacion.isEmpty) {
    errors['confirmacion'] = 'Repite tu contraseña.';
  } else if (d.contrasena != d.confirmacion) {
    errors['confirmacion'] = 'Las contraseñas no coinciden.';
  }

  final nombres = d.nombres.trim();
  if (nombres.isEmpty) {
    errors['nombres'] = 'Ingresa tus nombres.';
  } else if (nombres.length > 100) {
    errors['nombres'] = 'Es demasiado largo.';
  }

  final apellidos = d.apellidos.trim();
  if (apellidos.isEmpty) {
    errors['apellidos'] = 'Ingresa tus apellidos.';
  } else if (apellidos.length > 100) {
    errors['apellidos'] = 'Es demasiado largo.';
  }

  final birth = d.fechaNacimiento;
  if (birth.isEmpty) {
    errors['fechaNacimiento'] = 'Ingresa tu fecha de nacimiento.';
  } else if (!isRealDay(birth)) {
    errors['fechaNacimiento'] = 'Ingresa una fecha válida.';
  } else if (ageOn(birth, now) < minAge) {
    errors['fechaNacimiento'] =
        'Debes ser mayor de $minAge años para crear una cuenta.';
  } else if (ageOn(birth, now) > 120) {
    errors['fechaNacimiento'] = 'Revisa la fecha de nacimiento.';
  }

  final telefono = d.telefono.trim();
  if (telefono.isNotEmpty && !_e164.hasMatch(telefono)) {
    errors['telefono'] =
        'Usa el formato internacional, por ejemplo +593999999999.';
  }

  if (!d.aceptaTerminos) {
    errors['aceptaTerminos'] =
        'Debes aceptar los términos y la política de privacidad.';
  }
  return errors;
}

/// Solo se siguen rutas del mismo sitio tras iniciar sesión (un enlace armado
/// no puede mandar a la persona a otro lado). `null` si no sirve.
String? safeInternalPath(String? value) =>
    value != null && value.startsWith('/') && !value.startsWith('//')
    ? value
    : null;
