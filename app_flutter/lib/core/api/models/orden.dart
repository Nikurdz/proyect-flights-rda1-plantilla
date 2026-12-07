import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ram_alliance_app/core/api/models/catalog.dart';
import 'package:ram_alliance_app/core/api/models/monto.dart';

part 'orden.freezed.dart';
part 'orden.g.dart';

@freezed
abstract class AsientoOrden with _$AsientoOrden {
  const factory AsientoOrden({
    required String asiento,
    @Default('') String numeroVuelo,
  }) = _AsientoOrden;

  factory AsientoOrden.fromJson(Map<String, dynamic> json) =>
      _$AsientoOrdenFromJson(json);
}

/// Un vuelo de la orden. `origen` y `destino` son códigos IATA.
@freezed
abstract class ItinerarioOrden with _$ItinerarioOrden {
  const factory ItinerarioOrden({
    required String numeroVuelo,
    required String origen,
    required String destino,
    required String salida,
    required String llegada,
    @Default('') String familia,
    OperadorRef? operador,
  }) = _ItinerarioOrden;

  factory ItinerarioOrden.fromJson(Map<String, dynamic> json) =>
      _$ItinerarioOrdenFromJson(json);
}

/// Pasajero de la orden con su billete y su QR firmado.
@freezed
abstract class PasajeroOrden with _$PasajeroOrden {
  const factory PasajeroOrden({
    required String id,
    @Default('ADULT') String tipo,
    @Default('') String nombres,
    @Default('') String apellidos,
    String? eTicket,
    String? qr,
    @Default(<AsientoOrden>[]) List<AsientoOrden> asientos,
  }) = _PasajeroOrden;

  factory PasajeroOrden.fromJson(Map<String, dynamic> json) =>
      _$PasajeroOrdenFromJson(json);
}

@freezed
abstract class ContactoOrden with _$ContactoOrden {
  const factory ContactoOrden({String? correo, String? telefono}) =
      _ContactoOrden;

  factory ContactoOrden.fromJson(Map<String, dynamic> json) =>
      _$ContactoOrdenFromJson(json);
}

/// La orden de compra (`OrdenViewDto`).
@freezed
abstract class OrdenView with _$OrdenView {
  const factory OrdenView({
    required String numeroOrden,
    required String estado,
    required Monto total,
    @Default('') String ordenId,
    String? pnr,
    @Default('ec') String mercado,
    @Default(<ItinerarioOrden>[]) List<ItinerarioOrden> itinerarios,
    @Default(<PasajeroOrden>[]) List<PasajeroOrden> pasajeros,
    ContactoOrden? contacto,
    @Default('') String creadaEn,
  }) = _OrdenView;

  factory OrdenView.fromJson(Map<String, dynamic> json) =>
      _$OrdenViewFromJson(json);
}

/// Un vuelo de la verificación pública de un billete.
@freezed
abstract class ItinerarioVerificado with _$ItinerarioVerificado {
  const factory ItinerarioVerificado({
    required String numeroVuelo,
    required String origen,
    required String destino,
    required String salida,
  }) = _ItinerarioVerificado;

  factory ItinerarioVerificado.fromJson(Map<String, dynamic> json) =>
      _$ItinerarioVerificadoFromJson(json);
}

/// `GET tickets/verificar`: si un QR es un billete auténtico y emitido (sin
/// datos personales).
@freezed
abstract class VerificacionBillete with _$VerificacionBillete {
  const factory VerificacionBillete({
    @Default(false) bool valido,
    String? estado,
    String? pnr,
    @Default(<ItinerarioVerificado>[]) List<ItinerarioVerificado> itinerarios,
  }) = _VerificacionBillete;

  factory VerificacionBillete.fromJson(Map<String, dynamic> json) =>
      _$VerificacionBilleteFromJson(json);
}
