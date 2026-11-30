// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PagoAdmin _$PagoAdminFromJson(Map<String, dynamic> json) => _PagoAdmin(
  marca: json['marca'] as String? ?? '',
  ultimos4: json['ultimos4'] as String?,
  cuotas: (json['cuotas'] as num?)?.toInt() ?? 1,
);

Map<String, dynamic> _$PagoAdminToJson(_PagoAdmin instance) =>
    <String, dynamic>{
      'marca': instance.marca,
      'ultimos4': instance.ultimos4,
      'cuotas': instance.cuotas,
    };

_HistorialOrden _$HistorialOrdenFromJson(Map<String, dynamic> json) =>
    _HistorialOrden(
      estado: json['estado'] as String,
      en: json['en'] as String,
      motivo: json['motivo'] as String?,
    );

Map<String, dynamic> _$HistorialOrdenToJson(_HistorialOrden instance) =>
    <String, dynamic>{
      'estado': instance.estado,
      'en': instance.en,
      'motivo': instance.motivo,
    };

_AdminVuelo _$AdminVueloFromJson(Map<String, dynamic> json) => _AdminVuelo(
  vueloId: json['vueloId'] as String,
  codigoVuelo: json['codigoVuelo'] as String,
  origen: json['origen'] as String,
  destino: json['destino'] as String,
  salida: json['salida'] as String,
  aerolinea: json['aerolinea'] as String? ?? '',
  llegada: json['llegada'] as String? ?? '',
  duracionMinutos: (json['duracionMinutos'] as num?)?.toInt() ?? 0,
  precioBaseUsd: (json['precioBaseUsd'] as num?)?.toDouble() ?? 0,
  asientosDisponibles: (json['asientosDisponibles'] as num?)?.toInt() ?? 0,
  capacidadTotal: (json['capacidadTotal'] as num?)?.toInt() ?? 0,
  asientosReservados: (json['asientosReservados'] as num?)?.toInt() ?? 0,
  estado: json['estado'] as String?,
  puertaSalida: json['puertaSalida'] as String?,
  salidaEstimada: json['salidaEstimada'] as String?,
  retrasoMinutos: (json['retrasoMinutos'] as num?)?.toInt(),
);

Map<String, dynamic> _$AdminVueloToJson(_AdminVuelo instance) =>
    <String, dynamic>{
      'vueloId': instance.vueloId,
      'codigoVuelo': instance.codigoVuelo,
      'origen': instance.origen,
      'destino': instance.destino,
      'salida': instance.salida,
      'aerolinea': instance.aerolinea,
      'llegada': instance.llegada,
      'duracionMinutos': instance.duracionMinutos,
      'precioBaseUsd': instance.precioBaseUsd,
      'asientosDisponibles': instance.asientosDisponibles,
      'capacidadTotal': instance.capacidadTotal,
      'asientosReservados': instance.asientosReservados,
      'estado': instance.estado,
      'puertaSalida': instance.puertaSalida,
      'salidaEstimada': instance.salidaEstimada,
      'retrasoMinutos': instance.retrasoMinutos,
    };

_AsientoReservado _$AsientoReservadoFromJson(Map<String, dynamic> json) =>
    _AsientoReservado(
      asiento: json['asiento'] as String,
      pnr: json['pnr'] as String? ?? '',
      numeroOrden: json['numeroOrden'] as String?,
    );

Map<String, dynamic> _$AsientoReservadoToJson(_AsientoReservado instance) =>
    <String, dynamic>{
      'asiento': instance.asiento,
      'pnr': instance.pnr,
      'numeroOrden': instance.numeroOrden,
    };

_AccionVuelo _$AccionVueloFromJson(Map<String, dynamic> json) => _AccionVuelo(
  reservasAfectadas: (json['reservasAfectadas'] as num?)?.toInt() ?? 0,
  estado: json['estado'] as String?,
);

Map<String, dynamic> _$AccionVueloToJson(_AccionVuelo instance) =>
    <String, dynamic>{
      'reservasAfectadas': instance.reservasAfectadas,
      'estado': instance.estado,
    };

