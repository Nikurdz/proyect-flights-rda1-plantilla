// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cliente.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClienteView _$ClienteViewFromJson(Map<String, dynamic> json) => _ClienteView(
  clienteId: json['clienteId'] as String? ?? '',
  correo: json['correo'] as String? ?? '',
  correoVerificado: json['correoVerificado'] as bool? ?? false,
  nombres: json['nombres'] as String? ?? '',
  apellidos: json['apellidos'] as String? ?? '',
  numeroSocio: json['numeroSocio'] as String? ?? '',
  consentimientoMarketing: json['consentimientoMarketing'] as bool? ?? false,
);

Map<String, dynamic> _$ClienteViewToJson(_ClienteView instance) =>
    <String, dynamic>{
      'clienteId': instance.clienteId,
      'correo': instance.correo,
      'correoVerificado': instance.correoVerificado,
      'nombres': instance.nombres,
      'apellidos': instance.apellidos,
      'numeroSocio': instance.numeroSocio,
      'consentimientoMarketing': instance.consentimientoMarketing,
    };

_OrdenesPagina _$OrdenesPaginaFromJson(Map<String, dynamic> json) =>
    _OrdenesPagina(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => OrdenView.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <OrdenView>[],
      nextCursor: json['nextCursor'] as String?,
    );

Map<String, dynamic> _$OrdenesPaginaToJson(_OrdenesPagina instance) =>
    <String, dynamic>{
      'items': instance.items,
      'nextCursor': instance.nextCursor,
    };
