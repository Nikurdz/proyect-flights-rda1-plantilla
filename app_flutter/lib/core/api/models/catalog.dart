import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ram_alliance_app/core/api/models/monto.dart';

part 'catalog.freezed.dart';
part 'catalog.g.dart';

/// Aerolínea de un vuelo.
@freezed
abstract class OperadorRef with _$OperadorRef {
  const factory OperadorRef({
    @Default('') String codigo,
    @Default('') String nombre,
  }) = _OperadorRef;

  factory OperadorRef.fromJson(Map<String, dynamic> json) =>
      _$OperadorRefFromJson(json);
}

/// Aeropuerto dentro de un itinerario.
@freezed
abstract class AeropuertoRef with _$AeropuertoRef {
  const factory AeropuertoRef({
    required String iata,
    @Default('') String ciudad,
    @Default('') String nombre,
  }) = _AeropuertoRef;

  factory AeropuertoRef.fromJson(Map<String, dynamic> json) =>
      _$AeropuertoRefFromJson(json);
}

/// Un vuelo directo de la búsqueda (`ItinerarioDto`).
@freezed
abstract class Itinerario with _$Itinerario {
  const factory Itinerario({
    required String itinerarioId,
    required String numeroVuelo,
    required AeropuertoRef origen,
    required AeropuertoRef destino,
    required String salida,
    required String llegada,
    OperadorRef? operador,
    @Default(0) int duracionMinutos,
    @Default(0) int escalas,
    @Default(false) bool cruceDeDia,
    Monto? precioDesde,
    @Default('') String familiaDesde,
    @Default(<String>[]) List<String> distintivos,
    @Default(false) bool ultimosAsientos,
    @Default(false) bool agotado,
  }) = _Itinerario;

  factory Itinerario.fromJson(Map<String, dynamic> json) =>
      _$ItinerarioFromJson(json);
}

@freezed
abstract class FechaAlternativa with _$FechaAlternativa {
  const factory FechaAlternativa({
    required String fecha,
    required Monto precioDesde,
  }) = _FechaAlternativa;

  factory FechaAlternativa.fromJson(Map<String, dynamic> json) =>
      _$FechaAlternativaFromJson(json);
}

/// Un tramo de la búsqueda: ida o vuelta (`TrayectoDisponibleDto`).
@freezed
abstract class TrayectoDisponible with _$TrayectoDisponible {
  const factory TrayectoDisponible({
    required String sentido,
    required String fecha,
    String? origen,
    String? destino,
    @Default(<Itinerario>[]) List<Itinerario> itinerarios,
    @Default(<FechaAlternativa>[]) List<FechaAlternativa> fechasAlternativas,
  }) = _TrayectoDisponible;

  factory TrayectoDisponible.fromJson(Map<String, dynamic> json) =>
      _$TrayectoDisponibleFromJson(json);
}

/// Respuesta de `GET disponibilidad` (`DisponibilidadViewDto`).
@freezed
abstract class DisponibilidadView with _$DisponibilidadView {
  const factory DisponibilidadView({
    @Default('ec') String mercado,
    @Default('USD') String moneda,
    @Default(<TrayectoDisponible>[]) List<TrayectoDisponible> trayectos,
    @Default(false) bool sinDisponibilidad,
  }) = _DisponibilidadView;

  factory DisponibilidadView.fromJson(Map<String, dynamic> json) =>
      _$DisponibilidadViewFromJson(json);
}

/// Condiciones de una familia tarifaria. La API no define su esquema: se lee
/// con tolerancia, igual que `FareFamilyCard` de React.
class CondicionesFamilia {
  const CondicionesFamilia({
    this.equipajeManoIncluido = false,
    this.equipajeManoKg = 0,
    this.equipajeBodegaPiezas = 0,
    this.cambioPermitido = false,
    this.devolucionPermitida = false,
    this.seleccionAsientoIncluida = false,
  });

  factory CondicionesFamilia.fromJson(Object? json) {
    final map = json is Map<String, dynamic> ? json : const <String, dynamic>{};
    Map<String, dynamic> sub(String key) {
      final v = map[key];
      return v is Map<String, dynamic> ? v : const <String, dynamic>{};
    }

    return CondicionesFamilia(
      equipajeManoIncluido: sub('equipajeMano')['incluido'] == true,
      equipajeManoKg: (sub('equipajeMano')['kg'] as num?)?.toInt() ?? 0,
      equipajeBodegaPiezas:
          (sub('equipajeBodega')['piezas'] as num?)?.toInt() ?? 0,
      cambioPermitido: sub('cambio')['permitido'] == true,
      devolucionPermitida: sub('devolucion')['permitida'] == true,
      seleccionAsientoIncluida: sub('seleccionAsiento')['incluida'] == true,
    );
  }

  final bool equipajeManoIncluido;
  final int equipajeManoKg;
  final int equipajeBodegaPiezas;
  final bool cambioPermitido;
  final bool devolucionPermitida;
  final bool seleccionAsientoIncluida;
}

/// Una tarifa del vuelo: Basic, Light o Full (`FamiliaTarifariaDto`).
class FamiliaTarifaria {
  const FamiliaTarifaria({
    required this.codigo,
    required this.nombre,
    required this.totalGrupo,
    required this.condiciones,
    this.asientosDisponibles = 0,
  });

  factory FamiliaTarifaria.fromJson(Map<String, dynamic> json) {
    final total = json['totalGrupo'];
    return FamiliaTarifaria(
      codigo: json['codigo']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? '',
      totalGrupo: total is Map<String, dynamic>
          ? Monto.fromJson(total)
          : const Monto(),
      condiciones: CondicionesFamilia.fromJson(json['condiciones']),
      asientosDisponibles: (json['asientosDisponibles'] as num?)?.toInt() ?? 0,
    );
  }

  final String codigo;
  final String nombre;
  final Monto totalGrupo;
  final CondicionesFamilia condiciones;
  final int asientosDisponibles;

  /// Nombre para mostrar: el de la API o, si falta, el código.
  String get displayName => nombre.isEmpty ? codigo : nombre;
}

/// Respuesta de `GET itinerarios/{id}/tarifas` (`TarifasViewDto`).
class TarifasView {
  const TarifasView({
    required this.itinerarioId,
    required this.familias,
    this.vigenteHasta,
  });

  factory TarifasView.fromJson(Map<String, dynamic> json) {
    final list = json['familias'];
    return TarifasView(
      itinerarioId: json['itinerarioId']?.toString() ?? '',
      vigenteHasta: json['vigenteHasta']?.toString(),
      familias: [
        if (list is List)
          for (final f in list)
            if (f is Map<String, dynamic>) FamiliaTarifaria.fromJson(f),
      ],
    );
  }

  final String itinerarioId;
  final String? vigenteHasta;
  final List<FamiliaTarifaria> familias;
}
