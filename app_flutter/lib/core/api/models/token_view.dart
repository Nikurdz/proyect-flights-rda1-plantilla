import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_view.freezed.dart';
part 'token_view.g.dart';

/// Respuesta de `auth/login` y `auth/invitado` (`TokenViewDto`).
@freezed
abstract class TokenView with _$TokenView {
  const factory TokenView({
    required String accessToken,
    @Default('Bearer') String tokenType,
    @Default(0) int expiresIn,
  }) = _TokenView;

  factory TokenView.fromJson(Map<String, dynamic> json) =>
      _$TokenViewFromJson(json);
}
