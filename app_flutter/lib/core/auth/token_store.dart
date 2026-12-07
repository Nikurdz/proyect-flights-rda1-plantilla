/// Almacén del token de acceso. En web usa `sessionStorage` (igual que React);
/// en Android y Windows, `flutter_secure_storage`.
abstract class TokenStore {
  Future<String?> read();
  Future<void> write(String? token);
}

/// Almacén en memoria (pruebas y respaldo).
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this._token]);

  String? _token;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String? token) async => _token = token;
}

/// Clave con la que se guarda el token (misma que el frontend React).
const tokenStorageKey = 'vuelos_access_token';
