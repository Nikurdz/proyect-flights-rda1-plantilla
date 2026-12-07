import 'package:ram_alliance_app/core/api/models/monto.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/money/money.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/features/account/domain/registration_rules.dart'
    show isRealDay;

/// Cuántas experiencias trae cada página del catálogo.
const experienciasPage = 12;

/// Máximo de personas por reserva.
const maxPersonas = 10;

/// Países de la facturación de una experiencia (código, nombre).
const paisesFiscales = <String, String>{
  'EC': 'Ecuador',
  'CO': 'Colombia',
  'US': 'Estados Unidos',
  'ES': 'España',
  'MX': 'México',
  'PE': 'Perú',
  'CL': 'Chile',
  'AR': 'Argentina',
};

/// Texto y tono de una reserva de experiencia (`lib/experiencias.ts`).
enum EstadoTono { success, outline, danger, secondary, warning }

({String label, EstadoTono tone}) estadoReserva(String estado) =>
    switch (estado) {
      'PENDIENTE' => (label: 'Pendiente', tone: EstadoTono.warning),
      'CONFIRMADA' => (label: 'Confirmada', tone: EstadoTono.success),
      'CANCELADA' => (label: 'Cancelada', tone: EstadoTono.outline),
      'FALLIDA_COMPENSADA' => (
        label: 'No realizada (sin cobro)',
        tone: EstadoTono.danger,
      ),
      _ => (label: 'En proceso', tone: EstadoTono.secondary),
    };

/// La insignia de la reserva en el diseño (como `estadoReservaVariant`):
/// «pendiente» y los estados desconocidos van en dorado.
EstadoTono estadoReservaTono(String estado) => switch (estado) {
  'CONFIRMADA' => EstadoTono.success,
  'CANCELADA' => EstadoTono.outline,
  'FALLIDA_COMPENSADA' => EstadoTono.danger,
  _ => EstadoTono.secondary,
};

/// Solo se ofrece cancelar una reserva confirmada con cancelación gratuita.
bool puedeCancelarReserva(String estado, {required bool? cancelacionGratis}) =>
    estado == 'CONFIRMADA' && (cancelacionGratis ?? false);

/// Reserva confirmada que no se cancela gratis: la pantalla lo dice en lugar de
/// ofrecer el botón.
bool sinCancelacionGratis(String estado, {required bool? cancelacionGratis}) =>
    estado == 'CONFIRMADA' && cancelacionGratis != true;

const textoSinCancelacionGratis =
    'Esta experiencia no admite cancelación gratuita';

/// Total que se muestra antes de pagar: precio por persona por personas, en
/// centavos enteros (sin desvíos de coma flotante).
Monto totalEstimado(Monto precio, int cantidad) {
  final each = Money.tryParse(precio.monto, currency: precio.moneda);
  if (each == null) return Monto(moneda: precio.moneda);
  final total = each.minor * cantidad;
  return Monto(
    moneda: precio.moneda,
    monto: Money(total, currency: precio.moneda).toDecimalString(),
  );
}

final _hora = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
final _emailShape = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final _taxId = RegExp(r'^[A-Za-z0-9.-]{3,30}$');

/// Lo que se escribe en el formulario de reserva (la tarjeta se valida aparte
/// y su número nunca llega aquí).
class ReservaDraft {
  const ReservaDraft({
    this.fecha = '',
    this.hora = '',
    this.cantidad = '1',
    this.nombre = '',
    this.correo = '',
    this.tipoIdentificacion = '',
    this.numeroIdentificacion = '',
    this.razonSocial = '',
    this.direccion = '',
    this.pais = 'EC',
  });

  final String fecha;
  final String hora;

  /// Tal como se escribió: puede no ser un número.
  final String cantidad;
  final String nombre;
  final String correo;
  final String tipoIdentificacion;
  final String numeroIdentificacion;
  final String razonSocial;
  final String direccion;
  final String pais;
}

