import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/api/json_helpers.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';
import 'package:ram_alliance_app/features/checkout/domain/passenger_draft.dart';
import 'package:ram_alliance_app/features/search/domain/search_params.dart';

/// Un vuelo y la tarifa elegida para armar la oferta.
class SeleccionTrayecto {
  const SeleccionTrayecto({required this.itinerarioId, required this.familia});

  final String itinerarioId;
  final String familia;

  Map<String, Object?> toJson() => {
    'itinerarioId': itinerarioId,
    'familia': familia,
  };
}

/// Mercado único de la plataforma (Ecuador, solo dólares).
const mercado = 'ec';

/// Endpoints de la reserva temporal (`/ofertas`) y la compra.
class OffersRepository {
  const OffersRepository(this._api);

  final ApiClient _api;

  Future<OfertaView> armar({
    required List<SeleccionTrayecto> selecciones,
    required PassengerCounts passengers,
    required String idempotencyKey,
  }) async {
    final body = await _api.post(
      'ofertas',
      idempotencyKey: idempotencyKey,
      body: {
        'mercado': mercado,
        'selecciones': [for (final s in selecciones) s.toJson()],
        'pasajeros': {
          'adultos': passengers.adt,
          'jovenes': passengers.yth,
          'ninos': passengers.chd,
          'infantes': passengers.inf,
        },
      },
    );
    return OfertaView.fromJson(asJsonMap(body));
  }

  Future<OfertaView> obtener(String id) async =>
      OfertaView.fromJson(asJsonMap(await _api.get('ofertas/$id')));

  Future<RevalidacionView> revalidar(String id) async =>
      RevalidacionView.fromJson(
        asJsonMap(await _api.post('ofertas/$id/revalidacion')),
      );

  Future<OfertaView> aceptarPrecio(String id, String totalAceptado) async =>
      OfertaView.fromJson(
        asJsonMap(
          await _api.post(
            'ofertas/$id/aceptacion-precio',
            body: {'totalAceptado': totalAceptado},
          ),
        ),
      );

  Future<OfertaView> registrarPasajeros(
    String id, {
    required List<PassengerDraft> pasajeros,
    required Map<String, List<Map<String, String>>> asientos,
    required String correo,
    required String telefono,
  }) async {
    final body = await _api.request(
      'PUT',
      'ofertas/$id/pasajeros',
      body: {
        'pasajeros': [
          for (final p in pasajeros) p.toJson(asientos: asientos[p.id]),
        ],
        'contacto': {'correo': correo, 'telefono': telefono},
      },
    );
    return OfertaView.fromJson(asJsonMap(body));
  }

  Future<MapaAsientos> mapaAsientos(String id, String trayectoId) async =>
      MapaAsientos.fromJson(
        asJsonMap(
          await _api.get(
            'ofertas/$id/asientos',
            query: {'trayectoId': trayectoId},
          ),
        ),
      );

  Future<OfertaView> registrarFacturacion(
    String id, {
    required String tipoIdentificacion,
    required String numeroIdentificacion,
    required String razonSocial,
    required String direccion,
    required String pais,
  }) async => OfertaView.fromJson(
    asJsonMap(
      await _api.request(
        'PUT',
        'ofertas/$id/facturacion',
        body: {
          'tipoIdentificacion': tipoIdentificacion,
          'numeroIdentificacion': numeroIdentificacion,
          'razonSocial': razonSocial,
          'direccion': direccion,
          'pais': pais,
        },
      ),
    ),
  );

  Future<OfertaView> aceptarCondiciones(
    String id, {
    required String versionTerminos,
    required String versionCondicionesTransporte,
  }) async => OfertaView.fromJson(
    asJsonMap(
      await _api.post(
        'ofertas/$id/condiciones',
        body: {
          'versionTerminos': versionTerminos,
          'versionCondicionesTransporte': versionCondicionesTransporte,
        },
      ),
    ),
  );

  Future<List<MedioPagoView>> mediosPago(String id) async => [
    for (final m in asJsonList(await _api.get('ofertas/$id/medios-pago')))
      MedioPagoView.fromJson(m),
  ];

  Future<OrdenView> comprar(
    String id, {
    required String token,
    required String marca,
    required int cuotas,
    required String idempotencyKey,
    void Function(int attempt)? onRetry,
  }) async => OrdenView.fromJson(
    asJsonMap(
      await _api.post(
        'ofertas/$id/compra',
        idempotencyKey: idempotencyKey,
        // Un 401 en plena compra no cierra la sesión: la pantalla explica que
        // la compra pudo completarse y deja recuperar la orden.
        keepSessionOn401: true,
        onRetry: onRetry,
        body: {
          'medio': {'tipo': 'TARJETA', 'token': token, 'marca': marca},
          'cuotas': cuotas,
        },
      ),
    ),
  );
}
