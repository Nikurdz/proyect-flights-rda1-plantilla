// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'oferta.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AsientoElegido _$AsientoElegidoFromJson(Map<String, dynamic> json) =>
    _AsientoElegido(
      trayectoId: json['trayectoId'] as String,
      asiento: json['asiento'] as String,
    );

Map<String, dynamic> _$AsientoElegidoToJson(_AsientoElegido instance) =>
    <String, dynamic>{
      'trayectoId': instance.trayectoId,
      'asiento': instance.asiento,
    };

_TrayectoOferta _$TrayectoOfertaFromJson(Map<String, dynamic> json) =>
    _TrayectoOferta(
      itinerarioId: json['itinerarioId'] as String,
      numeroVuelo: json['numeroVuelo'] as String,
      origen: json['origen'] as String,
      destino: json['destino'] as String,
      salida: json['salida'] as String,
      llegada: json['llegada'] as String,
      familia: json['familia'] as String? ?? '',
      total: json['total'] == null
          ? null
          : Monto.fromJson(json['total'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$TrayectoOfertaToJson(_TrayectoOferta instance) =>
    <String, dynamic>{
      'itinerarioId': instance.itinerarioId,
      'numeroVuelo': instance.numeroVuelo,
      'origen': instance.origen,
      'destino': instance.destino,
      'salida': instance.salida,
      'llegada': instance.llegada,
      'familia': instance.familia,
      'total': instance.total,
    };

_Composicion _$ComposicionFromJson(Map<String, dynamic> json) => _Composicion(
  adultos: (json['adultos'] as num?)?.toInt() ?? 0,
  jovenes: (json['jovenes'] as num?)?.toInt() ?? 0,
  ninos: (json['ninos'] as num?)?.toInt() ?? 0,
  infantes: (json['infantes'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ComposicionToJson(_Composicion instance) =>
    <String, dynamic>{
      'adultos': instance.adultos,
      'jovenes': instance.jovenes,
      'ninos': instance.ninos,
      'infantes': instance.infantes,
    };

_PasajeroRegistrado _$PasajeroRegistradoFromJson(Map<String, dynamic> json) =>
    _PasajeroRegistrado(
      id: json['id'] as String,
      tipo: json['tipo'] as String? ?? 'ADULT',
      nombres: json['nombres'] as String? ?? '',
      apellidos: json['apellidos'] as String? ?? '',
      asientos:
          (json['asientos'] as List<dynamic>?)
              ?.map((e) => AsientoElegido.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <AsientoElegido>[],
    );

Map<String, dynamic> _$PasajeroRegistradoToJson(_PasajeroRegistrado instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tipo': instance.tipo,
      'nombres': instance.nombres,
      'apellidos': instance.apellidos,
      'asientos': instance.asientos,
    };

_OfertaView _$OfertaViewFromJson(Map<String, dynamic> json) => _OfertaView(
  ofertaId: json['ofertaId'] as String,
  estado: json['estado'] as String,
  mercado: json['mercado'] as String? ?? 'ec',
  moneda: json['moneda'] as String? ?? 'USD',
  trayectos:
      (json['trayectos'] as List<dynamic>?)
          ?.map((e) => TrayectoOferta.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TrayectoOferta>[],
  pasajeros: json['pasajeros'] == null
      ? const Composicion()
      : Composicion.fromJson(json['pasajeros'] as Map<String, dynamic>),
  total: json['total'] == null
      ? null
      : Monto.fromJson(json['total'] as Map<String, dynamic>),
  precioPendienteDeAceptar: json['precioPendienteDeAceptar'] == null
      ? null
      : Monto.fromJson(
          json['precioPendienteDeAceptar'] as Map<String, dynamic>,
        ),
  venceEn: json['venceEn'] as String?,
  segundosRestantes: (json['segundosRestantes'] as num?)?.toInt(),
  faltantes:
      (json['faltantes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  pasajerosRegistrados:
      (json['pasajerosRegistrados'] as List<dynamic>?)
          ?.map((e) => PasajeroRegistrado.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <PasajeroRegistrado>[],
  advertencias:
      (json['advertencias'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$OfertaViewToJson(_OfertaView instance) =>
    <String, dynamic>{
      'ofertaId': instance.ofertaId,
      'estado': instance.estado,
      'mercado': instance.mercado,
      'moneda': instance.moneda,
      'trayectos': instance.trayectos,
      'pasajeros': instance.pasajeros,
      'total': instance.total,
      'precioPendienteDeAceptar': instance.precioPendienteDeAceptar,
      'venceEn': instance.venceEn,
      'segundosRestantes': instance.segundosRestantes,
      'faltantes': instance.faltantes,
      'pasajerosRegistrados': instance.pasajerosRegistrados,
      'advertencias': instance.advertencias,
    };

_RevalidacionView _$RevalidacionViewFromJson(Map<String, dynamic> json) =>
    _RevalidacionView(
      vigente: json['vigente'] as bool? ?? true,
      cambioDePrecio: json['cambioDePrecio'] as bool? ?? false,
      precioAnterior: json['precioAnterior'] == null
          ? const Monto()
          : Monto.fromJson(json['precioAnterior'] as Map<String, dynamic>),
      precioNuevo: json['precioNuevo'] == null
          ? const Monto()
          : Monto.fromJson(json['precioNuevo'] as Map<String, dynamic>),
      venceEn: json['venceEn'] as String?,
    );

Map<String, dynamic> _$RevalidacionViewToJson(_RevalidacionView instance) =>
    <String, dynamic>{
      'vigente': instance.vigente,
      'cambioDePrecio': instance.cambioDePrecio,
      'precioAnterior': instance.precioAnterior,
      'precioNuevo': instance.precioNuevo,
      'venceEn': instance.venceEn,
    };

_MedioPagoView _$MedioPagoViewFromJson(Map<String, dynamic> json) =>
    _MedioPagoView(
      tipo: json['tipo'] as String,
      marcas:
          (json['marcas'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      cuotasPermitidas:
          (json['cuotasPermitidas'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[1],
    );

Map<String, dynamic> _$MedioPagoViewToJson(_MedioPagoView instance) =>
    <String, dynamic>{
      'tipo': instance.tipo,
      'marcas': instance.marcas,
      'cuotasPermitidas': instance.cuotasPermitidas,
    };

_AsientoMapa _$AsientoMapaFromJson(Map<String, dynamic> json) => _AsientoMapa(
  seatNumber: json['seatNumber'] as String,
  isAvailable: json['isAvailable'] as bool? ?? true,
  status: json['status'] as String?,
  characteristics:
      (json['characteristics'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$AsientoMapaToJson(_AsientoMapa instance) =>
    <String, dynamic>{
      'seatNumber': instance.seatNumber,
      'isAvailable': instance.isAvailable,
      'status': instance.status,
      'characteristics': instance.characteristics,
    };

_FilaAsientos _$FilaAsientosFromJson(Map<String, dynamic> json) =>
    _FilaAsientos(
      rowNumber: (json['rowNumber'] as num).toInt(),
      seats:
          (json['seats'] as List<dynamic>?)
              ?.map((e) => AsientoMapa.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <AsientoMapa>[],
    );

Map<String, dynamic> _$FilaAsientosToJson(_FilaAsientos instance) =>
    <String, dynamic>{'rowNumber': instance.rowNumber, 'seats': instance.seats};

_MapaAsientos _$MapaAsientosFromJson(Map<String, dynamic> json) =>
    _MapaAsientos(
      trayectoId: json['trayectoId'] as String,
      numeroVuelo: json['numeroVuelo'] as String? ?? '',
      filas:
          (json['filas'] as List<dynamic>?)
              ?.map((e) => FilaAsientos.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <FilaAsientos>[],
    );

Map<String, dynamic> _$MapaAsientosToJson(_MapaAsientos instance) =>
    <String, dynamic>{
      'trayectoId': instance.trayectoId,
      'numeroVuelo': instance.numeroVuelo,
      'filas': instance.filas,
    };

_TextoLegal _$TextoLegalFromJson(Map<String, dynamic> json) => _TextoLegal(
  version: json['version'] as String,
  url: json['url'] as String?,
);

Map<String, dynamic> _$TextoLegalToJson(_TextoLegal instance) =>
    <String, dynamic>{'version': instance.version, 'url': instance.url};

_TextosLegales _$TextosLegalesFromJson(Map<String, dynamic> json) =>
    _TextosLegales(
      terminos: json['terminos'] == null
          ? null
          : TextoLegal.fromJson(json['terminos'] as Map<String, dynamic>),
      condicionesTransporte: json['condicionesTransporte'] == null
          ? null
          : TextoLegal.fromJson(
              json['condicionesTransporte'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$TextosLegalesToJson(_TextosLegales instance) =>
    <String, dynamic>{
      'terminos': instance.terminos,
      'condicionesTransporte': instance.condicionesTransporte,
    };

_IdentificacionFiscal _$IdentificacionFiscalFromJson(
  Map<String, dynamic> json,
) => _IdentificacionFiscal(
  tipo: json['tipo'] as String,
  etiqueta: json['etiqueta'] as String? ?? '',
  patron: json['patron'] as String? ?? '',
);

Map<String, dynamic> _$IdentificacionFiscalToJson(
  _IdentificacionFiscal instance,
) => <String, dynamic>{
  'tipo': instance.tipo,
  'etiqueta': instance.etiqueta,
  'patron': instance.patron,
};

_MercadoView _$MercadoViewFromJson(Map<String, dynamic> json) => _MercadoView(
  codigo: json['codigo'] as String,
  pais: json['pais'] as String? ?? 'EC',
  nombre: json['nombre'] as String? ?? '',
  textosLegales: json['textosLegales'] == null
      ? const TextosLegales()
      : TextosLegales.fromJson(json['textosLegales'] as Map<String, dynamic>),
  identificacionesFiscales:
      (json['identificacionesFiscales'] as List<dynamic>?)
          ?.map((e) => IdentificacionFiscal.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <IdentificacionFiscal>[],
);

Map<String, dynamic> _$MercadoViewToJson(_MercadoView instance) =>
    <String, dynamic>{
      'codigo': instance.codigo,
      'pais': instance.pais,
      'nombre': instance.nombre,
      'textosLegales': instance.textosLegales,
      'identificacionesFiscales': instance.identificacionesFiscales,
    };
