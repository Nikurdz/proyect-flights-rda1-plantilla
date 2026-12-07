/// Un campo inválido tal como lo envía la API (`invalidParams`).
class InvalidParam {
  const InvalidParam({required this.name, required this.reason});

  factory InvalidParam.fromJson(Map<String, dynamic> json) => InvalidParam(
    name: json['name']?.toString() ?? '',
    reason: json['reason']?.toString() ?? '',
  );

  final String name;
  final String reason;
}

/// Un problema de campo listo para mostrar: etiqueta y motivo en español.
class FieldProblem {
  const FieldProblem({
    required this.name,
    required this.label,
    required this.reason,
  });

  final String name;
  final String label;
  final String reason;
}

/// Error de la API (`application/problem+json`) o de red, ya traducido.
///
/// El `detail` del backend está en inglés y es para desarrolladores: nunca se
/// muestra a las personas, solo [message].
class ProblemDetails implements Exception {
  ProblemDetails({
    required this.status,
    String? code,
    this.title,
    this.detail,
    this.invalidParams = const [],
    this.correlationId,
  }) : code = code ?? 'UNKNOWN_ERROR';

  /// Construye el error desde el cuerpo JSON (si lo hay) y el estado HTTP.
  factory ProblemDetails.fromPayload(
    Object? payload, {
    required int status,
    String? correlationId,
  }) {
    final map = payload is Map<String, dynamic>
        ? payload
        : const <String, dynamic>{};
    final rawParams = map['invalidParams'];
    final params = <FieldProblem>[];
    if (rawParams is List) {
      for (final item in rawParams) {
        if (item is Map<String, dynamic>) {
          params.add(_toFieldProblem(InvalidParam.fromJson(item)));
        }
      }
    }
    return ProblemDetails(
      status: status,
      code: map['code'] is String ? map['code'] as String : null,
      title: map['title'] is String ? map['title'] as String : null,
      detail: map['detail'] is String ? map['detail'] as String : null,
      invalidParams: params,
      correlationId: correlationId,
    );
  }

  /// Sin respuesta del servidor (red caída, DNS, CORS, tiempo agotado).
  factory ProblemDetails.unavailable() =>
      ProblemDetails(status: 503, code: 'SERVICE_UNAVAILABLE');

  final int status;
  final String code;
  final String? title;
  final String? detail;
  final List<FieldProblem> invalidParams;
  final String? correlationId;

  /// Mensaje claro en español para la persona.
  String get message => friendlyErrorMessage(code, status);

  @override
  String toString() => 'ProblemDetails($status $code)';
}

RegExp _re(String source) => RegExp(source, caseSensitive: false);

final List<(RegExp, String)> _fieldLabels = [
  (_re('baseUrl'), 'URL base'),
  (_re(r'nombre$'), 'Nombre'),
  (_re('cantidad'), 'Personas'),
  (_re('correo|email'), 'Correo electrónico'),
  (_re('contrasena|password'), 'Contraseña'),
  (_re('nombres|firstname'), 'Nombres'),
  (_re('apellidos?|lastname'), 'Apellidos'),
  (_re('fechaNacimiento|birthdate'), 'Fecha de nacimiento'),
  (_re('telefono|phone'), 'Teléfono'),
  (_re('documento.*numero|documentnumber'), 'Número de documento'),
  (_re('documento.*vencimiento|documentexpiry'), 'Vencimiento del documento'),
  (_re('documento.*tipo|documenttype'), 'Tipo de documento'),
  (_re('nacionalidad|nationality'), 'Nacionalidad'),
  (_re('genero|gender'), 'Género'),
  (_re('numeroIdentificacion'), 'Número de identificación'),
  (_re('tipoIdentificacion'), 'Tipo de identificación'),
  (_re('razonSocial'), 'Nombre o razón social'),
  (_re('direccion'), 'Dirección'),
  (_re('pais'), 'País'),
  (_re('aceptaTerminos'), 'Aceptación de términos'),
  (_re('versionTerminos|versionCondiciones'), 'Aceptación de condiciones'),
  (_re('cuotas'), 'Cuotas'),
  (_re('marca'), 'Marca de la tarjeta'),
  (_re('token|medio'), 'Medio de pago'),
  (_re('origin|origen'), 'Origen'),
  (_re('destination|destino'), 'Destino'),
  (_re('outbound|inbound|departuredate|fecha'), 'Fecha'),
  (_re('adt|chd|inf|pasajeros|passengers'), 'Pasajeros'),
  (_re('apellido'), 'Apellido'),
  (_re('numero'), 'Número de orden'),
  (_re('pnr'), 'Código de reserva'),
];

