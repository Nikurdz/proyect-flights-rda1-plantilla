import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/api/models/token_view.dart';

/// `POST auth/login` y `POST auth/invitado`.
class AuthRepository {
  const AuthRepository(this._api);

  final ApiClient _api;

  Future<TokenView> login({
    required String correo,
    required String contrasena,
  }) async {
    final data = await _api.post(
      'auth/login',
      body: {'correo': correo, 'contrasena': contrasena},
      skipAuth: true,
    );
    return TokenView.fromJson(data! as Map<String, dynamic>);
  }

  /// Sesión de invitado: permite comprar sin cuenta.
  Future<TokenView> guest() async {
    final data = await _api.post('auth/invitado', skipAuth: true);
    return TokenView.fromJson(data! as Map<String, dynamic>);
  }
}