_CambioEstadoVuelo _$CambioEstadoVueloFromJson(Map<String, dynamic> json) =>
    _CambioEstadoVuelo(
      previousStatus: json['previousStatus'] as String? ?? '',
      affectedBookings: (json['affectedBookings'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$CambioEstadoVueloToJson(_CambioEstadoVuelo instance) =>
    <String, dynamic>{
      'previousStatus': instance.previousStatus,
      'affectedBookings': instance.affectedBookings,
    };

_AdminAeropuerto _$AdminAeropuertoFromJson(Map<String, dynamic> json) =>
    _AdminAeropuerto(
      iata: json['iata'] as String,
      ciudad: json['ciudad'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      pais: json['pais'] as String? ?? '',
      paisNombre: json['paisNombre'] as String? ?? '',
      zonaHoraria: json['zonaHoraria'] as String? ?? '',
      vuelos: (json['vuelos'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$AdminAeropuertoToJson(_AdminAeropuerto instance) =>
    <String, dynamic>{
      'iata': instance.iata,
      'ciudad': instance.ciudad,
      'nombre': instance.nombre,
      'pais': instance.pais,
      'paisNombre': instance.paisNombre,
      'zonaHoraria': instance.zonaHoraria,
      'vuelos': instance.vuelos,
    };

_ReservaVuelo _$ReservaVueloFromJson(Map<String, dynamic> json) =>
    _ReservaVuelo(
      vueloId: json['vueloId'] as String,
      codigoVuelo: json['codigoVuelo'] as String,
      origen: json['origen'] as String,
      destino: json['destino'] as String,
      salida: json['salida'] as String,
      estado: json['estado'] as String? ?? '',
    );

Map<String, dynamic> _$ReservaVueloToJson(_ReservaVuelo instance) =>
    <String, dynamic>{
      'vueloId': instance.vueloId,
      'codigoVuelo': instance.codigoVuelo,
      'origen': instance.origen,
      'destino': instance.destino,
      'salida': instance.salida,
      'estado': instance.estado,
    };

_ReservaAsiento _$ReservaAsientoFromJson(Map<String, dynamic> json) =>
    _ReservaAsiento(
      vueloId: json['vueloId'] as String,
      asiento: json['asiento'] as String,
    );

Map<String, dynamic> _$ReservaAsientoToJson(_ReservaAsiento instance) =>
    <String, dynamic>{'vueloId': instance.vueloId, 'asiento': instance.asiento};

_ReservaPasajero _$ReservaPasajeroFromJson(Map<String, dynamic> json) =>
    _ReservaPasajero(
      passengerId: json['passengerId'] as String,
      travellerId: json['travellerId'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      tipoDocumento: json['tipoDocumento'] as String? ?? '',
      documento: json['documento'] as String? ?? '',
      asientos:
          (json['asientos'] as List<dynamic>?)
              ?.map((e) => ReservaAsiento.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ReservaAsiento>[],
      checkIn: json['checkIn'] as bool? ?? false,
    );

Map<String, dynamic> _$ReservaPasajeroToJson(_ReservaPasajero instance) =>
    <String, dynamic>{
      'passengerId': instance.passengerId,
      'travellerId': instance.travellerId,
      'nombre': instance.nombre,
      'tipoDocumento': instance.tipoDocumento,
      'documento': instance.documento,
      'asientos': instance.asientos,
      'checkIn': instance.checkIn,
    };

_ReservaSocio _$ReservaSocioFromJson(Map<String, dynamic> json) =>
    _ReservaSocio(
      partnerId: json['partnerId'] as String? ?? '',
      partnerOrderId: json['partnerOrderId'] as String?,
    );

Map<String, dynamic> _$ReservaSocioToJson(_ReservaSocio instance) =>
    <String, dynamic>{
      'partnerId': instance.partnerId,
      'partnerOrderId': instance.partnerOrderId,
    };

_ReservaTotal _$ReservaTotalFromJson(Map<String, dynamic> json) =>
    _ReservaTotal(
      currency: json['currency'] as String? ?? 'USD',
      total: json['total'] as String? ?? '0.00',
    );

Map<String, dynamic> _$ReservaTotalToJson(_ReservaTotal instance) =>
    <String, dynamic>{'currency': instance.currency, 'total': instance.total};

_ReservaImportes _$ReservaImportesFromJson(Map<String, dynamic> json) =>
    _ReservaImportes(
      total: json['total'] as String,
      moneda: json['moneda'] as String? ?? 'USD',
      base: json['base'] as String?,
      impuestos: json['impuestos'] as String?,
      reembolso: json['reembolso'] as String?,
      penalidad: json['penalidad'] as String?,
    );

Map<String, dynamic> _$ReservaImportesToJson(_ReservaImportes instance) =>
    <String, dynamic>{
      'total': instance.total,
      'moneda': instance.moneda,
      'base': instance.base,
      'impuestos': instance.impuestos,
      'reembolso': instance.reembolso,
      'penalidad': instance.penalidad,
    };

_CambioReserva _$CambioReservaFromJson(Map<String, dynamic> json) =>
    _CambioReserva(
      en: json['en'] as String,
      descripcion: json['descripcion'] as String? ?? '',
    );

Map<String, dynamic> _$CambioReservaToJson(_CambioReserva instance) =>
    <String, dynamic>{'en': instance.en, 'descripcion': instance.descripcion};

_AdminReserva _$AdminReservaFromJson(Map<String, dynamic> json) =>
    _AdminReserva(
      bookingId: json['bookingId'] as String,
      pnr: json['pnr'] as String,
      status: json['status'] as String,
      total: ReservaTotal.fromJson(json['total'] as Map<String, dynamic>),
      canal: json['canal'] as String? ?? 'DIRECTO',
      socio: json['socio'] == null
          ? null
          : ReservaSocio.fromJson(json['socio'] as Map<String, dynamic>),
      paymentReference: json['paymentReference'] as String? ?? '',
      paymentProvider: json['paymentProvider'] as String?,
      importes: json['importes'] == null
          ? null
          : ReservaImportes.fromJson(json['importes'] as Map<String, dynamic>),
      creadaEn: json['creadaEn'] as String? ?? '',
      vuelos:
          (json['vuelos'] as List<dynamic>?)
              ?.map((e) => ReservaVuelo.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ReservaVuelo>[],
      pasajeros:
          (json['pasajeros'] as List<dynamic>?)
              ?.map((e) => ReservaPasajero.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ReservaPasajero>[],
      billetes: (json['billetes'] as num?)?.toInt() ?? 0,
      cambios:
          (json['cambios'] as List<dynamic>?)
              ?.map((e) => CambioReserva.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CambioReserva>[],
    );

Map<String, dynamic> _$AdminReservaToJson(_AdminReserva instance) =>
    <String, dynamic>{
      'bookingId': instance.bookingId,
      'pnr': instance.pnr,
      'status': instance.status,
      'total': instance.total,
      'canal': instance.canal,
      'socio': instance.socio,
      'paymentReference': instance.paymentReference,
      'paymentProvider': instance.paymentProvider,
      'importes': instance.importes,
      'creadaEn': instance.creadaEn,
      'vuelos': instance.vuelos,
      'pasajeros': instance.pasajeros,
      'billetes': instance.billetes,
      'cambios': instance.cambios,
    };

_CotizacionCancelacion _$CotizacionCancelacionFromJson(
  Map<String, dynamic> json,
) => _CotizacionCancelacion(
  quoteId: json['quoteId'] as String,
  isRefundable: json['isRefundable'] as bool? ?? false,
  refundAmount: json['refundAmount'] as String? ?? '0.00',
  penaltyAmount: json['penaltyAmount'] as String? ?? '0.00',
  currency: json['currency'] as String? ?? 'USD',
  expiresAt: json['expiresAt'] as String? ?? '',
);

Map<String, dynamic> _$CotizacionCancelacionToJson(
  _CotizacionCancelacion instance,
) => <String, dynamic>{
  'quoteId': instance.quoteId,
  'isRefundable': instance.isRefundable,
  'refundAmount': instance.refundAmount,
  'penaltyAmount': instance.penaltyAmount,
  'currency': instance.currency,
  'expiresAt': instance.expiresAt,
};

_CancelacionResultado _$CancelacionResultadoFromJson(
  Map<String, dynamic> json,
) => _CancelacionResultado(
  status: json['status'] as String? ?? '',
  refundAmount: json['refundAmount'] as String? ?? '0.00',
  penaltyAmount: json['penaltyAmount'] as String? ?? '0.00',
  currency: json['currency'] as String? ?? 'USD',
);

Map<String, dynamic> _$CancelacionResultadoToJson(
  _CancelacionResultado instance,
) => <String, dynamic>{
  'status': instance.status,
  'refundAmount': instance.refundAmount,
  'penaltyAmount': instance.penaltyAmount,
  'currency': instance.currency,
};
