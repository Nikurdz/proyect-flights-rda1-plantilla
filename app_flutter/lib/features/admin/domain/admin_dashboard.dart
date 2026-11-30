import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_dashboard.freezed.dart';
part 'admin_dashboard.g.dart';

/// Indicadores de la ventana. `*Minor` son centavos enteros; las tasas van de 0
/// a 1 o `null` si no hay nada que dividir.
@freezed
abstract class DashKpis with _$DashKpis {
  const factory DashKpis({
    @Default(0) int ingresosMinor,
    @Default(0) int ordenesEmitidas,
    @Default(0) int ticketPromedioMinor,
    @Default(0) int pasajeros,
    double? conversion,
    double? tasaCancelacion,
    @Default(0) int reembolsosMinor,
    double? ocupacionFutura,
    @Default(0) int vuelosAgotados,
    double? rechazoDePago,
  }) = _DashKpis;

  factory DashKpis.fromJson(Map<String, dynamic> json) =>
      _$DashKpisFromJson(json);
}

/// Un día de la serie.
@freezed
abstract class DashDia with _$DashDia {
  const factory DashDia({
    required String fecha,
    @Default(0) int ordenes,
    @Default(0) int emitidas,
    @Default(0) int ingresosMinor,
    @Default(0) int ofertas,
    @Default(0) int cancelaciones,
  }) = _DashDia;

  factory DashDia.fromJson(Map<String, dynamic> json) =>
      _$DashDiaFromJson(json);
}

@freezed
abstract class DashEtapa with _$DashEtapa {
  const factory DashEtapa({required String etapa, @Default(0) int valor}) =
      _DashEtapa;

  factory DashEtapa.fromJson(Map<String, dynamic> json) =>
      _$DashEtapaFromJson(json);
}

/// Ruta más reservada (`ingresos` en dólares, no en centavos).
@freezed
abstract class DashRuta with _$DashRuta {
  const factory DashRuta({
    required String ruta,
    @Default(0) int reservas,
    @Default(0) int canceladas,
    @Default(0) double ingresos,
  }) = _DashRuta;

  factory DashRuta.fromJson(Map<String, dynamic> json) =>
      _$DashRutaFromJson(json);
}

@freezed
abstract class DashOcupacion with _$DashOcupacion {
  const factory DashOcupacion({
    required String ruta,
    @Default(0) int vuelos,
    @Default(0) int capacidad,
    @Default(0) int libres,
    @Default(0) int agotados,
    @Default(0) double ocupacion,
  }) = _DashOcupacion;

  factory DashOcupacion.fromJson(Map<String, dynamic> json) =>
      _$DashOcupacionFromJson(json);
}

@freezed
abstract class DashPosventa with _$DashPosventa {
  const factory DashPosventa({
    @Default(0) int maletasExtra,
    @Default(0) int ingresosEquipajeMinor,
    @Default(0) int cambiosDeFecha,
    @Default(0) int cancelaciones,
    @Default(0) int checkIns,
  }) = _DashPosventa;

  factory DashPosventa.fromJson(Map<String, dynamic> json) =>
      _$DashPosventaFromJson(json);
}

@freezed
abstract class DashWebhooks with _$DashWebhooks {
  const factory DashWebhooks({
    @Default(0) int entregasPendientes,
    @Default(0) int entregasEntregadas,
    @Default(0) int entregasMuertas,
  }) = _DashWebhooks;

  factory DashWebhooks.fromJson(Map<String, dynamic> json) =>
      _$DashWebhooksFromJson(json);
}

/// `GET /admin/dashboard`: métricas de negocio de la ventana.
@freezed
abstract class AdminDashboard with _$AdminDashboard {
  const factory AdminDashboard({
    required int dias,
    @Default('USD') String moneda,
    @Default('') String generadoEn,
    @Default('') String desde,
    @Default('') String hasta,
    @Default(DashKpis()) DashKpis kpis,
    @Default(<DashDia>[]) List<DashDia> serie,
    @Default(<DashEtapa>[]) List<DashEtapa> embudo,
    @Default(<String, int>{}) Map<String, int> ordenesPorEstado,
    @Default(<String, int>{}) Map<String, int> pagosPorEstado,
    @Default(<String, int>{}) Map<String, int> ofertasPorEstado,
    @Default(<String, int>{}) Map<String, int> notificacionesPorEstado,
    @Default(<String, int>{}) Map<String, int> pasajerosPorTipo,
    @Default(<DashRuta>[]) List<DashRuta> topRutas,
    @Default(<DashOcupacion>[]) List<DashOcupacion> ocupacionPorRuta,
    @Default(DashPosventa()) DashPosventa posventa,
    @Default(DashWebhooks()) DashWebhooks webhooks,
  }) = _AdminDashboard;

  factory AdminDashboard.fromJson(Map<String, dynamic> json) =>
      _$AdminDashboardFromJson(json);
}
