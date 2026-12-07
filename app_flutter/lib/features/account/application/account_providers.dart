import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/api/models/cliente.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/features/account/data/account_repository.dart';

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => AccountRepository(ref.watch(apiClientProvider)),
);

/// El perfil de quien tiene cuenta. Depende de quién es (`ownerId`), así que
/// nadie hereda el de otra persona al cambiar de sesión.
class PerfilController extends AsyncNotifier<ClienteView?> {
  @override
  Future<ClienteView?> build() async {
    final session = ref.watch(sessionProvider).session;
    if (session == null || !session.isCustomer) return null;
    return await ref.watch(accountRepositoryProvider).perfil();
  }

  /// Guarda la preferencia y deja el perfil actualizado.
  Future<void> setMarketing({required bool value}) async {
    final updated = await ref
        .read(accountRepositoryProvider)
        .actualizarPreferencias(consentimientoMarketing: value);
    state = AsyncData(updated);
  }
}

final perfilProvider = AsyncNotifierProvider<PerfilController, ClienteView?>(
  PerfilController.new,
);

/// Las órdenes cargadas del historial y si hay más (`useInfiniteQuery`).
class HistorialState {
  const HistorialState({
    this.items = const [],
    this.nextCursor,
    this.loadingMore = false,
    this.moreError,
  });

  final List<OrdenView> items;
  final String? nextCursor;
  final bool loadingMore;

  /// Falló «Cargar más»: las órdenes ya cargadas se conservan.
  final Object? moreError;

  bool get hasMore => nextCursor != null;

  HistorialState copyWith({
    List<OrdenView>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? loadingMore,
    Object? moreError,
  }) => HistorialState(
    items: items ?? this.items,
    nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
    loadingMore: loadingMore ?? this.loadingMore,
    moreError: moreError,
  );
}

/// Historial de órdenes con paginación por cursor: la primera página al
/// abrir, y cada «Cargar más» agrega la siguiente.
class HistorialController extends AsyncNotifier<HistorialState> {
  static const pageSize = 10;

  @override
  Future<HistorialState> build() async {
    final session = ref.watch(sessionProvider).session;
    if (session == null || !session.isCustomer) return const HistorialState();
    final page = await ref.watch(accountRepositoryProvider).historial();
    return HistorialState(items: page.items, nextCursor: page.nextCursor);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final page = await ref
          .read(accountRepositoryProvider)
          .historial(cursor: current.nextCursor);
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...page.items],
          nextCursor: page.nextCursor,
          clearCursor: page.nextCursor == null,
        ),
      );
    } on Object catch (error) {
      state = AsyncData(current.copyWith(moreError: error));
    }
  }

  /// Vuelve a pedir desde la primera página (tras agregar un viaje).
  void reload() => ref.invalidateSelf();
}

final historialProvider =
    AsyncNotifierProvider<HistorialController, HistorialState>(
      HistorialController.new,
    );
