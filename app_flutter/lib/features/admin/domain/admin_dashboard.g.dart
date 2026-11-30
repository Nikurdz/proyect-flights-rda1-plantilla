// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_dashboard.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DashKpis _$DashKpisFromJson(Map<String, dynamic> json) => _DashKpis(
  ingresosMinor: (json['ingresosMinor'] as num?)?.toInt() ?? 0,
  ordenesEmitidas: (json['ordenesEmitidas'] as num?)?.toInt() ?? 0,
  ticketPromedioMinor: (json['ticketPromedioMinor'] as num?)?.toInt() ?? 0,
  pasajeros: (json['pasajeros'] as num?)?.toInt() ?? 0,
  conversion: (json['conversion'] as num?)?.toDouble(),
  tasaCancelacion: (json['tasaCancelacion'] as num?)?.toDouble(),
  reembolsosMinor: (json['reembolsosMinor'] as num?)?.toInt() ?? 0,
  ocupacionFutura: (json['ocupacionFutura'] as num?)?.toDouble(),
  vuelosAgotados: (json['vuelosAgotados'] as num?)?.toInt() ?? 0,
  rechazoDePago: (json['rechazoDePago'] as num?)?.toDouble(),
);

Map<String, dynamic> _$DashKpisToJson(_DashKpis instance) => <String, dynamic>{
  'ingresosMinor': instance.ingresosMinor,
  'ordenesEmitidas': instance.ordenesEmitidas,
  'ticketPromedioMinor': instance.ticketPromedioMinor,
  'pasajeros': instance.pasajeros,
  'conversion': instance.conversion,
  'tasaCancelacion': instance.tasaCancelacion,
  'reembolsosMinor': instance.reembolsosMinor,
  'ocupacionFutura': instance.ocupacionFutura,
  'vuelosAgotados': instance.vuelosAgotados,
  'rechazoDePago': instance.rechazoDePago,
};

