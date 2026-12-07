import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';

part 'admin_models.freezed.dart';
part 'admin_models.g.dart';

// ---------------------------------------------------------------------------
// Órdenes (`GET /admin/ordenes`)
// ---------------------------------------------------------------------------

/// Cómo se pagó la orden (marca y últimos 4 dígitos; nunca la tarjeta).
@freezed
abstract class PagoAdmin with _$PagoAdmin {
  const factory PagoAdmin({
    @Default('') String marca,
    String? ultimos4,
    @Default(1) int cuotas,
  }) = _PagoAdmin;

  factory PagoAdmin.fromJson(Map<String, dynamic> json) =>
      _$PagoAdminFromJson(json);
}

/// Un cambio de estado de la orden.
@freezed
abstract class HistorialOrden with _$HistorialOrden {
  const factory HistorialOrden({
    required String estado,
    required String en,
    String? motivo,
  }) = _HistorialOrden;

  factory HistorialOrden.fromJson(Map<String, dynamic> json) =>
      _$HistorialOrdenFromJson(json);
}

/// La orden vista desde el back office: la de la web más el pago, el historial
/// y quién compró.
class AdminOrden {
  const AdminOrden({
    required this.orden,
    this.pago,
    this.historial = const [],
    this.comprador = '',
    this.canal = '',
  });

  factory AdminOrden.fromJson(Map<String, dynamic> json) => AdminOrden(
    orden: OrdenView.fromJson(json),
    pago: json['pago'] is Map<String, dynamic>
        ? PagoAdmin.fromJson(json['pago'] as Map<String, dynamic>)
        : null,
    historial: [
      for (final h in (json['historial'] as List<dynamic>? ?? const []))
        if (h is Map<String, dynamic>) HistorialOrden.fromJson(h),
    ],
    comprador: json['comprador']?.toString() ?? '',
    canal: json['canal']?.toString() ?? '',
  );

  final OrdenView orden;
  final PagoAdmin? pago;
  final List<HistorialOrden> historial;

  /// `cliente` o `invitado`.
  final String comprador;
  final String canal;
}

/// Una página de órdenes con el cursor de la siguiente.
class AdminOrdenesPagina {
  const AdminOrdenesPagina({required this.items, this.nextCursor});

  factory AdminOrdenesPagina.fromJson(Map<String, dynamic> json) =>
      AdminOrdenesPagina(
        items: [
          for (final o in (json['items'] as List<dynamic>? ?? const []))
            if (o is Map<String, dynamic>) AdminOrden.fromJson(o),
        ],
        nextCursor: json['nextCursor'] as String?,
      );

  final List<AdminOrden> items;
  final String? nextCursor;
}

// ---------------------------------------------------------------------------
// Vuelos (`GET /admin/vuelos`)
// ---------------------------------------------------------------------------

@freezed
abstract class AdminVuelo with _$AdminVuelo {
  const factory AdminVuelo({
    required String vueloId,
    required String codigoVuelo,
    required String origen,
    required String destino,
    required String salida,
    @Default('') String aerolinea,
    @Default('') String llegada,
    @Default(0) int duracionMinutos,
    @Default(0) double precioBaseUsd,
    @Default(0) int asientosDisponibles,
    @Default(0) int capacidadTotal,
    @Default(0) int asientosReservados,
    String? estado,
    String? puertaSalida,
    String? salidaEstimada,
    int? retrasoMinutos,
  }) = _AdminVuelo;

  factory AdminVuelo.fromJson(Map<String, dynamic> json) =>
      _$AdminVueloFromJson(json);
}

class AdminVuelosPagina {
  const AdminVuelosPagina({required this.items, this.nextCursor});

  factory AdminVuelosPagina.fromJson(Map<String, dynamic> json) =>
      AdminVuelosPagina(
        items: [
          for (final v in (json['items'] as List<dynamic>? ?? const []))
            if (v is Map<String, dynamic>) AdminVuelo.fromJson(v),
        ],
        nextCursor: json['nextCursor'] as String?,
      );

  final List<AdminVuelo> items;
  final String? nextCursor;
}

/// Un asiento reservado con su localizador (sin nombres).
@freezed
abstract class AsientoReservado with _$AsientoReservado {
  const factory AsientoReservado({
    required String asiento,
    @Default('') String pnr,
    String? numeroOrden,
  }) = _AsientoReservado;

  factory AsientoReservado.fromJson(Map<String, dynamic> json) =>
      _$AsientoReservadoFromJson(json);
}

