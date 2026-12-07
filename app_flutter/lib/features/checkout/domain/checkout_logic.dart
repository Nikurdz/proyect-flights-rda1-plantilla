import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/api/request_resilience.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/util/uuid.dart';
import 'package:ram_alliance_app/features/search/domain/search_params.dart';

enum CheckoutStep { pasajeros, facturacion, condiciones, pago }

class CheckoutStepInfo {
  const CheckoutStepInfo(this.id, this.label, this.title);

  final CheckoutStep id;

  /// Nombre corto para el indicador de pasos.
  final String label;

  /// Título completo de la página.
  final String title;
}

const checkoutSteps = <CheckoutStepInfo>[
  CheckoutStepInfo(CheckoutStep.pasajeros, 'Pasajeros', 'Pasajeros y contacto'),
  CheckoutStepInfo(
    CheckoutStep.facturacion,
    'Facturación',
    'Datos de facturación',
  ),
  CheckoutStepInfo(
    CheckoutStep.condiciones,
    'Condiciones',
    'Condiciones del viaje',
  ),
  CheckoutStepInfo(CheckoutStep.pago, 'Pago', 'Pago'),
];

/// URL de resultados que repite la búsqueda de la que salió esta oferta,
/// reconstruida desde la propia oferta: volver nunca pierde origen, fechas ni
/// pasajeros.
String resultsPathFromOffer(OfertaView? oferta) {
  final legs = oferta?.trayectos ?? const <TrayectoOferta>[];
  if (legs.isEmpty) return '/';
  final c = oferta!.pasajeros;
  return buildSearchPath(
    origin: legs.first.origen,
    destination: legs.first.destino,
    outbound: ecuadorDay(legs.first.salida),
    inbound: legs.length > 1 ? ecuadorDay(legs.last.salida) : null,
    trip: legs.length > 1 ? 'RT' : 'OW',
    passengers: PassengerCounts(
      adt: c.adultos == 0 ? 1 : c.adultos,
      yth: c.jovenes,
      chd: c.ninos,
      inf: c.infantes,
    ),
  );
}

/// "Pasajero 2 · Niño": lo que ve el viajero en lugar de los ids de la API.
String passengerTitle(int ordinal, String tipo) =>
    'Pasajero $ordinal · ${passengerTypeLabel(tipo)}';

/// "14:35": la hora (Ecuador) hasta la que se retienen los asientos.
String holdUntil(OfertaView? oferta) {
  final until = oferta?.venceEn;
  return until == null || until.isEmpty ? '' : formatTime(until);
}

/// Hay retención mientras la oferta no esté vencida, cancelada ni pagada.
bool hasActiveHold(OfertaView? oferta) =>
    oferta != null &&
    !const ['VENCIDA', 'CANCELADA', 'PAGADA'].contains(oferta.estado);

/// El pasajero cuyos datos se pueden reutilizar como comprador: solo en
/// memoria durante el checkout, nunca se guarda.
class Titular {
  const Titular({
    required this.nombres,
    required this.apellidos,
    this.documentoTipo,
    this.documentoNumero,
  });

  final String nombres;
  final String apellidos;

  /// `PASSPORT` o `NATIONAL_ID`.
  final String? documentoTipo;
  final String? documentoNumero;
}

/// Una clave de idempotencia por intento de pago: reintentar **el mismo** pago
/// tras un fallo de red la reutiliza (no puede cobrar dos veces); otra tarjeta
/// u otro plan es otro intento y estrena clave.
class PaymentAttempt {
  PaymentAttempt({String Function()? newKey})
    : _newKey = newKey ?? generateUuid {
    _key = _newKey();
  }

  final String Function() _newKey;
  late String _key;
  String _signature = '';

  /// La clave del intento actual; si la tarjeta o el plan cambiaron, estrena una.
  String keyFor({
    required String token,
    required String marca,
    required int cuotas,
  }) {
    final signature = '$token|$marca|$cuotas';
    if (signature != _signature) {
      _key = _newKey();
      _signature = signature;
    }
    return _key;
  }

  /// Un pago rechazado es un resultado guardado de ese intento: el siguiente
  /// necesita clave nueva.
  void reset() {
    _key = _newKey();
    _signature = '';
  }
}

/// Texto del contador: 899 -> "14:59".
String formatCountdown(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final m = (s ~/ 60).toString().padLeft(2, '0');
  final r = (s % 60).toString().padLeft(2, '0');
  return '$m:$r';
}

/// Cómo terminó una compra fallida, para decidir qué mostrar y qué clave usar.
enum PurchaseFailure {
  /// 401: el token venció. La compra pudo haberse completado.
  session,

  /// Red, 5xx, 429 o petición en curso tras los reintentos: el pago puede
  /// seguir procesándose. Reintentar reutiliza la misma clave.
  transient,

  /// Rechazo de negocio (402, fraude, precio, asientos…): intento nuevo.
  permanent,
}

/// Clasifica el error de `POST …/compra`.
PurchaseFailure classifyPurchaseError(Object error) {
  if (error is! ProblemDetails) return PurchaseFailure.transient;
  if (error.status == 401) return PurchaseFailure.session;
  // Un resultado de negocio guardado manda aunque venga con estado 5xx.
  if (error.code == 'ISSUANCE_FAILED_COMPENSATED' || error.status == 402) {
    return PurchaseFailure.permanent;
  }
  if (isRequestInProgress(error.status, error.code, error.title) ||
      error.status == 429 ||
      error.status >= 500) {
    return PurchaseFailure.transient;
  }
  return PurchaseFailure.permanent;
}
