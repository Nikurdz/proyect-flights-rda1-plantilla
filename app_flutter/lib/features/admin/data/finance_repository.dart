import 'package:ram_alliance_app/core/api/api_client.dart';
import 'package:ram_alliance_app/core/api/json_helpers.dart';
import 'package:ram_alliance_app/features/admin/domain/finance_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/finance_models.dart';

/// Llamadas de finanzas del back office (`api/endpoints/facturas.ts` y
/// `facturacion-booking.ts` de React). Solo lectura; exigen rol ADMIN.
class FinanceRepository {
  const FinanceRepository(this._api);

  final ApiClient _api;

  static const conciliacionPageSize = 25;

  /// `GET admin/facturas`: las más recientes primero, con el total emitido.
  Future<FacturasPagina> facturas({
    String estado = '',
    String origen = '',
  }) async => FacturasPagina.fromJson(
    asJsonMap(
      await _api.get(
        'admin/facturas',
        query: {
          if (estado.isNotEmpty) 'estado': estado,
          if (origen.isNotEmpty) 'origen': origen,
          'limite': facturasLimite,
        },
      ),
    ),
  );

  /// `GET admin/facturas/{numero}`: una factura con sus líneas.
  Future<Factura> factura(String numero) async => Factura.fromJson(
    asJsonMap(await _api.get('admin/facturas/${Uri.encodeComponent(numero)}')),
  );

  /// `GET admin/facturacion-booking`: las ventas del socio como líneas.
  Future<ConciliacionPagina> conciliacion(
    Map<String, String> filters, {
    int pagina = 1,
  }) async => ConciliacionPagina.fromJson(
    asJsonMap(
      await _api.get(
        'admin/facturacion-booking',
        query: {...filters, 'pagina': pagina, 'limite': conciliacionPageSize},
      ),
    ),
  );

  /// `GET admin/facturacion-booking/resumen`: totales del periodo y por día.
  Future<ConciliacionResumen> conciliacionResumen(
    Map<String, String> filters,
  ) async => ConciliacionResumen.fromJson(
    asJsonMap(
      await _api.get('admin/facturacion-booking/resumen', query: {...filters}),
    ),
  );

  /// `GET admin/facturacion-booking/export.csv` con los filtros de la lista
  /// (sin paginar; hasta 5000 ventas).
  Future<String> exportarConciliacionCsv(Map<String, String> filters) =>
      _api.getText('admin/facturacion-booking/export.csv', query: {...filters});
}
