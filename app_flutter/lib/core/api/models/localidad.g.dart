// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'localidad.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Localidad _$LocalidadFromJson(Map<String, dynamic> json) => _Localidad(
  iata: json['iata'] as String,
  ciudad: json['ciudad'] as String,
  nombre: json['nombre'] as String,
  pais: json['pais'] as String,
  paisNombre: json['paisNombre'] as String,
  zonaHoraria: json['zonaHoraria'] as String,
);

Map<String, dynamic> _$LocalidadToJson(_Localidad instance) =>
    <String, dynamic>{
      'iata': instance.iata,
      'ciudad': instance.ciudad,
      'nombre': instance.nombre,
      'pais': instance.pais,
      'paisNombre': instance.paisNombre,
      'zonaHoraria': instance.zonaHoraria,
    };
