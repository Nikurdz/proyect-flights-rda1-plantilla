// Los proveedores con `.family` llevan su tipo en los genéricos de la
// llamada; repetirlo en la variable no aporta.
// ignore_for_file: specify_nonobvious_property_types

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/features/admin/application/admin_providers.dart';
import 'package:ram_alliance_app/features/admin/data/finance_repository.dart';
import 'package:ram_alliance_app/features/admin/domain/finance_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/finance_models.dart';

final financeRepositoryProvider = Provider<FinanceRepository>(
  (ref) => FinanceRepository(ref.watch(apiClientProvider)),
);

/// Filtros de la lista de facturas: estado y origen (vacío = todos).
typedef FacturasQuery = ({String estado, String origen});

/// Las facturas más recientes con ese estado y origen.
final adminFacturasProvider = FutureProvider.autoDispose
    .family<FacturasPagina, FacturasQuery>((ref, q) {
      ref.watch(adminOwnerProvider);
      return ref
          .watch(financeRepositoryProvider)
          .facturas(estado: q.estado, origen: q.origen);
    });

/// Una factura con sus líneas; se pide solo al abrirla.
final adminFacturaProvider = FutureProvider.autoDispose.family<Factura, String>(
  (ref, numero) {
    ref.watch(adminOwnerProvider);
    return ref.watch(financeRepositoryProvider).factura(numero);
  },
);

/// La conciliación pide una página de ventas con los filtros aplicados.
typedef ConciliacionQuery = ({ConciliacionForm filters, int pagina});

final adminConciliacionProvider = FutureProvider.autoDispose
    .family<ConciliacionPagina, ConciliacionQuery>((ref, q) {
      ref.watch(adminOwnerProvider);
      return ref
          .watch(financeRepositoryProvider)
          .conciliacion(toConciliacionFilters(q.filters), pagina: q.pagina);
    });

/// Totales del periodo y de cada día con los mismos filtros.
final adminConciliacionResumenProvider = FutureProvider.autoDispose
    .family<ConciliacionResumen, ConciliacionForm>((ref, filters) {
      ref.watch(adminOwnerProvider);
      return ref
          .watch(financeRepositoryProvider)
          .conciliacionResumen(toConciliacionFilters(filters));
    });
