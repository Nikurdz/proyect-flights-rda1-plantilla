import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/api/models/localidad.dart';

/// `GET localidades`: sin texto devuelve todo el catálogo (hasta 200); con
/// texto, coincidencias por prefijo (máx. 10).
class LocalidadesRepository {
  const LocalidadesRepository(this._api);

  final ApiClient _api;

  Future<List<Localidad>> list({String? query}) async {
    final data = await _api.get(
      'localidades',
      query: {if (query != null && query.isNotEmpty) 'q': query},
    );
    if (data is! List) return const [];
    return [
      for (final item in data)
        if (item is Map<String, dynamic>) Localidad.fromJson(item),
    ];
  }
}