/// `GET /admin/vuelos/{id}/asientos`.
class AdminAsientosVuelo {
  const AdminAsientosVuelo({
    required this.vueloId,
    required this.codigoVuelo,
    required this.salida,
    required this.capacidadTotal,
    required this.reservados,
    required this.filas,
  });

  factory AdminAsientosVuelo.fromJson(Map<String, dynamic> json) =>
      AdminAsientosVuelo(
        vueloId: json['vueloId']?.toString() ?? '',
        codigoVuelo: json['codigoVuelo']?.toString() ?? '',
        salida: json['salida']?.toString() ?? '',
        capacidadTotal: (json['capacidadTotal'] as num?)?.toInt() ?? 0,
        reservados: [
          for (final r in (json['reservados'] as List<dynamic>? ?? const []))
            if (r is Map<String, dynamic>) AsientoReservado.fromJson(r),
        ],
        filas: [
          for (final f in (json['filas'] as List<dynamic>? ?? const []))
            if (f is Map<String, dynamic>) FilaAsientos.fromJson(f),
        ],
      );

  final String vueloId;
  final String codigoVuelo;
  final String salida;
  final int capacidadTotal;
  final List<AsientoReservado> reservados;
  final List<FilaAsientos> filas;
}

/// Respuesta de cancelar o reprogramar un vuelo.
@freezed
abstract class AccionVuelo with _$AccionVuelo {
  const factory AccionVuelo({
    @Default(0) int reservasAfectadas,
    String? estado,
  }) = _AccionVuelo;

  factory AccionVuelo.fromJson(Map<String, dynamic> json) =>
      _$AccionVueloFromJson(json);
}

/// Respuesta de cambiar el estado operativo de un vuelo.
@freezed
abstract class CambioEstadoVuelo with _$CambioEstadoVuelo {
  const factory CambioEstadoVuelo({
    @Default('') String previousStatus,
    @Default(0) int affectedBookings,
  }) = _CambioEstadoVuelo;

  factory CambioEstadoVuelo.fromJson(Map<String, dynamic> json) =>
      _$CambioEstadoVueloFromJson(json);
}

// ---------------------------------------------------------------------------
// Aeropuertos (`GET /admin/aeropuertos`)
// ---------------------------------------------------------------------------

@freezed
abstract class AdminAeropuerto with _$AdminAeropuerto {
  const factory AdminAeropuerto({
    required String iata,
    @Default('') String ciudad,
    @Default('') String nombre,
    @Default('') String pais,
    @Default('') String paisNombre,
    @Default('') String zonaHoraria,
    @Default(0) int vuelos,
  }) = _AdminAeropuerto;

  factory AdminAeropuerto.fromJson(Map<String, dynamic> json) =>
      _$AdminAeropuertoFromJson(json);
}

// ---------------------------------------------------------------------------
// Reservas de mostrador (`GET /admin/reservas`)
// ---------------------------------------------------------------------------

@freezed
abstract class ReservaVuelo with _$ReservaVuelo {
  const factory ReservaVuelo({
    required String vueloId,
    required String codigoVuelo,
    required String origen,
    required String destino,
    required String salida,
    @Default('') String estado,
  }) = _ReservaVuelo;

  factory ReservaVuelo.fromJson(Map<String, dynamic> json) =>
      _$ReservaVueloFromJson(json);
}

@freezed
abstract class ReservaAsiento with _$ReservaAsiento {
  const factory ReservaAsiento({
    required String vueloId,
    required String asiento,
  }) = _ReservaAsiento;

  factory ReservaAsiento.fromJson(Map<String, dynamic> json) =>
      _$ReservaAsientoFromJson(json);
}

/// Pasajero de una reserva: el documento ya viene enmascarado por la API.
@freezed
abstract class ReservaPasajero with _$ReservaPasajero {
  const factory ReservaPasajero({
    required String passengerId,
    @Default('') String travellerId,
    @Default('') String nombre,
    @Default('') String tipoDocumento,
    @Default('') String documento,
    @Default(<ReservaAsiento>[]) List<ReservaAsiento> asientos,
    @Default(false) bool checkIn,
  }) = _ReservaPasajero;

  factory ReservaPasajero.fromJson(Map<String, dynamic> json) =>
      _$ReservaPasajeroFromJson(json);
}

@freezed
abstract class ReservaSocio with _$ReservaSocio {
  const factory ReservaSocio({
    @Default('') String partnerId,
    String? partnerOrderId,
  }) = _ReservaSocio;