final List<(RegExp, String)> _reasonPatterns = [
  (
    _re('must not be in the future'),
    'La fecha de nacimiento no puede ser futura.',
  ),
  (
    _re(r'age \d+ at the last flight'),
    'El tipo de pasajero cambia antes del último vuelo según su edad.',
  ),
  (
    _re(r'age \d+ at the first flight'),
    'La edad el día del primer vuelo no corresponde al tipo de pasajero.',
  ),
  (
    _re('expires before the end of the trip'),
    'El documento vence antes de terminar el viaje.',
  ),
  (
    _re('required for international'),
    'El vencimiento es obligatorio en viajes internacionales.',
  ),
  (_re('not a valid Ecuadorian'), 'La cédula no es válida.'),
  (_re('email'), 'Ingresa un correo válido.'),
  (_re(r'at least|minimum|min\b|too short|10 char'), 'Es demasiado corto.'),
  (_re('at most|maximum|too long'), 'Es demasiado largo.'),
  (
    _re('letter and one number|one letter|one number'),
    'Debe incluir al menos una letra y un número.',
  ),
  (_re('past'), 'Debe ser una fecha pasada.'),
  (_re('future|not be in the past'), 'No puede ser una fecha pasada.'),
  (
    _re('required|must not be empty|should not be empty'),
    'Este dato es obligatorio.',
  ),
  (
    _re(r'E\.164|phone'),
    'Usa el formato internacional, por ejemplo +593999999999.',
  ),
  (_re('date|YYYY-MM-DD'), 'Ingresa una fecha válida.'),
  (_re('already|duplicate'), 'Este dato ya está registrado.'),
];

/// Etiqueta en español de un campo de la API.
String fieldLabel(String name) {
  for (final (pattern, label) in _fieldLabels) {
    if (pattern.hasMatch(name)) return label;
  }
  return 'Dato';
}

FieldProblem _toFieldProblem(InvalidParam param) {
  var reason = 'Revisa este dato.';
  for (final (pattern, text) in _reasonPatterns) {
    if (pattern.hasMatch(param.reason)) {
      reason = text;
      break;
    }
  }
  return FieldProblem(
    name: param.name,
    label: fieldLabel(param.name),
    reason: reason,
  );
}

const _sessionEnded =
    'Tu sesión terminó. Inicia sesión nuevamente para continuar.';
const _tooMany =
    'Hiciste muchas solicitudes seguidas. Espera un momento e intenta de nuevo.';

