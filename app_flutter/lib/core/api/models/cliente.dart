import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';

part 'cliente.freezed.dart';
part 'cliente.g.dart';

/// `GET clientes/me` (`ClienteViewDto`): el perfil de quien tiene cuenta.
@freezed
abstract class ClienteView with _$ClienteView {
  const factory ClienteView({
    @Default('') String clienteId,
    @Default('') String correo,
    @Default(false) bool correoVerificado,
    @Default('') String nombres,
    @Default('') String apellidos,
    @Default('') String numeroSocio,
    @Default(false) bool consentimientoMarketing,
  }) = _ClienteView;

  factory ClienteView.fromJson(Map<String, dynamic> json) =>
      _$ClienteViewFromJson(json);
}

/// Una página del historial de órdenes (`OrdenesPaginaViewDto`): sin
/// `nextCursor` no hay más.
@freezed
abstract class OrdenesPagina with _$OrdenesPagina {
  const factory OrdenesPagina({
    @Default(<OrdenView>[]) List<OrdenView> items,
    String? nextCursor,
  }) = _OrdenesPagina;

  factory OrdenesPagina.fromJson(Map<String, dynamic> json) =>
      _$OrdenesPaginaFromJson(json);
}
