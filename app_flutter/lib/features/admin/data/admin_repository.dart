import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/api/json_helpers.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/util/uuid.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_dashboard.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_models.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_validation.dart';

/// Llamadas del back office (`api/endpoints/admin.ts` de React): ventas y
/// operación. Todas exigen rol ADMIN; la API responde 403 a cualquier otro.
class AdminRepository {
  const AdminRepository(this._api);

  final ApiClient _api;

  static const ordersPageSize = 25;
  static const flightsPageSize = 25;
  static const reservationsPageSize = 20;
  static const airportsPageSize = 25;

  // --- Resumen ------------------------------------------------------------

  /// `GET admin/dashboard?dias=`.
  Future<AdminDashboard> dashboard(int dias) async => AdminDashboard.fromJson(
    asJsonMap(await _api.get('admin/dashboard', query: {'dias': dias})),
  );

  // --- Órdenes ------------------------------------------------------------

  /// `GET admin/ordenes` con cursor.
  Future<AdminOrdenesPagina> ordenes(
    Map<String, String> filters, {
    String? cursor,
  }) async => AdminOrdenesPagina.fromJson(
    asJsonMap(
      await _api.get(
        'admin/ordenes',
        query: {...filters, 'limit': ordersPageSize, 'cursor': ?cursor},
      ),
    ),
  );

  // --- Vuelos -------------------------------------------------------------

  /// `GET admin/vuelos` con cursor.
  Future<AdminVuelosPagina> vuelos(
    Map<String, String> filters, {
    String? cursor,
  }) async => AdminVuelosPagina.fromJson(
    asJsonMap(
      await _api.get(
        'admin/vuelos',
        query: {...filters, 'limit': flightsPageSize, 'cursor': ?cursor},
      ),
    ),
  );

  /// `GET admin/vuelos/{id}/asientos`.
  Future<AdminAsientosVuelo> asientosVuelo(String vueloId) async =>
      AdminAsientosVuelo.fromJson(
        asJsonMap(await _api.get('admin/vuelos/$vueloId/asientos')),
      );

  /// `POST admin/vuelos`.
  Future<AdminVuelo> crearVuelo(NewFlightDraft d) async => AdminVuelo.fromJson(
    asJsonMap(
      await _api.post(
        'admin/vuelos',
        idempotencyKey: generateUuid(),
        body: {
          'codigoVuelo': d.codigoVuelo.trim().toUpperCase(),
          'aerolinea': d.aerolinea.trim(),
          'origen': d.origen.trim().toUpperCase(),
          'destino': d.destino.trim().toUpperCase(),
          'salida': ecuadorLocalToIso(d.salida),
          'duracionMinutos': int.parse(d.duracionMinutos.trim()),
          'precioBaseUsd': toNumber(d.precioBaseUsd),
          if (d.capacidad.trim().isNotEmpty)
            'capacidad': int.parse(d.capacidad.trim()),
        },
      ),
    ),
  );

  /// `PATCH admin/vuelos/{id}`.
  Future<AdminVuelo> editarVuelo(String vueloId, EditFlightDraft d) async =>
      AdminVuelo.fromJson(
        asJsonMap(
          await _api.request(
            'PATCH',
            'admin/vuelos/$vueloId',
            body: {
              'aerolinea': d.aerolinea.trim(),
              'precioBaseUsd': toNumber(d.precioBaseUsd),
              'duracionMinutos': int.parse(d.duracionMinutos.trim()),
              'capacidadTotal': int.parse(d.capacidadTotal.trim()),
            },
          ),
        ),
      );

  /// `DELETE admin/vuelos/{id}`: 409 `FLIGHT_IN_USE` si tuvo reservas.
  Future<void> eliminarVuelo(String vueloId) async {
    await _api.request('DELETE', 'admin/vuelos/$vueloId');
  }

  /// `POST admin/vuelos/{id}/cancelar`.
  Future<AccionVuelo> cancelarVuelo(String vueloId, {String? motivo}) async =>
      AccionVuelo.fromJson(
        asJsonMap(
          await _api.post(
            'admin/vuelos/$vueloId/cancelar',
            body: {
              if (motivo != null && motivo.trim().isNotEmpty)
                'motivo': motivo.trim(),
            },
          ),
        ),
      );

  /// `POST admin/vuelos/{id}/reprogramar`. [nuevaSalida] va en hora de Ecuador.
  Future<AccionVuelo> reprogramarVuelo(
    String vueloId, {
    required String nuevaSalida,
    String? motivo,
  }) async => AccionVuelo.fromJson(
    asJsonMap(
      await _api.post(
        'admin/vuelos/$vueloId/reprogramar',
        body: {
          'nuevaSalida': ecuadorLocalToIso(nuevaSalida),
          if (motivo != null && motivo.trim().isNotEmpty)
            'motivo': motivo.trim(),
        },
      ),
    ),
  );

