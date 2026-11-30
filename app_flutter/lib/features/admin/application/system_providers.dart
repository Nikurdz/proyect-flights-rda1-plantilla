// Los proveedores con `.family` llevan su tipo en los genéricos de la
// llamada; repetirlo en la variable no aporta.
// ignore_for_file: specify_nonobvious_property_types

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/features/admin/application/admin_providers.dart';
import 'package:ram_alliance_app/features/admin/data/system_repository.dart';
import 'package:ram_alliance_app/features/admin/domain/system_models.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_models.dart';

final systemRepositoryProvider = Provider<SystemRepository>(
  (ref) => SystemRepository(ref.watch(apiClientProvider)),
);

// ---------------------------------------------------------------------------
// Usuarios
// ---------------------------------------------------------------------------

/// Lo que pide la lista de usuarios: búsqueda, rol y página.
typedef UsuariosQuery = ({String q, String rol, int pagina});

final adminUsuariosProvider = FutureProvider.autoDispose
    .family<UsuariosPagina, UsuariosQuery>((ref, query) {
      ref.watch(adminOwnerProvider);
      return ref
          .watch(systemRepositoryProvider)
          .usuarios(q: query.q, rol: query.rol, pagina: query.pagina);
    });

// ---------------------------------------------------------------------------
// Webhooks
// ---------------------------------------------------------------------------

final adminWebhookSuscripcionesProvider =
    FutureProvider.autoDispose<List<WebhookSuscripcion>>((ref) {
      ref.watch(adminOwnerProvider);
      return ref.watch(systemRepositoryProvider).suscripciones();
    });

/// Lo que pide la lista de entregas: filtros, suscripción elegida y página.
typedef EntregasQuery = ({
  String estado,
  String tipo,
  String owner,
  String? suscripcionId,
  int pagina,
});

final adminWebhookEntregasProvider = FutureProvider.autoDispose
    .family<WebhookEntregasPagina, EntregasQuery>((ref, q) {
      ref.watch(adminOwnerProvider);
      return ref.watch(systemRepositoryProvider).entregas({
        if (q.estado.isNotEmpty) 'estado': q.estado,
        if (q.tipo.isNotEmpty) 'tipo': q.tipo,
        if (q.owner.isNotEmpty) 'owner': q.owner,
        'suscripcionId': ?q.suscripcionId,
      }, pagina: q.pagina);
    });

// ---------------------------------------------------------------------------
// Observabilidad
// ---------------------------------------------------------------------------

final adminObsResumenProvider = FutureProvider.autoDispose
    .family<ObservabilidadResumen, String>((ref, ventana) {
      ref.watch(adminOwnerProvider);
      return ref.watch(systemRepositoryProvider).resumen(ventana);
    });

final adminRuntimeProvider = FutureProvider.autoDispose<ObservabilidadRuntime>((
  ref,
) {
  ref.watch(adminOwnerProvider);
  return ref.watch(systemRepositoryProvider).runtime();
});

// ---------------------------------------------------------------------------
// Trazabilidad
// ---------------------------------------------------------------------------

/// Las filas cargadas de la línea de tiempo y el cursor `antes` de la
/// siguiente página.
class TrazaState {
  const TrazaState({
    this.items = const [],
    this.siguiente,
    this.loadingMore = false,
    this.moreError,
  });

  final List<TrazaItem> items;
  final String? siguiente;
  final bool loadingMore;

  /// Falló «Cargar más»: las filas ya cargadas se conservan.
  final Object? moreError;

  bool get hasMore => siguiente != null;
}

/// Línea de tiempo de un conjunto de filtros: la primera página al abrir y
/// cada «Cargar más» agrega la siguiente.
class TrazaController extends AsyncNotifier<TrazaState> {
  TrazaController(this.form);

  final TrazaForm form;

  Map<String, String> get _filters => toTrazaFiltros(form);

  @override
  Future<TrazaState> build() async {
    ref.watch(adminOwnerProvider);
    final page = await ref
        .read(systemRepositoryProvider)
        .trazabilidad(_filters);
    return TrazaState(items: page.items, siguiente: page.siguiente);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(
      TrazaState(
        items: current.items,
        siguiente: current.siguiente,
        loadingMore: true,
      ),
    );
    try {
      final page = await ref
          .read(systemRepositoryProvider)
          .trazabilidad(_filters, antes: current.siguiente);
      state = AsyncData(
        TrazaState(
          items: [...current.items, ...page.items],
          siguiente: page.siguiente,
        ),
      );
    } on Object catch (error) {
      state = AsyncData(
        TrazaState(
          items: current.items,
          siguiente: current.siguiente,
          moreError: error,
        ),
      );
    }
  }
}

final adminTrazaProvider = AsyncNotifierProvider.autoDispose
    .family<TrazaController, TrazaState, TrazaForm>(TrazaController.new);

/// Un flujo se pide por id de solicitud o por número de orden / PNR.
typedef FlujoQuery = ({String? correlationId, String? numero});

final adminTrazaFlujoProvider = FutureProvider.autoDispose
    .family<TrazaFlujo, FlujoQuery>((ref, q) {
      ref.watch(adminOwnerProvider);
      return ref
          .watch(systemRepositoryProvider)
          .flujo(correlationId: q.correlationId, numero: q.numero);
    });

/// El mapa general del periodo (días de Ecuador).
typedef MapaQuery = ({String? desde, String? hasta});

final adminTrazaMapaProvider = FutureProvider.autoDispose
    .family<TrazaMapa, MapaQuery>((ref, q) {
      ref.watch(adminOwnerProvider);
      return ref
          .watch(systemRepositoryProvider)
          .mapa(desde: q.desde, hasta: q.hasta);
    });