_DashDia _$DashDiaFromJson(Map<String, dynamic> json) => _DashDia(
  fecha: json['fecha'] as String,
  ordenes: (json['ordenes'] as num?)?.toInt() ?? 0,
  emitidas: (json['emitidas'] as num?)?.toInt() ?? 0,
  ingresosMinor: (json['ingresosMinor'] as num?)?.toInt() ?? 0,
  ofertas: (json['ofertas'] as num?)?.toInt() ?? 0,
  cancelaciones: (json['cancelaciones'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$DashDiaToJson(_DashDia instance) => <String, dynamic>{
  'fecha': instance.fecha,
  'ordenes': instance.ordenes,
  'emitidas': instance.emitidas,
  'ingresosMinor': instance.ingresosMinor,
  'ofertas': instance.ofertas,
  'cancelaciones': instance.cancelaciones,
};

_DashEtapa _$DashEtapaFromJson(Map<String, dynamic> json) => _DashEtapa(
  etapa: json['etapa'] as String,
  valor: (json['valor'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$DashEtapaToJson(_DashEtapa instance) =>
    <String, dynamic>{'etapa': instance.etapa, 'valor': instance.valor};

_DashRuta _$DashRutaFromJson(Map<String, dynamic> json) => _DashRuta(
  ruta: json['ruta'] as String,
  reservas: (json['reservas'] as num?)?.toInt() ?? 0,
  canceladas: (json['canceladas'] as num?)?.toInt() ?? 0,
  ingresos: (json['ingresos'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$DashRutaToJson(_DashRuta instance) => <String, dynamic>{
  'ruta': instance.ruta,
  'reservas': instance.reservas,
  'canceladas': instance.canceladas,
  'ingresos': instance.ingresos,
};

_DashOcupacion _$DashOcupacionFromJson(Map<String, dynamic> json) =>
    _DashOcupacion(
      ruta: json['ruta'] as String,
      vuelos: (json['vuelos'] as num?)?.toInt() ?? 0,
      capacidad: (json['capacidad'] as num?)?.toInt() ?? 0,
      libres: (json['libres'] as num?)?.toInt() ?? 0,
      agotados: (json['agotados'] as num?)?.toInt() ?? 0,
      ocupacion: (json['ocupacion'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$DashOcupacionToJson(_DashOcupacion instance) =>
    <String, dynamic>{
      'ruta': instance.ruta,
      'vuelos': instance.vuelos,
      'capacidad': instance.capacidad,
      'libres': instance.libres,
      'agotados': instance.agotados,
      'ocupacion': instance.ocupacion,
    };

_DashPosventa _$DashPosventaFromJson(Map<String, dynamic> json) =>
    _DashPosventa(
      maletasExtra: (json['maletasExtra'] as num?)?.toInt() ?? 0,
      ingresosEquipajeMinor:
          (json['ingresosEquipajeMinor'] as num?)?.toInt() ?? 0,
      cambiosDeFecha: (json['cambiosDeFecha'] as num?)?.toInt() ?? 0,
      cancelaciones: (json['cancelaciones'] as num?)?.toInt() ?? 0,
      checkIns: (json['checkIns'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$DashPosventaToJson(_DashPosventa instance) =>
    <String, dynamic>{
      'maletasExtra': instance.maletasExtra,
      'ingresosEquipajeMinor': instance.ingresosEquipajeMinor,
      'cambiosDeFecha': instance.cambiosDeFecha,
      'cancelaciones': instance.cancelaciones,
      'checkIns': instance.checkIns,
    };

_DashWebhooks _$DashWebhooksFromJson(Map<String, dynamic> json) =>
    _DashWebhooks(
      entregasPendientes: (json['entregasPendientes'] as num?)?.toInt() ?? 0,
      entregasEntregadas: (json['entregasEntregadas'] as num?)?.toInt() ?? 0,
      entregasMuertas: (json['entregasMuertas'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$DashWebhooksToJson(_DashWebhooks instance) =>
    <String, dynamic>{
      'entregasPendientes': instance.entregasPendientes,
      'entregasEntregadas': instance.entregasEntregadas,
      'entregasMuertas': instance.entregasMuertas,
    };

_AdminDashboard _$AdminDashboardFromJson(Map<String, dynamic> json) =>
    _AdminDashboard(
      dias: (json['dias'] as num).toInt(),
      moneda: json['moneda'] as String? ?? 'USD',
      generadoEn: json['generadoEn'] as String? ?? '',
      desde: json['desde'] as String? ?? '',
      hasta: json['hasta'] as String? ?? '',
      kpis: json['kpis'] == null
          ? const DashKpis()
          : DashKpis.fromJson(json['kpis'] as Map<String, dynamic>),
      serie:
          (json['serie'] as List<dynamic>?)
              ?.map((e) => DashDia.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DashDia>[],
      embudo:
          (json['embudo'] as List<dynamic>?)
              ?.map((e) => DashEtapa.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DashEtapa>[],
      ordenesPorEstado:
          (json['ordenesPorEstado'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      pagosPorEstado:
          (json['pagosPorEstado'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      ofertasPorEstado:
          (json['ofertasPorEstado'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      notificacionesPorEstado:
          (json['notificacionesPorEstado'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      pasajerosPorTipo:
          (json['pasajerosPorTipo'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const <String, int>{},
      topRutas:
          (json['topRutas'] as List<dynamic>?)
              ?.map((e) => DashRuta.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DashRuta>[],
      ocupacionPorRuta:
          (json['ocupacionPorRuta'] as List<dynamic>?)
              ?.map((e) => DashOcupacion.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DashOcupacion>[],
      posventa: json['posventa'] == null
          ? const DashPosventa()
          : DashPosventa.fromJson(json['posventa'] as Map<String, dynamic>),
      webhooks: json['webhooks'] == null
          ? const DashWebhooks()
          : DashWebhooks.fromJson(json['webhooks'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$AdminDashboardToJson(_AdminDashboard instance) =>
    <String, dynamic>{
      'dias': instance.dias,
      'moneda': instance.moneda,
      'generadoEn': instance.generadoEn,
      'desde': instance.desde,
      'hasta': instance.hasta,
      'kpis': instance.kpis,
      'serie': instance.serie,
      'embudo': instance.embudo,
      'ordenesPorEstado': instance.ordenesPorEstado,
      'pagosPorEstado': instance.pagosPorEstado,
      'ofertasPorEstado': instance.ofertasPorEstado,
      'notificacionesPorEstado': instance.notificacionesPorEstado,
      'pasajerosPorTipo': instance.pasajerosPorTipo,
      'topRutas': instance.topRutas,
      'ocupacionPorRuta': instance.ocupacionPorRuta,
      'posventa': instance.posventa,
      'webhooks': instance.webhooks,
    };
