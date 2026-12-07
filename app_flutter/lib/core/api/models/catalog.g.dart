// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OperadorRef _$OperadorRefFromJson(Map<String, dynamic> json) => _OperadorRef(
  codigo: json['codigo'] as String? ?? '',
  nombre: json['nombre'] as String? ?? '',
);

Map<String, dynamic> _$OperadorRefToJson(_OperadorRef instance) =>
    <String, dynamic>{'codigo': instance.codigo, 'nombre': instance.nombre};

_AeropuertoRef _$AeropuertoRefFromJson(Map<String, dynamic> json) =>
    _AeropuertoRef(
      iata: json['iata'] as String,
      ciudad: json['ciudad'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
    );

Map<String, dynamic> _$AeropuertoRefToJson(_AeropuertoRef instance) =>
    <String, dynamic>{
      'iata': instance.iata,
      'ciudad': instance.ciudad,
      'nombre': instance.nombre,
    };

_Itinerario _$ItinerarioFromJson(Map<String, dynamic> json) => _Itinerario(
  itinerarioId: json['itinerarioId'] as String,
  numeroVuelo: json['numeroVuelo'] as String,
  origen: AeropuertoRef.fromJson(json['origen'] as Map<String, dynamic>),
  destino: AeropuertoRef.fromJson(json['destino'] as Map<String, dynamic>),
  salida: json['salida'] as String,
  llegada: json['llegada'] as String,
  operador: json['operador'] == null
      ? null
      : OperadorRef.fromJson(json['operador'] as Map<String, dynamic>),
  duracionMinutos: (json['duracionMinutos'] as num?)?.toInt() ?? 0,
  escalas: (json['escalas'] as num?)?.toInt() ?? 0,
  cruceDeDia: json['cruceDeDia'] as bool? ?? false,
  precioDesde: json['precioDesde'] == null
      ? null
      : Monto.fromJson(json['precioDesde'] as Map<String, dynamic>),
  familiaDesde: json['familiaDesde'] as String? ?? '',
  distintivos:
      (json['distintivos'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  ultimosAsientos: json['ultimosAsientos'] as bool? ?? false,
  agotado: json['agotado'] as bool? ?? false,
);

Map<String, dynamic> _$ItinerarioToJson(_Itinerario instance) =>
    <String, dynamic>{
      'itinerarioId': instance.itinerarioId,
      'numeroVuelo': instance.numeroVuelo,
      'origen': instance.origen,
      'destino': instance.destino,
      'salida': instance.salida,
      'llegada': instance.llegada,
      'operador': instance.operador,
      'duracionMinutos': instance.duracionMinutos,
      'escalas': instance.escalas,
      'cruceDeDia': instance.cruceDeDia,
      'precioDesde': instance.precioDesde,
      'familiaDesde': instance.familiaDesde,
      'distintivos': instance.distintivos,
      'ultimosAsientos': instance.ultimosAsientos,
      'agotado': instance.agotado,
    };

_FechaAlternativa _$FechaAlternativaFromJson(Map<String, dynamic> json) =>
    _FechaAlternativa(
      fecha: json['fecha'] as String,
      precioDesde: Monto.fromJson(json['precioDesde'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FechaAlternativaToJson(_FechaAlternativa instance) =>
    <String, dynamic>{
      'fecha': instance.fecha,
      'precioDesde': instance.precioDesde,
    };

_TrayectoDisponible _$TrayectoDisponibleFromJson(Map<String, dynamic> json) =>
    _TrayectoDisponible(
      sentido: json['sentido'] as String,
      fecha: json['fecha'] as String,
      origen: json['origen'] as String?,
      destino: json['destino'] as String?,
      itinerarios:
          (json['itinerarios'] as List<dynamic>?)
              ?.map((e) => Itinerario.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Itinerario>[],
      fechasAlternativas:
          (json['fechasAlternativas'] as List<dynamic>?)
              ?.map((e) => FechaAlternativa.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <FechaAlternativa>[],
    );

Map<String, dynamic> _$TrayectoDisponibleToJson(_TrayectoDisponible instance) =>
    <String, dynamic>{
      'sentido': instance.sentido,
      'fecha': instance.fecha,
      'origen': instance.origen,
      'destino': instance.destino,
      'itinerarios': instance.itinerarios,
      'fechasAlternativas': instance.fechasAlternativas,
    };

_DisponibilidadView _$DisponibilidadViewFromJson(Map<String, dynamic> json) =>
    _DisponibilidadView(
      mercado: json['mercado'] as String? ?? 'ec',
      moneda: json['moneda'] as String? ?? 'USD',
      trayectos:
          (json['trayectos'] as List<dynamic>?)
              ?.map(
                (e) => TrayectoDisponible.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <TrayectoDisponible>[],
      sinDisponibilidad: json['sinDisponibilidad'] as bool? ?? false,
    );

Map<String, dynamic> _$DisponibilidadViewToJson(_DisponibilidadView instance) =>
    <String, dynamic>{
      'mercado': instance.mercado,
      'moneda': instance.moneda,
      'trayectos': instance.trayectos,
      'sinDisponibilidad': instance.sinDisponibilidad,
    };
