/// Validación del alta de usuarios del back office. Portada de `newUserSchema`
/// en `frontend/src/features/admin/admin-schemas.ts`: mismos textos y límites.
library;

import 'package:ram_alliance_app/core/time/ecuador_time.dart';

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final _e164 = RegExp(r'^\+[1-9]\d{6,14}$');
final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// AAAA-MM-DD que existe en el calendario (el 31 de febrero no).
bool _realDay(String value) {
  if (!_day.hasMatch(value)) return false;
  final p = value.split('-').map(int.parse).toList();
  final d = DateTime.utc(p[0], p[1], p[2]);
  return d.year == p[0] && d.month == p[1] && d.day == p[2];
}

class NewUserDraft {
  const NewUserDraft({
    this.nombres = '',
    this.apellidos = '',
    this.correo = '',
    this.contrasena = '',
    this.fechaNacimiento = '',
    this.telefono = '',
    this.esAdmin = false,
  });

  final String nombres;
  final String apellidos;
  final String correo;
  final String contrasena;

  /// AAAA-MM-DD.
  final String fechaNacimiento;
  final String telefono;
  final bool esAdmin;

  /// Los roles del usuario nuevo: siempre cliente, y administrador si se pide.
  List<String> get roles => esAdmin ? ['CUSTOMER', 'ADMIN'] : ['CUSTOMER'];
}

/// `campo -> mensaje`; vacío = válido. [today] es el día de hoy (AAAA-MM-DD).
Map<String, String> validateNewUser(NewUserDraft d, {String? today}) {
  final e = <String, String>{};
  final correo = d.correo.trim();
  if (correo.isEmpty) {
    e['correo'] = 'Ingresa el correo.';
  } else if (!_email.hasMatch(correo)) {
    e['correo'] = 'Ingresa un correo válido.';
  } else if (correo.length > 150) {
    e['correo'] = 'Es demasiado largo.';
  }
  final pass = d.contrasena;
  if (pass.length < 10) {
    e['contrasena'] = 'Usa al menos 10 caracteres.';
  } else if (pass.length > 128) {
    e['contrasena'] = 'Usa como máximo 128 caracteres.';
  } else if (!RegExp('[A-Za-z]').hasMatch(pass)) {
    e['contrasena'] = 'Incluye al menos una letra.';
  } else if (!RegExp(r'\d').hasMatch(pass)) {
    e['contrasena'] = 'Incluye al menos un número.';
  }
  final nombres = d.nombres.trim();
  if (nombres.isEmpty) {
    e['nombres'] = 'Ingresa los nombres.';
  } else if (nombres.length > 100) {
    e['nombres'] = 'Es demasiado largo.';
  }
  final apellidos = d.apellidos.trim();
  if (apellidos.isEmpty) {
    e['apellidos'] = 'Ingresa los apellidos.';
  } else if (apellidos.length > 100) {
    e['apellidos'] = 'Es demasiado largo.';
  }
  final born = d.fechaNacimiento;
  if (born.isEmpty) {
    e['fechaNacimiento'] = 'Ingresa la fecha de nacimiento.';
  } else if (!_realDay(born)) {
    e['fechaNacimiento'] = 'Ingresa una fecha válida.';
  } else if (born.compareTo(today ?? todayEcuador()) >= 0) {
    e['fechaNacimiento'] = 'La fecha de nacimiento debe ser pasada.';
  }
  final tel = d.telefono.trim();
  if (tel.isNotEmpty && !_e164.hasMatch(tel)) {
    e['telefono'] = 'Usa el formato internacional, por ejemplo +593999999999.';
  }
  return e;
}

/// Las páginas de la lista: 25 por página.
const usuariosPageSize = 25;

/// Un administrador no puede quitarse a sí mismo el rol: el botón se bloquea
/// y la API responde 409 `LAST_ADMIN` si se intenta igual.
bool puedeQuitarseElRol({required bool esAdmin, required bool esUnoMismo}) =>
    !(esAdmin && esUnoMismo);