/// Mensajes claros en español según el código del problema.
String friendlyErrorMessage(String? code, [int status = 500]) {
  switch (code) {
    case 'VALIDATION_FAILED':
      return 'Algunos datos no son válidos. Revisa los campos señalados.';
    case 'UNAUTHORIZED':
      return _sessionEnded;
    case 'FORBIDDEN':
      return 'No tienes permiso para ver esta información.';
    case 'NOT_FOUND':
    case 'ORDER_NOT_FOUND':
      return 'No encontramos lo que buscas. Verifica los datos e intenta de nuevo.';
    case 'EMAIL_ALREADY_REGISTERED':
      return 'Este correo ya tiene una cuenta. Inicia sesión.';
    case 'INVALID_CREDENTIALS':
      return 'El correo o la contraseña no son correctos.';
    case 'ACCOUNT_LOCKED':
      return 'Por seguridad, tu cuenta quedó bloqueada unos minutos tras varios intentos fallidos. Intenta más tarde.';
    case 'TOO_MANY_ATTEMPTS':
    case 'RATE_LIMIT_EXCEEDED':
      return _tooMany;
    case 'MARKET_NOT_AVAILABLE':
      return 'La venta no está disponible en este momento.';
    case 'OFFER_EXPIRED':
    case 'QUOTE_EXPIRED':
      return 'El tiempo de tu reserva terminó. Haz una nueva búsqueda para continuar.';
    case 'OFFER_INCOMPLETE':
      return 'Faltan datos obligatorios antes de pagar.';
    case 'OFFER_NOT_PAYABLE':
      return 'Esta reserva ya no se puede pagar.';
    case 'PRICE_CHANGED':
      return 'El precio cambió. Revisa y acepta el nuevo total para continuar.';
    case 'CONDITIONS_VERSION_MISMATCH':
      return 'Las condiciones se actualizaron. Léelas y acéptalas de nuevo.';
    case 'SEAT_TAKEN':
      return 'Alguien más tomó uno de los asientos que elegiste (o el vuelo se llenó). No se te cobró: vuelve a Pasajeros y elige otro asiento.';
    case 'SEAT_CABIN_MISMATCH':
      return 'Uno de los asientos elegidos no existe en este vuelo. Elige otro.';
    case 'INFANT_SEAT_NOT_ALLOWED':
      return 'Los bebés que viajan en brazos no ocupan asiento.';
    case 'OFFER_NO_LONGER_AVAILABLE':
      return 'Ya no quedan cupos en este vuelo. Elige otro horario.';
    case 'PAYMENT_DECLINED':
      return 'El banco rechazó el pago. Tu reserva sigue vigente: prueba con otra tarjeta.';
    case 'PAYMENT_REJECTED_BY_FRAUD':
      return 'No pudimos aprobar el pago por seguridad. Prueba con otra tarjeta; si ya lo intentaste varias veces, empieza con una búsqueda nueva.';
    case 'PAYMENT_METHOD_NOT_ALLOWED':
      return 'Este medio de pago no está disponible para tu compra.';
    case 'ISSUANCE_FAILED_COMPENSATED':
      return 'No pudimos emitir tus boletos y no se te cobró. Intenta nuevamente.';
    case 'INVALID_STATE_TRANSITION':
    case 'BOOKING_NOT_CONFIRMED':
    case 'CONFLICT':
      return 'Esta operación ya no es posible en el estado actual. Actualiza la página e intenta de nuevo.';
    case 'LAST_ADMIN':
      return 'No se puede quitar el rol: debe quedar al menos un administrador y no puedes quitártelo a ti mismo.';
    case 'FLIGHT_IN_USE':
      return 'Este vuelo tiene reservas o retenciones y no se puede eliminar. Cancélalo en su lugar.';
    case 'PROVIDER_IN_USE':
      return 'Este proveedor ya vendió reservas y no se puede eliminar. Apágalo con el interruptor.';
    case 'PROVIDER_DISABLED':
      return 'El proveedor está apagado. Enciéndelo para continuar.';
    case 'PROVIDER_UNAVAILABLE':
      return 'El proveedor no responde por ahora. Inténtalo de nuevo en unos minutos.';
    case 'PROVIDER_ACTION_NOT_SUPPORTED':
      return 'Este tipo de proveedor no admite esa acción todavía.';
    case 'EXTERNAL_RESERVATION_FAILED_COMPENSATED':
      return 'No pudimos confirmar la experiencia con el proveedor y no se te cobró. Intenta de nuevo o elige otra fecha.';
    case 'EXTERNAL_RESERVATION_NOT_REFUNDABLE':
      return 'Esta experiencia no admite cancelación gratuita.';
    case 'SERVICE_UNAVAILABLE':
      return 'El servicio no responde por ahora. Intenta de nuevo en unos segundos.';
    case 'NOT_IMPLEMENTED':
      return 'Esta función aún no está disponible.';
    default:
      if (status == 401) return _sessionEnded;
      if (status == 404) return 'No encontramos lo que buscas.';
      if (status == 429) return _tooMany;
      if (status >= 500) {
        return 'Tuvimos un problema de nuestro lado. Intenta de nuevo en unos segundos.';
      }
      return 'No pudimos completar la operación. Revisa los datos e intenta de nuevo.';
  }
}
