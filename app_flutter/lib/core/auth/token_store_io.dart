import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ram_alliance_app/core/auth/token_store.dart';

/// Android y Windows: almacenamiento seguro del sistema.
TokenStore createTokenStore() => _SecureTokenStore();

class _SecureTokenStore implements TokenStore {
  static const _storage = FlutterSecureStorage();
  String? _memory;

  @override
  Future<String?> read() async {
    try {
      return _memory = await _storage.read(key: tokenStorageKey);
    } on Object {
      return _memory;
    }
  }

  @override
  Future<void> write(String? token) async {
    _memory = token;
    try {
      if (token == null) {
        await _storage.delete(key: tokenStorageKey);
      } else {
        await _storage.write(key: tokenStorageKey, value: token);
      }
    } on Object {
      // Almacén no disponible: la copia en memoria basta durante la ejecución.
    }
  }
}
