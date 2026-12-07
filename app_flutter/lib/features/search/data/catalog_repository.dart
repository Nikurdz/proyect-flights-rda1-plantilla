import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/api/json_helpers.dart';
import 'package:ram_alliance_app/core/api/models/catalog.dart';
import 'package:ram_alliance_app/features/search/domain/search_params.dart';

/// Catálogo público de vuelos: `GET disponibilidad` e `itinerarios/{id}/tarifas`.
class CatalogRepository {
  const CatalogRepository(this._api);

  final ApiClient _api;

  Future<DisponibilidadView> disponibilidad(SearchParams params) async {
    final body = await _api.get('disponibilidad', query: params.toApiQuery());
    return DisponibilidadView.fromJson(asJsonMap(body));
  }

  Future<TarifasView> tarifas(
    String itinerarioId,
    PassengerCounts passengers,
  ) async {
    final body = await _api.get(
      'itinerarios/$itinerarioId/tarifas',
      query: {
        'adt': passengers.adt,
        if (passengers.yth > 0) 'yth': passengers.yth,
        'chd': passengers.chd,
        'inf': passengers.inf,
      },
    );
    return TarifasView.fromJson(asJsonMap(body));
  }
}
