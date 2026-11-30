import 'package:ram_alliance_app/core/api/problem_details.dart';

/// El cuerpo de una respuesta como objeto JSON; si la API devolvió otra cosa
/// (vacío, lista) se trata como un fallo del servicio.
Map<String, dynamic> asJsonMap(Object? body) {
  if (body is Map<String, dynamic>) return body;
  throw ProblemDetails(status: 502);
}

/// El cuerpo de una respuesta como lista de objetos JSON.
List<Map<String, dynamic>> asJsonList(Object? body) {
  if (body is! List) throw ProblemDetails(status: 502);
  return [
    for (final item in body)
      if (item is Map<String, dynamic>) item,
  ];
}
