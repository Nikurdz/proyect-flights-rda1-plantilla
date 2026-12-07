// Los proveedores con `.family` llevan su tipo en los genéricos de la
// llamada; repetirlo en la variable no aporta.
// ignore_for_file: specify_nonobvious_property_types

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/features/admin/data/admin_repository.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_dashboard.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_models.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(apiClientProvider)),
);

/// Quién opera: las consultas dependen de él para que nadie herede lo de otra
/// sesión (equivale al `ownerId` de las claves de React Query).
final adminOwnerProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider.select((s) => s.session?.ownerId)),
);

/// Filtros aplicados de una lista (clave -> valor, sin vacíos).
class FiltersNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  // ignore: use_setters_to_change_properties
  void apply(Map<String, String> filters) => state = filters;
}

// ---------------------------------------------------------------------------
// Resumen
// ---------------------------------------------------------------------------

/// Ventana del resumen: 7, 30 o 90 días.
class DashboardDiasNotifier extends Notifier<int> {
  @override
  int build() => 30;

  // ignore: use_setters_to_change_properties
  void select(int dias) => state = dias;
}

final dashboardDiasProvider =
    NotifierProvider.autoDispose<DashboardDiasNotifier, int>(
      DashboardDiasNotifier.new,
    );

/// Métricas de la ventana elegida. La página la refresca cada 60 s.
final adminDashboardProvider = FutureProvider.autoDispose<AdminDashboard>((
  ref,
) {
  ref.watch(adminOwnerProvider);
  return ref
      .watch(adminRepositoryProvider)
      .dashboard(ref.watch(dashboardDiasProvider));
});

// ---------------------------------------------------------------------------
// Listas con cursor (órdenes, vuelos)
// ---------------------------------------------------------------------------

/// Las filas cargadas de una lista con cursor y si hay más (`useInfiniteQuery`).
class CursorState<T> {
  const CursorState({
    this.items = const [],
    this.nextCursor,
    this.loadingMore = false,
    this.moreError,
  });

  final List<T> items;
  final String? nextCursor;
  final bool loadingMore;

  /// Falló «Cargar más»: las filas ya cargadas se conservan.
  final Object? moreError;

  bool get hasMore => nextCursor != null;

  CursorState<T> copyWith({
    List<T>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? loadingMore,
    Object? moreError,
  }) => CursorState<T>(
    items: items ?? this.items,
    nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
    loadingMore: loadingMore ?? this.loadingMore,
    moreError: moreError,
  );
}

typedef CursorPage<T> = ({List<T> items, String? nextCursor});

/// Lista con cursor: la primera página al abrir o al cambiar los filtros, y
/// cada «Cargar más» agrega la siguiente.
abstract class CursorListController<T> extends AsyncNotifier<CursorState<T>> {
  /// Lee de `ref` lo que cambia la consulta (filtros, sesión).
  void watchInputs();

  Future<CursorPage<T>> fetch(String? cursor);

  @override
  Future<CursorState<T>> build() async {
    watchInputs();
    final page = await fetch(null);
    return CursorState<T>(items: page.items, nextCursor: page.nextCursor);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final page = await fetch(current.nextCursor);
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
}

final adminOrdersFiltersProvider =
    NotifierProvider.autoDispose<FiltersNotifier, Map<String, String>>(
      FiltersNotifier.new,
    );

class AdminOrdersController extends CursorListController<AdminOrden> {
  late Map<String, String> _filters;

  @override
  void watchInputs() {
    ref.watch(adminOwnerProvider);
    _filters = ref.watch(adminOrdersFiltersProvider);
  }

  @override
  Future<CursorPage<AdminOrden>> fetch(String? cursor) async {
    final page = await ref
        .read(adminRepositoryProvider)
        .ordenes(_filters, cursor: cursor);
    return (items: page.items, nextCursor: page.nextCursor);
  }
}

final adminOrdersProvider =
    AsyncNotifierProvider.autoDispose<
      AdminOrdersController,
      CursorState<AdminOrden>
    >(AdminOrdersController.new);

final adminFlightsFiltersProvider =
    NotifierProvider.autoDispose<FiltersNotifier, Map<String, String>>(
      FiltersNotifier.new,
    );

class AdminFlightsController extends CursorListController<AdminVuelo> {
  late Map<String, String> _filters;

