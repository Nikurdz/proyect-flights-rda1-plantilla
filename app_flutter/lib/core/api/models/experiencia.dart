import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ram_alliance_app/core/api/models/monto.dart';

part 'experiencia.freezed.dart';
part 'experiencia.g.dart';

/// Una experiencia del catálogo de los socios (`ExperienciaViewDto`).
@freezed
abstract class ExperienciaView with _$ExperienciaView {
  const factory ExperienciaView({
    required String id,
    required Monto precio,
    @Default('') String proveedor,
    @Default('') String tipo,
    @Default('') String nombre,
    @Default('') String descripcion,
    String? duracion,
    String? imagenUrl,
    @Default(false) bool cancelacionGratis,
    @Default(<String>[]) List<String> categorias,
  }) = _ExperienciaView;

  factory ExperienciaView.fromJson(Map<String, dynamic> json) =>
      _$ExperienciaViewFromJson(json);
}

/// `GET experiencias`: una página del catálogo y el total que coincide.
@freezed
abstract class ExperienciasPagina with _$ExperienciasPagina {
  const factory ExperienciasPagina({
    @Default(<ExperienciaView>[]) List<ExperienciaView> items,
    @Default(0) int total,
  }) = _ExperienciasPagina;

  factory ExperienciasPagina.fromJson(Map<String, dynamic> json) =>
      _$ExperienciasPaginaFromJson(json);
}

/// La experiencia a la que se refiere una reserva.
@freezed
abstract class ExperienciaRef with _$ExperienciaRef {
  const factory ExperienciaRef({
    @Default('') String id,
    @Default('') String nombre,
    @Default('') String proveedor,
  }) = _ExperienciaRef;

  factory ExperienciaRef.fromJson(Map<String, dynamic> json) =>
      _$ExperienciaRefFromJson(json);
}

/// Una reserva de una experiencia (`ReservaExternaViewDto`).
@freezed
abstract class ReservaExterna with _$ReservaExterna {
  const factory ReservaExterna({
    required String id,
    required String estado,
    required ExperienciaRef experiencia,
    required String fecha,
    required Monto total,
    String? hora,
    @Default(1) int cantidad,
    String? referenciaProveedor,
    String? factura,
    String? motivo,
    @Default(false) bool cancelacionGratis,
    @Default('') String creadaEn,
  }) = _ReservaExterna;

  factory ReservaExterna.fromJson(Map<String, dynamic> json) =>
      _$ReservaExternaFromJson(json);
}
