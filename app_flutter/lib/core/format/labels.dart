/// Textos en español de los códigos que envía la API.
library;

const _passengerType = {
  'ADULT': 'Adulto',
  'YOUTH': 'Joven',
  'CHILD': 'Niño',
  'INFANT': 'Infante',
};

const _fareFamily = {'BASIC': 'Basic', 'LIGHT': 'Light', 'FULL': 'Full'};

String passengerTypeLabel(String type) => _passengerType[type] ?? 'Pasajero';

String fareFamilyLabel(String code) => _fareFamily[code] ?? code;

/// 110 -> «1 h 50 min»; 120 -> «2 h»; 45 -> «45 min»; 0 -> «0 min».
String formatDuration(int minutes) {
  if (minutes <= 0) return '0 min';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '$m min';
  return m == 0 ? '$h h' : '$h h $m min';
}

/// Países que ofrece el formulario de pasajeros (código, nombre).
const passengerCountries = <String, String>{
  'EC': 'Ecuador',
  'CO': 'Colombia',
  'US': 'Estados Unidos',
  'ES': 'España',
  'MX': 'México',
  'PE': 'Perú',
  'CL': 'Chile',
  'AR': 'Argentina',
  'PA': 'Panamá',
  'BR': 'Brasil',
  'CA': 'Canadá',
  'FR': 'Francia',
  'DE': 'Alemania',
  'GB': 'Reino Unido',
};

/// "Ecuador" desde "EC"; el propio código si no se conoce.
String countryName(String code) =>
    passengerCountries[code.toUpperCase()] ?? code;

/// Estado de un billete tal como lo informa la verificación pública.
String ticketStateLabel(String? state) => switch (state) {
  'ISSUED' => 'Emitido',
  'VOIDED' => 'Anulado',
  'REFUNDED' => 'Reembolsado',
  'FAILED' => 'No emitido',
  _ => 'En proceso',
};

enum OrderStatusTone { success, warning, danger, outline }

enum OrderStatusIcon { ok, plane, clock, alert }

/// Estado de una orden como lo lee el viajero: tono, icono y qué pasa después.
({OrderStatusTone tone, OrderStatusIcon icon, String next}) orderStatusInfo(
  String status,
) {
  switch (status) {
    case 'EMITIDA':
    case 'MODIFICADA':
      return (
        tone: OrderStatusTone.success,
        icon: OrderStatusIcon.ok,
        next: 'Tus billetes están listos.',
      );
    case 'EN_VIAJE':
      return (
        tone: OrderStatusTone.success,
        icon: OrderStatusIcon.plane,
        next: 'Tu viaje está en curso.',
      );
    case 'COMPLETADA':
      return (
        tone: OrderStatusTone.outline,
        icon: OrderStatusIcon.ok,
        next: 'Viaje realizado.',
      );
    case 'PENDIENTE_PAGO':
    case 'PAGO_EN_VERIFICACION':
    case 'PAGADA':
      return (
        tone: OrderStatusTone.warning,
        icon: OrderStatusIcon.clock,
        next: 'Estamos confirmando tu pago. Vuelve a revisar en unos minutos.',
      );
    case 'DEVOLUCION_EN_CURSO':
      return (
        tone: OrderStatusTone.warning,
        icon: OrderStatusIcon.clock,
        next: 'Tu reembolso está en proceso.',
      );
    case 'REEMBOLSADA':
      return (
        tone: OrderStatusTone.outline,
        icon: OrderStatusIcon.ok,
        next: 'Te devolvimos el pago.',
      );
    case 'FALLIDA_COMPENSADA':
      return (
        tone: OrderStatusTone.danger,
        icon: OrderStatusIcon.alert,
        next: 'No pudimos emitir tus billetes y no se te cobró.',
      );
    case 'EXPIRADA':
      return (
        tone: OrderStatusTone.danger,
        icon: OrderStatusIcon.alert,
        next: 'La reserva venció sin pago. Busca el vuelo de nuevo.',
      );
    default:
      return (
        tone: OrderStatusTone.outline,
        icon: OrderStatusIcon.clock,
        next: 'Tu orden está en proceso.',
      );
  }
}
