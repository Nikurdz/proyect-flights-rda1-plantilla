// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'experiencia.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExperienciaView _$ExperienciaViewFromJson(Map<String, dynamic> json) =>
    _ExperienciaView(
      id: json['id'] as String,
      precio: Monto.fromJson(json['precio'] as Map<String, dynamic>),
      proveedor: json['proveedor'] as String? ?? '',
      tipo: json['tipo'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      descripcion: json['descripcion'] as String? ?? '',
      duracion: json['duracion'] as String?,
      imagenUrl: json['imagenUrl'] as String?,
      cancelacionGratis: json['cancelacionGratis'] as bool? ?? false,
      categorias:
          (json['categorias'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$ExperienciaViewToJson(_ExperienciaView instance) =>
    <String, dynamic>{
      'id': instance.id,
      'precio': instance.precio,
      'proveedor': instance.proveedor,
      'tipo': instance.tipo,
      'nombre': instance.nombre,
      'descripcion': instance.descripcion,
      'duracion': instance.duracion,
      'imagenUrl': instance.imagenUrl,
      'cancelacionGratis': instance.cancelacionGratis,
      'categorias': instance.categorias,
    };

_ExperienciasPagina _$ExperienciasPaginaFromJson(Map<String, dynamic> json) =>
    _ExperienciasPagina(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => ExperienciaView.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ExperienciaView>[],
      total: (json['total'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ExperienciasPaginaToJson(_ExperienciasPagina instance) =>
    <String, dynamic>{'items': instance.items, 'total': instance.total};

_ExperienciaRef _$ExperienciaRefFromJson(Map<String, dynamic> json) =>
    _ExperienciaRef(
      id: json['id'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      proveedor: json['proveedor'] as String? ?? '',
    );

Map<String, dynamic> _$ExperienciaRefToJson(_ExperienciaRef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'nombre': instance.nombre,
      'proveedor': instance.proveedor,
    };

_ReservaExterna _$ReservaExternaFromJson(Map<String, dynamic> json) =>
    _ReservaExterna(
      id: json['id'] as String,
      estado: json['estado'] as String,
      experiencia: ExperienciaRef.fromJson(
        json['experiencia'] as Map<String, dynamic>,
      ),
      fecha: json['fecha'] as String,
      total: Monto.fromJson(json['total'] as Map<String, dynamic>),
      hora: json['hora'] as String?,
      cantidad: (json['cantidad'] as num?)?.toInt() ?? 1,
      referenciaProveedor: json['referenciaProveedor'] as String?,
      factura: json['factura'] as String?,
      motivo: json['motivo'] as String?,
      cancelacionGratis: json['cancelacionGratis'] as bool? ?? false,
      creadaEn: json['creadaEn'] as String? ?? '',
    );

Map<String, dynamic> _$ReservaExternaToJson(_ReservaExterna instance) =>
    <String, dynamic>{
      'id': instance.id,
      'estado': instance.estado,
      'experiencia': instance.experiencia,
      'fecha': instance.fecha,
      'total': instance.total,
      'hora': instance.hora,
      'cantidad': instance.cantidad,
      'referenciaProveedor': instance.referenciaProveedor,
      'factura': instance.factura,
      'motivo': instance.motivo,
      'cancelacionGratis': instance.cancelacionGratis,
      'creadaEn': instance.creadaEn,
    };
