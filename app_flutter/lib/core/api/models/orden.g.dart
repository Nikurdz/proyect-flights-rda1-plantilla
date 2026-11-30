// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'orden.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AsientoOrden _$AsientoOrdenFromJson(Map<String, dynamic> json) =>
    _AsientoOrden(
      asiento: json['asiento'] as String,
      numeroVuelo: json['numeroVuelo'] as String? ?? '',
    );

Map<String, dynamic> _$AsientoOrdenToJson(_AsientoOrden instance) =>
    <String, dynamic>{
      'asiento': instance.asiento,
      'numeroVuelo': instance.numeroVuelo,
    };

_ItinerarioOrden _$ItinerarioOrdenFromJson(Map<String, dynamic> json) =>
    _ItinerarioOrden(
      numeroVuelo: json['numeroVuelo'] as String,
      origen: json['origen'] as String,
      destino: json['destino'] as String,
      salida: json['salida'] as String,
      llegada: json['llegada'] as String,
      familia: json['familia'] as String? ?? '',
      operador: json['operador'] == null
          ? null
          : OperadorRef.fromJson(json['operador'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ItinerarioOrdenToJson(_ItinerarioOrden instance) =>
    <String, dynamic>{
      'numeroVuelo': instance.numeroVuelo,
      'origen': instance.origen,
      'destino': instance.destino,
      'salida': instance.salida,
      'llegada': instance.llegada,
      'familia': instance.familia,
      'operador': instance.operador,
    };

_PasajeroOrden _$PasajeroOrdenFromJson(Map<String, dynamic> json) =>
    _PasajeroOrden(
      id: json['id'] as String,
      tipo: json['tipo'] as String? ?? 'ADULT',
      nombres: json['nombres'] as String? ?? '',
      apellidos: json['apellidos'] as String? ?? '',
      eTicket: json['eTicket'] as String?,
      qr: json['qr'] as String?,
      asientos:
          (json['asientos'] as List<dynamic>?)
              ?.map((e) => AsientoOrden.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <AsientoOrden>[],
    );

Map<String, dynamic> _$PasajeroOrdenToJson(_PasajeroOrden instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tipo': instance.tipo,
      'nombres': instance.nombres,
      'apellidos': instance.apellidos,
      'eTicket': instance.eTicket,
      'qr': instance.qr,
      'asientos': instance.asientos,
    };

_ContactoOrden _$ContactoOrdenFromJson(Map<String, dynamic> json) =>
    _ContactoOrden(
      correo: json['correo'] as String?,
      telefono: json['telefono'] as String?,
    );

Map<String, dynamic> _$ContactoOrdenToJson(_ContactoOrden instance) =>
    <String, dynamic>{'correo': instance.correo, 'telefono': instance.telefono};

_OrdenView _$OrdenViewFromJson(Map<String, dynamic> json) => _OrdenView(
  numeroOrden: json['numeroOrden'] as String,
  estado: json['estado'] as String,
  total: Monto.fromJson(json['total'] as Map<String, dynamic>),
  ordenId: json['ordenId'] as String? ?? '',
  pnr: json['pnr'] as String?,
  mercado: json['mercado'] as String? ?? 'ec',
  itinerarios:
      (json['itinerarios'] as List<dynamic>?)
          ?.map((e) => ItinerarioOrden.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ItinerarioOrden>[],
  pasajeros:
      (json['pasajeros'] as List<dynamic>?)
          ?.map((e) => PasajeroOrden.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PasajeroOrden>[],
  contacto: json['contacto'] == null
      ? null
      : ContactoOrden.fromJson(json['contacto'] as Map<String, dynamic>),
  creadaEn: json['creadaEn'] as String? ?? '',
);

Map<String, dynamic> _$OrdenViewToJson(_OrdenView instance) =>
    <String, dynamic>{
      'numeroOrden': instance.numeroOrden,
      'estado': instance.estado,
      'total': instance.total,
      'ordenId': instance.ordenId,
      'pnr': instance.pnr,
      'mercado': instance.mercado,
      'itinerarios': instance.itinerarios,
      'pasajeros': instance.pasajeros,
      'contacto': instance.contacto,
      'creadaEn': instance.creadaEn,
    };

_ItinerarioVerificado _$ItinerarioVerificadoFromJson(
  Map<String, dynamic> json,
) => _ItinerarioVerificado(
  numeroVuelo: json['numeroVuelo'] as String,
  origen: json['origen'] as String,
  destino: json['destino'] as String,
  salida: json['salida'] as String,
);

Map<String, dynamic> _$ItinerarioVerificadoToJson(
  _ItinerarioVerificado instance,
) => <String, dynamic>{
  'numeroVuelo': instance.numeroVuelo,
  'origen': instance.origen,
  'destino': instance.destino,
  'salida': instance.salida,
};

_VerificacionBillete _$VerificacionBilleteFromJson(Map<String, dynamic> json) =>
    _VerificacionBillete(
      valido: json['valido'] as bool? ?? false,
      estado: json['estado'] as String?,
      pnr: json['pnr'] as String?,
      itinerarios:
          (json['itinerarios'] as List<dynamic>?)
              ?.map(
                (e) => ItinerarioVerificado.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <ItinerarioVerificado>[],
    );

Map<String, dynamic> _$VerificacionBilleteToJson(
  _VerificacionBillete instance,
) => <String, dynamic>{
  'valido': instance.valido,
  'estado': instance.estado,
  'pnr': instance.pnr,
  'itinerarios': instance.itinerarios,
};
