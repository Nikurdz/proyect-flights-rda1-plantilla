import 'package:ram_alliance_app/core/auth/token_store.dart';
import 'package:web/web.dart' as web;

/// Web: `sessionStorage`, el mismo comportamiento que el frontend React.
TokenStore createTokenStore() => _SessionStorageTokenStore();

class _SessionStorageTokenStore implements TokenStore {
  String? _memory;

  @override
  Future<String?> read() async {
    try {
      return _memory = web.window.sessionStorage.getItem(tokenStorageKey);
    } on Object {
      return _memory;
    }
  }

  @override
  Future<void> write(String? token) async {
    _memory = token;
    try {
      if (token == null) {
        web.window.sessionStorage.removeItem(tokenStorageKey);
      } else {
        web.window.sessionStorage.setItem(tokenStorageKey, token);
      }
    } on Object {
      // sessionStorage no disponible: la copia en memoria basta en esta pestaña.
    }
  }
}
