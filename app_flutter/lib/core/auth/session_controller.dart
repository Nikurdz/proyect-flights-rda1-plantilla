import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/api/data/auth_repository.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session.dart';
import 'package:ram_alliance_app/core/auth/token_store.dart';

/// Almacén del token. `main` lo sustituye por el de la plataforma.
final tokenStoreProvider = Provider<TokenStore>((ref) => MemoryTokenStore());

/// Token leído del almacén antes de arrancar la interfaz (así el router y las
/// guardas conocen la sesión desde el primer fotograma).
final initialTokenProvider = Provider<String?>((ref) => null);

/// Sesión actual: el token y lo que dice de quién somos.
class SessionState {
  const SessionState({this.token, this.session});

  final String? token;
  final Session? session;

  bool get isSignedIn => session != null;
}

SessionState _stateFor(String? token) {
  final session = Session.fromToken(token);
  // Un token vencido o ilegible no sirve: se olvida.
  return session == null
      ? const SessionState()
      : SessionState(token: token, session: session);
}

/// Sesión reactiva: cambia al iniciar sesión, salir o cuando la API rechaza el
/// token (401).
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() => _stateFor(ref.watch(initialTokenProvider));

  Future<void> _accept(String? token) async {
    final next = _stateFor(token);
    state = next;
    await ref.read(tokenStoreProvider).write(next.token);
  }

  /// Inicia sesión con correo y contraseña. Lanza `ProblemDetails` si falla.
  Future<void> login(String correo, String contrasena) async {
    final repo = ref.read(authRepositoryProvider);
    final token = await repo.login(correo: correo, contrasena: contrasena);
    await _accept(token.accessToken);
  }

  /// Crea una sesión de invitado (comprar sin cuenta).
  Future<void> loginGuest() async {
    final token = await ref.read(authRepositoryProvider).guest();
    await _accept(token.accessToken);
  }

  /// Cierra la sesión y olvida el token. Los datos en caché por sesión se
  /// invalidan porque dependen de [sessionProvider].
  Future<void> logout() => _accept(null);
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

/// Garantiza una sesión (invitado si no hay ninguna) antes de pedir datos.
final ensureSessionProvider = FutureProvider<Session>((ref) async {
  var current = ref.read(sessionProvider);
  if (!current.isSignedIn) {
    await ref.read(sessionProvider.notifier).loginGuest();
    current = ref.read(sessionProvider);
  }
  return current.session!;
});

/// Para inyectar el repositorio de autenticación sin dependencia circular.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);