  @override
  void watchInputs() {
    ref.watch(adminOwnerProvider);
    _filters = ref.watch(adminFlightsFiltersProvider);
  }

  @override
  Future<CursorPage<AdminVuelo>> fetch(String? cursor) async {
    final page = await ref
        .read(adminRepositoryProvider)
        .vuelos(_filters, cursor: cursor);
    return (items: page.items, nextCursor: page.nextCursor);
  }
}

final adminFlightsProvider =
    AsyncNotifierProvider.autoDispose<
      AdminFlightsController,
      CursorState<AdminVuelo>
    >(AdminFlightsController.new);

/// Vuelos de una ruta `ORI-DES` (o todos si la clave está vacía), para sugerir
/// duración y tarifa al crear un vuelo.
final adminVuelosDeRutaProvider = FutureProvider.autoDispose
    .family<List<AdminVuelo>, String>((ref, route) async {
      ref.watch(adminOwnerProvider);
      final parts = route.split('-');
      final filters = parts.length == 2
          ? {'origen': parts[0], 'destino': parts[1]}
          : <String, String>{};
      final page = await ref.watch(adminRepositoryProvider).vuelos(filters);
      return page.items;
    });

/// La cabina de un vuelo con sus asientos reservados.
final adminAsientosVueloProvider = FutureProvider.autoDispose
    .family<AdminAsientosVuelo, String>((ref, vueloId) {
      ref.watch(adminOwnerProvider);
      return ref.watch(adminRepositoryProvider).asientosVuelo(vueloId);
    });

// ---------------------------------------------------------------------------
// Reservas de mostrador (página numerada)
// ---------------------------------------------------------------------------

final adminReservasFiltersProvider =
    NotifierProvider.autoDispose<FiltersNotifier, Map<String, String>>(
      FiltersNotifier.new,
    );

class PageNumberNotifier extends Notifier<int> {
  @override
  int build() => 1;

  // ignore: use_setters_to_change_properties
  void go(int page) => state = page;
}

final adminReservasPageProvider =
    NotifierProvider.autoDispose<PageNumberNotifier, int>(
      PageNumberNotifier.new,
    );

final adminReservasProvider = FutureProvider.autoDispose<AdminReservasPagina>((
  ref,
) {
  ref.watch(adminOwnerProvider);
  return ref
      .watch(adminRepositoryProvider)
      .reservas(
        ref.watch(adminReservasFiltersProvider),
        pagina: ref.watch(adminReservasPageProvider),
      );
});

final adminReservaProvider = FutureProvider.autoDispose
    .family<AdminReserva, String>((ref, bookingId) {
      ref.watch(adminOwnerProvider);
      return ref.watch(adminRepositoryProvider).reserva(bookingId);
    });

// ---------------------------------------------------------------------------
// Aeropuertos (página numerada)
// ---------------------------------------------------------------------------

/// Búsqueda del catálogo de aeropuertos: texto, país (2 letras) y página.
typedef AirportQuery = ({String q, String pais, int pagina});

class AirportQueryNotifier extends Notifier<AirportQuery> {
  @override
  AirportQuery build() => (q: '', pais: '', pagina: 1);

  /// Cambiar la búsqueda o el país vuelve a la primera página.
  void search({required String q, required String pais}) =>
      state = (q: q, pais: pais, pagina: 1);

  void goTo(int pagina) =>
      state = (q: state.q, pais: state.pais, pagina: pagina);
}

final adminAirportQueryProvider =
    NotifierProvider.autoDispose<AirportQueryNotifier, AirportQuery>(
      AirportQueryNotifier.new,
    );

final adminAirportsProvider =
    FutureProvider.autoDispose<
      ({List<AdminAeropuerto> items, int total, int pagina})
    >((ref) {
      ref.watch(adminOwnerProvider);
      final query = ref.watch(adminAirportQueryProvider);
      return ref
          .watch(adminRepositoryProvider)
          .aeropuertos(q: query.q, pais: query.pais, pagina: query.pagina);
    });
