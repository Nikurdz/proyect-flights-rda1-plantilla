import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/api/json_helpers.dart';
import 'package:ram_alliance_app/core/api/models/cliente.dart';
import 'package:ram_alliance_app/features/account/domain/registration_rules.dart';

/// Cuenta del cliente: registro, verificación de correo, perfil e historial
/// (`api/endpoints/auth.ts` y `orders.ts` de React).
class AccountRepository {
  const AccountRepository(this._api);

  final ApiClient _api;

  /// `POST clientes`. El mercado es siempre el único (USD).
  Future<ClienteView> registrar(RegistrationDraft d) async =>
      ClienteView.fromJson(
        asJsonMap(
          await _api.post(
            'clientes',
            skipAuth: true,
            body: {
              'mercado': 'ec',
              'correo': d.correo.trim(),
              'contrasena': d.contrasena,
              'nombres': d.nombres.trim(),
              'apellidos': d.apellidos.trim(),
              'fechaNacimiento': d.fechaNacimiento,
              if (d.telefono.trim().isNotEmpty) 'telefono': d.telefono.trim(),
              'aceptaTerminos': true,
              'consentimientoMarketing': d.consentimientoMarketing,
            },
          ),
        ),
      );

  /// `POST auth/verificar-correo`.
  Future<void> verificarCorreo(String token) async {
    await _api.post(
      'auth/verificar-correo',
      body: {'token': token},
      skipAuth: true,
    );
  }

  /// `GET clientes/me`.
  Future<ClienteView> perfil() async =>
      ClienteView.fromJson(asJsonMap(await _api.get('clientes/me')));

  /// `PUT clientes/me/preferencias`.
  Future<ClienteView> actualizarPreferencias({
    required bool consentimientoMarketing,
  }) async => ClienteView.fromJson(
    asJsonMap(
      await _api.request(
        'PUT',
        'clientes/me/preferencias',
        body: {'consentimientoMarketing': consentimientoMarketing},
      ),
    ),
  );

  /// `GET clientes/me/ordenes`: las compras de la cuenta, de la más reciente a
  /// la más antigua, de a [limit] con cursor.
  Future<OrdenesPagina> historial({String? cursor, int limit = 10}) async =>
      OrdenesPagina.fromJson(
        asJsonMap(
          await _api.get(
            'clientes/me/ordenes',
            query: {'limit': limit, 'cursor': ?cursor},
          ),
        ),
      );
}
