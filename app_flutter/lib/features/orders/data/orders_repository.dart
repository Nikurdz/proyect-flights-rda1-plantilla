import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/api/json_helpers.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';

/// Órdenes (`/ordenes`), verificación de billetes y mercado.
class OrdersRepository {
  const OrdersRepository(this._api);

  final ApiClient _api;

  /// Recuperación pública: código de reserva (o número de orden) + apellido.
  Future<OrdenView> recuperar({
    required String apellido,
    String? numero,
    String? pnr,
  }) async => OrdenView.fromJson(
    asJsonMap(
      await _api.get(
        'ordenes',
        skipAuth: true,
        query: {'numero': ?numero, 'pnr': ?pnr, 'apellido': apellido},
      ),
    ),
  );

  /// Una orden de la sesión actual (cliente o invitado).
  Future<OrdenView> propia(String numero) async => OrdenView.fromJson(
    asJsonMap(await _api.get('ordenes/${Uri.encodeComponent(numero)}')),
  );

  /// Agrega a la cuenta un viaje comprado como invitado.
  Future<OrdenView> vincular({
    required String apellido,
    String? numero,
    String? pnr,
  }) async => OrdenView.fromJson(
    asJsonMap(
      await _api.post(
        'clientes/me/ordenes',
        body: {'numero': ?numero, 'pnr': ?pnr, 'apellido': apellido},
      ),
    ),
  );

  /// Verificación pública del QR de un billete.
  Future<VerificacionBillete> verificar(String codigo) async =>
      VerificacionBillete.fromJson(
        asJsonMap(
          await _api.get(
            'tickets/verificar',
            skipAuth: true,
            query: {'codigo': codigo},
          ),
        ),
      );

  Future<MercadoView> mercado(String codigo) async => MercadoView.fromJson(
    asJsonMap(await _api.get('mercados/$codigo', skipAuth: true)),
  );
}