  /// `PATCH admin/vuelos/{id}/estado`: retraso, puerta, embarque…
  Future<CambioEstadoVuelo> cambiarEstadoVuelo(
    String vueloId, {
    required String status,
    String estimatedDepartureAt = '',
    String departureGate = '',
    String reason = '',
  }) async => CambioEstadoVuelo.fromJson(
    asJsonMap(
      await _api.request(
        'PATCH',
        'admin/vuelos/$vueloId/estado',
        body: {
          'status': status,
          if (estimatedDepartureAt.isNotEmpty)
            'estimatedDepartureAt': ecuadorLocalToIso(estimatedDepartureAt),
          if (departureGate.trim().isNotEmpty)
            'departureGate': departureGate.trim(),
          if (reason.trim().isNotEmpty) 'reason': reason.trim(),
        },
      ),
    ),
  );

  // --- Aeropuertos --------------------------------------------------------

  /// `GET admin/aeropuertos`: ({items, total, pagina}).
  Future<({List<AdminAeropuerto> items, int total, int pagina})> aeropuertos({
    String q = '',
    String pais = '',
    int pagina = 1,
  }) async {
    final json = asJsonMap(
      await _api.get(
        'admin/aeropuertos',
        query: {
          if (q.isNotEmpty) 'q': q,
          if (pais.isNotEmpty) 'pais': pais,
          'pagina': pagina,
          'limite': airportsPageSize,
        },
      ),
    );
    return (
      items: [
        for (final a in (json['items'] as List<dynamic>? ?? const []))
          if (a is Map<String, dynamic>) AdminAeropuerto.fromJson(a),
      ],
      total: (json['total'] as num?)?.toInt() ?? 0,
      pagina: (json['pagina'] as num?)?.toInt() ?? pagina,
    );
  }

  /// `POST admin/aeropuertos` con `confirmar: true`.
  Future<AdminAeropuerto> crearAeropuerto(AirportDraft draft) async {
    final d = draft.normalized;
    return AdminAeropuerto.fromJson(
      asJsonMap(
        await _api.post(
          'admin/aeropuertos',
          body: {
            'iata': d.iata,
            'ciudad': d.ciudad,
            'nombre': d.nombre,
            'pais': d.pais,
            'paisNombre': d.paisNombre,
            'zonaHoraria': d.zonaHoraria,
            'confirmar': true,
          },
        ),
      ),
    );
  }

  // --- Reservas de mostrador ----------------------------------------------

  /// `GET admin/reservas`.
  Future<AdminReservasPagina> reservas(
    Map<String, String> filters, {
    int pagina = 1,
  }) async => AdminReservasPagina.fromJson(
    asJsonMap(
      await _api.get(
        'admin/reservas',
        query: {...filters, 'pagina': pagina, 'limite': reservationsPageSize},
      ),
    ),
  );

  /// `GET admin/reservas/{id}`.
  Future<AdminReserva> reserva(String bookingId) async => AdminReserva.fromJson(
    asJsonMap(await _api.get('admin/reservas/$bookingId')),
  );

  /// `POST admin/reservas/{id}/check-in`.
  Future<CheckInResultado> checkIn(String bookingId) async =>
      CheckInResultado.fromJson(
        asJsonMap(await _api.post('admin/reservas/$bookingId/check-in')),
      );

  /// `GET admin/reservas/{id}/cotizacion-cancelacion`.
  Future<CotizacionCancelacion> cotizarCancelacion(String bookingId) async =>
      CotizacionCancelacion.fromJson(
        asJsonMap(
          await _api.get('admin/reservas/$bookingId/cotizacion-cancelacion'),
        ),
      );

  /// `POST admin/reservas/{id}/cancelar`. Una clave nueva por intento: un
  /// reintento tras un error es una decisión nueva de quien opera.
  Future<CancelacionResultado> cancelarReserva(
    String bookingId, {
    String? quoteId,
    String reasonCode = 'CUSTOMER_REQUEST',
  }) async => CancelacionResultado.fromJson(
    asJsonMap(
      await _api.post(
        'admin/reservas/$bookingId/cancelar',
        idempotencyKey: generateUuid(),
        body: {'quoteId': ?quoteId, 'reasonCode': reasonCode},
      ),
    ),
  );

  /// `GET admin/reservas/export.csv` con los filtros de la lista (sin paginar;
  /// hasta 5000 filas). Devuelve el CSV como texto.
  Future<String> exportarReservasCsv(Map<String, String> filters) =>
      _api.getText('admin/reservas/export.csv', query: {...filters});
}