/// Las reglas de `reservaSchema`: el primer error de cada campo (clave = campo).
Map<String, String> validateReserva(ReservaDraft d, {DateTime? now}) {
  final e = <String, String>{};

  if (d.fecha.isEmpty) {
    e['fecha'] = 'Elige la fecha de la experiencia.';
  } else if (!isRealDay(d.fecha)) {
    e['fecha'] = 'Ingresa una fecha válida.';
  } else if (d.fecha.compareTo(todayEcuador(now)) < 0) {
    e['fecha'] = 'La fecha no puede ser pasada.';
  }

  final hora = d.hora.trim();
  if (hora.isNotEmpty && !_hora.hasMatch(hora)) {
    e['hora'] = 'Usa el formato HH:MM, por ejemplo 10:30.';
  }

  final cantidad = d.cantidad.trim();
  final n = num.tryParse(cantidad);
  if (cantidad.isEmpty || n == null || n.isNaN) {
    e['cantidad'] = 'Indica cuántas personas.';
  } else if (n != n.truncate()) {
    e['cantidad'] = 'Usa un número entero.';
  } else if (n < 1) {
    e['cantidad'] = 'Mínimo 1 persona.';
  } else if (n > maxPersonas) {
    e['cantidad'] = 'Máximo $maxPersonas personas por reserva.';
  }

  final nombre = d.nombre.trim();
  if (nombre.length < 2) {
    e['nombre'] = 'Ingresa tu nombre completo.';
  } else if (nombre.length > 150) {
    e['nombre'] = 'Es demasiado largo.';
  }

  final correo = d.correo.trim();
  if (correo.isEmpty) {
    e['correo'] = 'Ingresa tu correo.';
  } else if (!_emailShape.hasMatch(correo)) {
    e['correo'] = 'Ingresa un correo válido.';
  } else if (correo.length > 150) {
    e['correo'] = 'Es demasiado largo.';
  }

  if (d.tipoIdentificacion.isEmpty) {
    e['tipoIdentificacion'] = 'Selecciona el tipo de identificación.';
  }

  final numero = d.numeroIdentificacion.trim();
  if (numero.length < 3) {
    e['numeroIdentificacion'] = 'Ingresa el número de identificación fiscal.';
  } else if (!_taxId.hasMatch(numero)) {
    e['numeroIdentificacion'] =
        'Usa solo letras, números, punto o guion (máximo 30).';
  }

  final razon = d.razonSocial.trim();
  if (razon.length < 2) {
    e['razonSocial'] = 'Ingresa el nombre o razón social.';
  } else if (razon.length > 200) {
    e['razonSocial'] = 'Es demasiado largo.';
  }

  final direccion = d.direccion.trim();
  if (direccion.length < 3) {
    e['direccion'] = 'Ingresa la dirección fiscal.';
  } else if (direccion.length > 250) {
    e['direccion'] = 'Es demasiado larga.';
  }

  if (d.pais.length < 2) e['pais'] = 'Selecciona el país fiscal.';
  return e;
}

/// Comprueba el número fiscal contra el patrón de su tipo, como lo publica el
/// mercado. Manda el servidor; un patrón ilegible nunca bloquea (`null` = sin
/// queja).
String? validateTaxId(String numero, String? patron) {
  if (patron == null || patron.isEmpty) return null;
  try {
    return RegExp('^(?:$patron)\$').hasMatch(numero)
        ? null
        : 'El número no corresponde al tipo de identificación elegido.';
  } on FormatException {
    return null;
  }
}

/// Resultados que el servidor guarda bajo la `Idempotency-Key` (pago rechazado,
/// reserva compensada) o que invalidan el intento (precio cambiado): después de
/// uno, un intento nuevo necesita una clave nueva.
bool consumesKey(Object? error) =>
    error is ProblemDetails &&
    (error.status == 402 ||
        error.code == 'EXTERNAL_RESERVATION_FAILED_COMPENSATED' ||
        error.code == 'PRICE_CHANGED');

/// Texto propio de los fallos conocidos de una reserva.
String? reservaErrorMessage(Object? error) {
  if (error is! ProblemDetails) return null;
  switch (error.code) {
    case 'EXTERNAL_RESERVATION_FAILED_COMPENSATED':
      return 'El proveedor no pudo confirmar la experiencia y no se te cobró '
          'nada. Puedes intentarlo de nuevo o elegir otra fecha.';
    case 'PRICE_CHANGED':
      return 'El precio de la experiencia cambió. Revisa el nuevo total y '
          'vuelve a reservar: no se te cobró.';
    case 'NOT_FOUND':
      return 'Esta experiencia ya no está disponible.';
  }
  return null;
}

/// Texto propio de los fallos conocidos al cancelar.
String? cancelErrorMessage(Object? error) {
  if (error is! ProblemDetails) return null;
  switch (error.code) {
    case 'EXTERNAL_RESERVATION_NOT_REFUNDABLE':
      return 'Esta experiencia no admite cancelación gratuita, por eso no se '
          'puede cancelar aquí.';
    case 'PROVIDER_DISABLED':
    case 'PROVIDER_UNAVAILABLE':
      return 'El proveedor no puede atender la cancelación ahora. No cambió '
          'nada: inténtalo más tarde.';
    case 'INVALID_STATE_TRANSITION':
      return 'Esta reserva ya no se puede cancelar en su estado actual. '
          'Actualiza la lista.';
  }
  return null;
}
