import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/api/json_helpers.dart';
import 'package:ram_alliance_app/core/api/models/experiencia.dart';

/// Datos de facturación y medio de pago de una reserva.
class ReservaRequest {
  const ReservaRequest({
    required this.fecha,
    required this.cantidad,
    required this.nombre,
    required this.correo,
    required this.tipoIdentificacion,
    required this.numeroIdentificacion,
    required this.razonSocial,
    required this.direccion,
    required this.pais,
    required this.token,
    required this.marca,
    this.hora,
  });

  final String fecha;
  final String? hora;
  final int cantidad;
  final String nombre;
  final String correo;
  final String tipoIdentificacion;
  final String numeroIdentificacion;
  final String razonSocial;
  final String direccion;
  final String pais;

  /// Token del gateway simulado (nunca el número de la tarjeta).
  final String token;
  final String marca;

  Map<String, Object?> toJson() => {
    'fecha': fecha,
    if (hora != null && hora!.isNotEmpty) 'hora': hora,
    'cantidad': cantidad,
    'nombre': nombre,
    'correo': correo,
    'facturacion': {
      'tipoIdentificacion': tipoIdentificacion,
      'numeroIdentificacion': numeroIdentificacion,
      'razonSocial': razonSocial,
      'direccion': direccion,
      'pais': pais,
    },
    'medio': {'tipo': 'TARJETA', 'token': token, 'marca': marca},
  };

  /// Firma del pedido: si cambia, es otro intento y estrena clave.
  String get signature => toJson().toString();
}

/// Catálogo de experiencias de los socios y las reservas de la persona
/// (`api/endpoints/experiencias.ts`).
class ExperienciasRepository {
  const ExperienciasRepository(this._api);

  final ApiClient _api;

  /// `GET experiencias`: catálogo público de los proveedores activos.
  Future<ExperienciasPagina> listar({
    required int desde,
    required int limite,
    String q = '',
  }) async => ExperienciasPagina.fromJson(
    asJsonMap(
      await _api.get(
        'experiencias',
        skipAuth: true,
        query: {if (q.isNotEmpty) 'q': q, 'limite': limite, 'desde': desde},
      ),
    ),
  );

  /// `GET experiencias/{id}`.
  Future<ExperienciaView> obtener(String id) async => ExperienciaView.fromJson(
    asJsonMap(
      await _api.get('experiencias/${Uri.encodeComponent(id)}', skipAuth: true),
    ),
  );

  /// `POST experiencias/{id}/reservas`. Quien llama es dueño de la
  /// `Idempotency-Key`: la misma clave solo se reutiliza para reintentar el
  /// MISMO pago (así nunca cobra dos veces).
  Future<ReservaExterna> reservar(
    String id,
    ReservaRequest request, {
    required String idempotencyKey,
  }) async => ReservaExterna.fromJson(
    asJsonMap(
      await _api.post(
        'experiencias/${Uri.encodeComponent(id)}/reservas',
        body: request.toJson(),
        idempotencyKey: idempotencyKey,
      ),
    ),
  );

  /// `GET reservas-externas`: las de quien tiene la sesión (cliente o el
  /// invitado de esta sesión).
  Future<List<ReservaExterna>> misReservas() async {
    final body = asJsonMap(await _api.get('reservas-externas'));
    final items = body['items'];
    if (items is! List) return const [];
    return [
      for (final item in items)
        if (item is Map<String, dynamic>) ReservaExterna.fromJson(item),
    ];
  }

  /// `POST reservas-externas/{id}/cancelar`.
  Future<ReservaExterna> cancelar(
    String id, {
    required String idempotencyKey,
    String? motivo,
  }) async => ReservaExterna.fromJson(
    asJsonMap(
      await _api.post(
        'reservas-externas/${Uri.encodeComponent(id)}/cancelar',
        body: {if (motivo != null && motivo.isNotEmpty) 'motivo': motivo},
        idempotencyKey: idempotencyKey,
      ),
    ),
  );
}
