// Los proveedores con `.family` llevan su tipo en los genéricos de la
// llamada; repetirlo en la variable no aporta.
// ignore_for_file: specify_nonobvious_property_types

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/api/models/catalog.dart';
import 'package:ram_alliance_app/core/api/models/localidad.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/features/search/data/catalog_repository.dart';
import 'package:ram_alliance_app/features/search/domain/search_params.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(apiClientProvider)),
);

/// Aeropuertos que coinciden con [query] (vacío = todo el catálogo). Se
/// guarda por texto: las pulsaciones repetidas no vuelven a pedir.
final localidadesProvider = FutureProvider.family<List<Localidad>, String>(
  (ref, query) => ref.watch(localidadesRepositoryProvider).list(query: query),
);

/// Código IATA -> aeropuerto, del catálogo completo.
final localidadesPorCodigoProvider = Provider<Map<String, Localidad>>((ref) {
  final all = ref.watch(localidadesProvider('')).value ?? const <Localidad>[];
  return {for (final l in all) l.iata: l};
});

/// Resultado de una búsqueda de vuelos.
final disponibilidadProvider = FutureProvider.autoDispose
    .family<DisponibilidadView, SearchParams>(
      (ref, params) =>
          ref.watch(catalogRepositoryProvider).disponibilidad(params),
    );

/// Tarifas (Basic, Light, Full) de un vuelo para un grupo.
final tarifasProvider = FutureProvider.autoDispose
    .family<TarifasView, ({String itinerarioId, PassengerCounts passengers})>(
      (ref, args) => ref
          .watch(catalogRepositoryProvider)
          .tarifas(args.itinerarioId, args.passengers),
    );
