import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ram_alliance_app/core/api/models/monto.dart';

part 'oferta.freezed.dart';
part 'oferta.g.dart';

/// Un asiento elegido en un tramo (`AsientoElegidoDto`).
@freezed
abstract class AsientoElegido with _$AsientoElegido {
  const factory AsientoElegido({
    required String trayectoId,
    required String asiento,
  }) = _AsientoElegido;

  factory AsientoElegido.fromJson(Map<String, dynamic> json) =>
      _$AsientoElegidoFromJson(json);
}

/// Un vuelo de la oferta (`TrayectoViewDto`). En la oferta `origen` y
/// `destino` son códigos IATA.
@freezed
abstract class TrayectoOferta with _$TrayectoOferta {
  const factory TrayectoOferta({
    required String itinerarioId,
    required String numeroVuelo,
    required String origen,
    required String destino,
    required String salida,
    required String llegada,
    @Default('') String familia,
    Monto? total,
  }) = _TrayectoOferta;

  factory TrayectoOferta.fromJson(Map<String, dynamic> json) =>
      _$TrayectoOfertaFromJson(json);
}

/// Cuántos pasajeros de cada tipo tiene la oferta.
@freezed
abstract class Composicion with _$Composicion {
  const factory Composicion({
    @Default(0) int adultos,
    @Default(0) int jovenes,
    @Default(0) int ninos,
    @Default(0) int infantes,
  }) = _Composicion;

  factory Composicion.fromJson(Map<String, dynamic> json) =>
      _$ComposicionFromJson(json);
}

/// Pasajero ya guardado en la oferta (`PasajeroRegistradoDto`).
@freezed
abstract class PasajeroRegistrado with _$PasajeroRegistrado {
  const factory PasajeroRegistrado({
    required String id,
    @Default('ADULT') String tipo,
    @Default('') String nombres,
    @Default('') String apellidos,
    @Default(<AsientoElegido>[]) List<AsientoElegido> asientos,
  }) = _PasajeroRegistrado;

  factory PasajeroRegistrado.fromJson(Map<String, dynamic> json) =>
      _$PasajeroRegistradoFromJson(json);
}

/// La reserva temporal de la compra (`OfertaViewDto`).
@freezed
abstract class OfertaView with _$OfertaView {
  const factory OfertaView({
    required String ofertaId,
    required String estado,
    @Default('ec') String mercado,
    @Default('USD') String moneda,
    @Default(<TrayectoOferta>[]) List<TrayectoOferta> trayectos,
    @Default(Composicion()) Composicion pasajeros,
    Monto? total,
    Monto? precioPendienteDeAceptar,
    String? venceEn,
    int? segundosRestantes,
    @Default(<String>[]) List<String> faltantes,
    @Default(<PasajeroRegistrado>[])
    List<PasajeroRegistrado> pasajerosRegistrados,
    @Default(<String>[]) List<String> advertencias,
  }) = _OfertaView;

  factory OfertaView.fromJson(Map<String, dynamic> json) =>
      _$OfertaViewFromJson(json);
}

/// Revisión de precio antes de pagar (`RevalidacionViewDto`).
@freezed
abstract class RevalidacionView with _$RevalidacionView {
  const factory RevalidacionView({
    @Default(true) bool vigente,
    @Default(false) bool cambioDePrecio,
    @Default(Monto()) Monto precioAnterior,
    @Default(Monto()) Monto precioNuevo,
    String? venceEn,
  }) = _RevalidacionView;

  factory RevalidacionView.fromJson(Map<String, dynamic> json) =>
      _$RevalidacionViewFromJson(json);
}

/// Medio de pago de la oferta (`MedioPagoViewDto`).
@freezed
abstract class MedioPagoView with _$MedioPagoView {
  const factory MedioPagoView({
    required String tipo,
    @Default(<String>[]) List<String> marcas,
    @Default(<int>[1]) List<int> cuotasPermitidas,
  }) = _MedioPagoView;

  factory MedioPagoView.fromJson(Map<String, dynamic> json) =>
      _$MedioPagoViewFromJson(json);
}

/// Un asiento del mapa de un tramo.
@freezed
abstract class AsientoMapa with _$AsientoMapa {
  const factory AsientoMapa({
    required String seatNumber,
    @Default(true) bool isAvailable,
    String? status,
    @Default(<String>[]) List<String> characteristics,
  }) = _AsientoMapa;

  factory AsientoMapa.fromJson(Map<String, dynamic> json) =>
      _$AsientoMapaFromJson(json);
}

@freezed
abstract class FilaAsientos with _$FilaAsientos {
  const factory FilaAsientos({
    required int rowNumber,
    @Default(<AsientoMapa>[]) List<AsientoMapa> seats,
  }) = _FilaAsientos;

  factory FilaAsientos.fromJson(Map<String, dynamic> json) =>
      _$FilaAsientosFromJson(json);
}

/// `GET ofertas/{id}/asientos` (`MapaAsientosViewDto`).
@freezed
abstract class MapaAsientos with _$MapaAsientos {
  const factory MapaAsientos({
    required String trayectoId,
    @Default('') String numeroVuelo,
    @Default(<FilaAsientos>[]) List<FilaAsientos> filas,
  }) = _MapaAsientos;

  factory MapaAsientos.fromJson(Map<String, dynamic> json) =>
      _$MapaAsientosFromJson(json);
}

/// Texto legal con su versión (términos, condiciones de transporte).
@freezed
abstract class TextoLegal with _$TextoLegal {
  const factory TextoLegal({required String version, String? url}) =
      _TextoLegal;

  factory TextoLegal.fromJson(Map<String, dynamic> json) =>
      _$TextoLegalFromJson(json);
}

@freezed
abstract class TextosLegales with _$TextosLegales {
  const factory TextosLegales({
    TextoLegal? terminos,
    TextoLegal? condicionesTransporte,
  }) = _TextosLegales;

  factory TextosLegales.fromJson(Map<String, dynamic> json) =>
      _$TextosLegalesFromJson(json);
}

/// Tipo de identificación fiscal que acepta el mercado.
@freezed
abstract class IdentificacionFiscal with _$IdentificacionFiscal {
  const factory IdentificacionFiscal({
    required String tipo,
    @Default('') String etiqueta,
    @Default('') String patron,
  }) = _IdentificacionFiscal;

  factory IdentificacionFiscal.fromJson(Map<String, dynamic> json) =>
      _$IdentificacionFiscalFromJson(json);
}

/// `GET mercados/{codigo}` (`MercadoViewDto`), solo lo que usa el checkout.
@freezed
abstract class MercadoView with _$MercadoView {
  const factory MercadoView({
    required String codigo,
    @Default('EC') String pais,
    @Default('') String nombre,
    @Default(TextosLegales()) TextosLegales textosLegales,
    @Default(<IdentificacionFiscal>[])
    List<IdentificacionFiscal> identificacionesFiscales,
  }) = _MercadoView;

  factory MercadoView.fromJson(Map<String, dynamic> json) =>
      _$MercadoViewFromJson(json);
}
