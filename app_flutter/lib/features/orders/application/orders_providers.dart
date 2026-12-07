// Los proveedores con `.family` llevan su tipo en los genéricos de la
// llamada; repetirlo en la variable no aporta.
// ignore_for_file: specify_nonobvious_property_types

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/features/orders/data/orders_repository.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepository(ref.watch(apiClientProvider)),
);

/// La última orden que vio la persona (una compra o un viaje recuperado). Se
/// guarda solo en memoria: así la confirmación se muestra al instante y se
/// imprime sin volver a pedirla; si se pierde (recarga), se pide con la sesión.
class LastOrderController extends Notifier<OrdenView?> {
  @override
  OrdenView? build() => null;

  // ignore: use_setters_to_change_properties
  void save(OrdenView? orden) => state = orden;
}

final lastOrderProvider = NotifierProvider<LastOrderController, OrdenView?>(
  LastOrderController.new,
);

/// Una orden de la sesión actual, por número.
final ordenPropiaProvider = FutureProvider.autoDispose
    .family<OrdenView, String>(
      (ref, numero) => ref.watch(ordersRepositoryProvider).propia(numero),
    );

/// Verificación pública de un billete por su código firmado.
final verificacionProvider = FutureProvider.autoDispose
    .family<VerificacionBillete, String>(
      (ref, codigo) => ref.watch(ordersRepositoryProvider).verificar(codigo),
    );

/// Mercado de la plataforma (textos legales, identificaciones fiscales).
final mercadoProvider = FutureProvider.family<MercadoView, String>(
  (ref, codigo) => ref.watch(ordersRepositoryProvider).mercado(codigo),
);
