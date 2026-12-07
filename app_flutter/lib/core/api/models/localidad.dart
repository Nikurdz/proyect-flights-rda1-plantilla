import 'package:freezed_annotation/freezed_annotation.dart';

part 'localidad.freezed.dart';
part 'localidad.g.dart';

/// Aeropuerto o ciudad (`LocalidadViewDto`).
@freezed
abstract class Localidad with _$Localidad {
  const factory Localidad({
    required String iata,
    required String ciudad,
    required String nombre,
    required String pais,
    required String paisNombre,
    required String zonaHoraria,
  }) = _Localidad;

  factory Localidad.fromJson(Map<String, dynamic> json) =>
      _$LocalidadFromJson(json);
}