  factory ReservaSocio.fromJson(Map<String, dynamic> json) =>
      _$ReservaSocioFromJson(json);
}

@freezed
abstract class ReservaTotal with _$ReservaTotal {
  const factory ReservaTotal({
    @Default('USD') String currency,
    @Default('0.00') String total,
  }) = _ReservaTotal;

  factory ReservaTotal.fromJson(Map<String, dynamic> json) =>
      _$ReservaTotalFromJson(json);
}

/// Desglose de lo cobrado y de lo que devolvió una cancelación.
@freezed
abstract class ReservaImportes with _$ReservaImportes {
  const factory ReservaImportes({
    required String total,
    @Default('USD') String moneda,
    String? base,
    String? impuestos,
    String? reembolso,
    String? penalidad,
  }) = _ReservaImportes;

  factory ReservaImportes.fromJson(Map<String, dynamic> json) =>
      _$ReservaImportesFromJson(json);
}

@freezed
abstract class CambioReserva with _$CambioReserva {
  const factory CambioReserva({
    required String en,
    @Default('') String descripcion,
  }) = _CambioReserva;

  factory CambioReserva.fromJson(Map<String, dynamic> json) =>
      _$CambioReservaFromJson(json);
}

@freezed
abstract class AdminReserva with _$AdminReserva {
  const factory AdminReserva({
    required String bookingId,
    required String pnr,
    required String status,
    required ReservaTotal total,
    @Default('DIRECTO') String canal,
    ReservaSocio? socio,
    @Default('') String paymentReference,
    String? paymentProvider,
    ReservaImportes? importes,
    @Default('') String creadaEn,
    @Default(<ReservaVuelo>[]) List<ReservaVuelo> vuelos,
    @Default(<ReservaPasajero>[]) List<ReservaPasajero> pasajeros,
    @Default(0) int billetes,
    @Default(<CambioReserva>[]) List<CambioReserva> cambios,
  }) = _AdminReserva;

  factory AdminReserva.fromJson(Map<String, dynamic> json) =>
      _$AdminReservaFromJson(json);
}

class AdminReservasPagina {
  const AdminReservasPagina({
    required this.items,
    required this.total,
    required this.pagina,
    required this.limite,
  });

  factory AdminReservasPagina.fromJson(Map<String, dynamic> json) =>
      AdminReservasPagina(
        items: [
          for (final r in (json['items'] as List<dynamic>? ?? const []))
            if (r is Map<String, dynamic>) AdminReserva.fromJson(r),
        ],
        total: (json['total'] as num?)?.toInt() ?? 0,
        pagina: (json['pagina'] as num?)?.toInt() ?? 1,
        limite: (json['limite'] as num?)?.toInt() ?? 20,
      );

  final List<AdminReserva> items;
  final int total;
  final int pagina;
  final int limite;

  int get totalPaginas =>
      limite <= 0 ? 1 : (total / limite).ceil().clamp(1, 1 << 30);
}

/// Cotización de cancelación (`GET …/cotizacion-cancelacion`).
@freezed
abstract class CotizacionCancelacion with _$CotizacionCancelacion {
  const factory CotizacionCancelacion({
    required String quoteId,
    @Default(false) bool isRefundable,
    @Default('0.00') String refundAmount,
    @Default('0.00') String penaltyAmount,
    @Default('USD') String currency,
    @Default('') String expiresAt,
  }) = _CotizacionCancelacion;

  factory CotizacionCancelacion.fromJson(Map<String, dynamic> json) =>
      _$CotizacionCancelacionFromJson(json);
}

@freezed
abstract class CancelacionResultado with _$CancelacionResultado {
  const factory CancelacionResultado({
    @Default('') String status,
    @Default('0.00') String refundAmount,
    @Default('0.00') String penaltyAmount,
    @Default('USD') String currency,
  }) = _CancelacionResultado;

  factory CancelacionResultado.fromJson(Map<String, dynamic> json) =>
      _$CancelacionResultadoFromJson(json);
}

/// Resultado del check-in de mostrador.
class CheckInResultado {
  const CheckInResultado({required this.pasajeros});

  factory CheckInResultado.fromJson(Map<String, dynamic> json) =>
      CheckInResultado(
        pasajeros:
            (json['checkedInPassengers'] as List<dynamic>? ?? const []).length,
      );

  final int pasajeros;
}
