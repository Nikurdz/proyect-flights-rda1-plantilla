import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/api/json_helpers.dart';
import 'package:ram_alliance_app/core/util/uuid.dart';
import 'package:ram_alliance_app/features/admin/domain/system_models.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_models.dart';
import 'package:ram_alliance_app/features/admin/domain/users_logic.dart';

/// Llamadas de sistema del back office: usuarios, webhooks, observabilidad y
/// trazabilidad (`api/endpoints/admin.ts` y `trazabilidad.ts` de React).
/// Todas exigen rol ADMIN.
class SystemRepository {
  const SystemRepository(this._api);

  final ApiClient _api;

  static const webhooksPageSize = 20;
  static const trazaLimite = 50;

  // --- Usuarios -------------------------------------------------------------

  /// `GET admin/usuarios`.
  Future<UsuariosPagina> usuarios({
    String q = '',
    String rol = '',
    int pagina = 1,
  }) async => UsuariosPagina.fromJson(
    asJsonMap(
      await _api.get(
        'admin/usuarios',
        query: {
          if (q.isNotEmpty) 'q': q,
          if (rol.isNotEmpty) 'rol': rol,
          'pagina': pagina,
          'limite': usuariosPageSize,
        },
      ),
    ),
  );

  /// `POST admin/usuarios` con una `Idempotency-Key` nueva. La cuenta nace con
  /// el correo verificado.
  Future<AdminUsuario> crearUsuario(NewUserDraft d) async =>
      AdminUsuario.fromJson(
        asJsonMap(
          await _api.post(
            'admin/usuarios',
            idempotencyKey: generateUuid(),
            body: {
              'correo': d.correo.trim(),
              'contrasena': d.contrasena,
              'nombres': d.nombres.trim(),
              'apellidos': d.apellidos.trim(),
              'fechaNacimiento': d.fechaNacimiento,
              if (d.telefono.trim().isNotEmpty) 'telefono': d.telefono.trim(),
              'roles': d.roles,
            },
          ),
        ),
      );

  /// `PUT admin/usuarios/{id}/roles`. Los roles nuevos se aplican la próxima
  /// vez que la persona inicia sesión (viajan en el JWT).
  Future<AdminUsuario> cambiarRoles(
    String clienteId,
    List<String> roles,
  ) async => AdminUsuario.fromJson(
    asJsonMap(
      await _api.request(
        'PUT',
        'admin/usuarios/$clienteId/roles',
        body: {'roles': roles},
      ),
    ),
  );

  // --- Webhooks -------------------------------------------------------------

  /// `GET admin/webhooks/suscripciones`.
  Future<List<WebhookSuscripcion>> suscripciones() async {
    final json = asJsonMap(await _api.get('admin/webhooks/suscripciones'));
    return [
      for (final s in (json['items'] as List<dynamic>? ?? const []))
        if (s is Map<String, dynamic>) WebhookSuscripcion.fromJson(s),
    ];
  }

  /// `GET admin/webhooks/entregas`.
  Future<WebhookEntregasPagina> entregas(
    Map<String, String> filters, {
    int pagina = 1,
  }) async => WebhookEntregasPagina.fromJson(
    asJsonMap(
      await _api.get(
        'admin/webhooks/entregas',
        query: {...filters, 'pagina': pagina, 'limite': webhooksPageSize},
      ),
    ),
  );

  /// `POST admin/webhooks/entregas/{id}/reintentar`: devuelve una entrega
  /// pendiente o muerta a la cola (409 si ya se entregó).
  Future<ReintentoEntrega> reintentarEntrega(String deliveryId) async =>
      ReintentoEntrega.fromJson(
        asJsonMap(
          await _api.post('admin/webhooks/entregas/$deliveryId/reintentar'),
        ),
      );

  // --- Observabilidad -------------------------------------------------------

  /// `GET admin/observabilidad/resumen?ventana=24h|7d`: de la base de datos.
  Future<ObservabilidadResumen> resumen(String ventana) async =>
      ObservabilidadResumen.fromJson(
        asJsonMap(
          await _api.get(
            'admin/observabilidad/resumen',
            query: {'ventana': ventana},
          ),
        ),
      );

  /// `GET admin/observabilidad/runtime`: contadores del proceso (parten de
  /// cero en cada reinicio del servidor).
  Future<ObservabilidadRuntime> runtime() async =>
      ObservabilidadRuntime.fromJson(
        asJsonMap(await _api.get('admin/observabilidad/runtime')),
      );

  // --- Trazabilidad ---------------------------------------------------------

  /// `GET admin/trazabilidad` con el cursor `antes`.
  Future<TrazaPagina> trazabilidad(
    Map<String, String> filters, {
    String? antes,
  }) async => TrazaPagina.fromJson(
    asJsonMap(
      await _api.get(
        'admin/trazabilidad',
        query: {...filters, 'antes': ?antes, 'limite': trazaLimite},
      ),
    ),
  );

  /// `GET admin/trazabilidad/flujo` por id de solicitud o por orden / PNR.
  Future<TrazaFlujo> flujo({String? correlationId, String? numero}) async =>
      TrazaFlujo.fromJson(
        asJsonMap(
          await _api.get(
            'admin/trazabilidad/flujo',
            query: {'correlationId': ?correlationId, 'numero': ?numero},
          ),
        ),
      );

  /// `GET admin/trazabilidad/mapa`: todos los enlaces del periodo.
  Future<TrazaMapa> mapa({String? desde, String? hasta}) async =>
      TrazaMapa.fromJson(
        asJsonMap(
          await _api.get(
            'admin/trazabilidad/mapa',
            query: {'desde': ?desde, 'hasta': ?hasta},
          ),
        ),
      );

  /// `GET admin/trazabilidad/export.csv` con los filtros de la lista.
  Future<String> exportarTrazaCsv(Map<String, String> filters) =>
      _api.getText('admin/trazabilidad/export.csv', query: {...filters});
}
