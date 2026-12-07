/// Reglas puras de la consola de reservas (mostrador). Portadas de
/// `frontend/src/features/admin/reservas.ts`.
library;

import 'package:ram_alliance_app/features/admin/domain/admin_models.dart';

const canalLabels = <String, String>{
  'SOCIO': 'Socio (Booking)',
  'DIRECTO': 'Directo (web)',
};

const documentTypeLabels = <String, String>{
  'NATIONAL_ID': 'Cédula',
  'PASSPORT': 'Pasaporte',
};

String canalLabel(String canal) => canalLabels[canal] ?? canal;
String documentTypeLabel(String type) => documentTypeLabels[type] ?? type;

/// Estados de una reserva (`BookingStatus` del backend).
const estadosReserva = [
  'PENDING',
  'PENDING_PAYMENT',
  'TICKET_ISSUING',
  'CONFIRMED',
  'FAILED',
  'CHANGE_PENDING',
  'CANCELLATION_PENDING',
  'CANCELLED',
];

const bookingStatusLabels = <String, String>{
  'PENDING': 'Pendiente',
  'PENDING_PAYMENT': 'Pago pendiente',
  'TICKET_ISSUING': 'Emitiendo billetes',
  'CONFIRMED': 'Confirmada',
  'FAILED': 'Fallida',
  'CHANGE_PENDING': 'Cambio pendiente',
  'CANCELLATION_PENDING': 'Cancelación pendiente',
  'CANCELLED': 'Cancelada',
};

String bookingStatusLabel(String status) =>
    bookingStatusLabels[status] ?? status;

/// Defensivo: la API ya enmascara el documento, pero un número completo nunca
/// debe llegar a la pantalla.
String maskDocument(String value) {
  if (value.isEmpty) return '—';
  if (value.contains('*')) return value;
  return value.length <= 3
      ? '***'
      : '${'*' * (value.length - 3)}${value.substring(value.length - 3)}';
}

/// Lo que se escribe en la caja de búsqueda.
class ReservasSearchForm {
  const ReservasSearchForm({
    this.pnr = '',
    this.partnerOrderId = '',
    this.paymentReference = '',
    this.canal = '',
    this.documento = '',
    this.tipoDocumento = 'NATIONAL_ID',
    this.nacionalidad = 'EC',
    this.estado = '',
    this.desde = '',
    this.hasta = '',
  });

  final String pnr;
  final String partnerOrderId;
  final String paymentReference;
  final String canal;
  final String documento;
  final String tipoDocumento;
  final String nacionalidad;
  final String estado;
  final String desde;
  final String hasta;

  ReservasSearchForm copyWith({
    String? pnr,
    String? partnerOrderId,
    String? paymentReference,
    String? canal,
    String? documento,
    String? tipoDocumento,
    String? nacionalidad,
    String? estado,
    String? desde,
    String? hasta,
  }) => ReservasSearchForm(
    pnr: pnr ?? this.pnr,
    partnerOrderId: partnerOrderId ?? this.partnerOrderId,
    paymentReference: paymentReference ?? this.paymentReference,
    canal: canal ?? this.canal,
    documento: documento ?? this.documento,
    tipoDocumento: tipoDocumento ?? this.tipoDocumento,
    nacionalidad: nacionalidad ?? this.nacionalidad,
    estado: estado ?? this.estado,
    desde: desde ?? this.desde,
    hasta: hasta ?? this.hasta,
  );
}

final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Los filtros que se envían a la API: los vacíos se descartan y el documento
/// lleva su tipo y nacionalidad.
Map<String, String> toReservasFilters(ReservasSearchForm f) {
  final filters = <String, String>{};
  final pnr = f.pnr.trim().toUpperCase();
  if (pnr.isNotEmpty) filters['pnr'] = pnr;
  if (f.partnerOrderId.trim().isNotEmpty) {
    filters['partnerOrderId'] = f.partnerOrderId.trim();
  }
  if (f.paymentReference.trim().isNotEmpty) {
    filters['paymentReference'] = f.paymentReference.trim();
  }
  if (f.canal.isNotEmpty) filters['canal'] = f.canal;
  if (f.estado.isNotEmpty) filters['estado'] = f.estado;
  if (_day.hasMatch(f.desde)) filters['desde'] = f.desde;
  if (_day.hasMatch(f.hasta)) filters['hasta'] = f.hasta;
  if (f.documento.trim().isNotEmpty) {
    filters['documento'] = f.documento.trim();
    filters['tipoDocumento'] = f.tipoDocumento;
    final nat = f.nacionalidad.trim();
    filters['nacionalidad'] = (nat.isEmpty ? 'EC' : nat).toUpperCase();
  }
  return filters;
}

/// El desglose de una reserva; una API antigua sin `importes` cae al total.
ReservaImportes importesOf(AdminReserva b) =>
    b.importes ??
    ReservaImportes(moneda: b.total.currency, total: b.total.total);

/// Un pasajero que aparece en más de una reserva de la lista: la misma persona,
/// un solo `travellerId`.
class SharedTraveller {
  SharedTraveller({
    required this.travellerId,
    required this.nombre,
    required this.documento,
    required this.tipoDocumento,
  });

  final String travellerId;
  final String nombre;
  final String documento;
  final String tipoDocumento;
  final List<String> bookingIds = [];
  final List<String> pnrs = [];
}

List<SharedTraveller> sharedTravellers(List<AdminReserva> items) {
  final byId = <String, SharedTraveller>{};
  for (final booking in items) {
    for (final p in booking.pasajeros) {
      final entry = byId.putIfAbsent(
        p.travellerId,
        () => SharedTraveller(
          travellerId: p.travellerId,
          nombre: p.nombre,
          documento: p.documento,
          tipoDocumento: p.tipoDocumento,
        ),
      );
      if (!entry.bookingIds.contains(booking.bookingId)) {
        entry.bookingIds.add(booking.bookingId);
        entry.pnrs.add(booking.pnr);
      }
    }
  }
  return [
    for (final t in byId.values)
      if (t.bookingIds.length > 1) t,
  ];
}

/// Los pasajeros de [booking] que también viajan en otras reservas de la lista.
Set<String> sharedIdsOf(AdminReserva booking, List<SharedTraveller> shared) {
  final ids = {for (final s in shared) s.travellerId};
  return {
    for (final p in booking.pasajeros)
      if (ids.contains(p.travellerId)) p.travellerId,
  };
}

Map<String, String> flightCodesOf(AdminReserva b) => {
  for (final v in b.vuelos) v.vueloId: v.codigoVuelo,
};

String seatsText(ReservaPasajero p, Map<String, String> flightCodes) {
  if (p.asientos.isEmpty) return 'Sin asiento';
  return p.asientos
      .map((s) => '${flightCodes[s.vueloId] ?? 'Vuelo'} · ${s.asiento}')
      .join('  ');
}

enum CheckInState { completo, parcial, pendiente }

CheckInState checkInState(AdminReserva b) {
  final done = b.pasajeros.where((p) => p.checkIn).length;
  if (b.pasajeros.isNotEmpty && done == b.pasajeros.length) {
    return CheckInState.completo;
  }
  return done > 0 ? CheckInState.parcial : CheckInState.pendiente;
}

const checkInLabels = <CheckInState, String>{
  CheckInState.completo: 'Check-in hecho',
  CheckInState.parcial: 'Check-in parcial',
  CheckInState.pendiente: 'Sin check-in',
};

bool isCancelled(AdminReserva b) => b.status == 'CANCELLED';
