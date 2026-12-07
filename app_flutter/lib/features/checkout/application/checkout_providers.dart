// Los proveedores con `.family` llevan su tipo en los genéricos de la
// llamada; repetirlo en la variable no aporta.
// ignore_for_file: specify_nonobvious_property_types

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/features/checkout/data/offers_repository.dart';

final offersRepositoryProvider = Provider<OffersRepository>(
  (ref) => OffersRepository(ref.watch(apiClientProvider)),
);

/// La oferta (reserva temporal) de una compra.
final ofertaProvider = FutureProvider.autoDispose.family<OfertaView, String>(
  (ref, id) => ref.watch(offersRepositoryProvider).obtener(id),
);

/// El mapa de asientos de un tramo de la oferta.
final mapaAsientosProvider = FutureProvider.autoDispose
    .family<MapaAsientos, ({String ofertaId, String trayectoId})>(
      (ref, args) => ref
          .watch(offersRepositoryProvider)
          .mapaAsientos(args.ofertaId, args.trayectoId),
    );

/// Medios de pago de la oferta (marcas y cuotas).
final mediosPagoProvider = FutureProvider.autoDispose
    .family<List<MedioPagoView>, String>(
      (ref, id) => ref.watch(offersRepositoryProvider).mediosPago(id),
    );

/// Datos del cliente con sesión para adelantar el primer pasajero.
class PerfilBasico {
  const PerfilBasico({
    required this.nombres,
    required this.apellidos,
    required this.correo,
    this.numeroSocio = '',
  });

  final String nombres;
  final String apellidos;
  final String correo;
  final String numeroSocio;
}

/// `GET clientes/me` para quien tiene cuenta; invitados y fallos dan `null`
/// (el formulario simplemente queda vacío).
final perfilBasicoProvider = FutureProvider.autoDispose<PerfilBasico?>((
  ref,
) async {
  final session = ref.watch(sessionProvider).session;
  if (session == null || !session.isCustomer) return null;
  try {
    final body = await ref.watch(apiClientProvider).get('clientes/me');
    if (body is! Map<String, dynamic>) return null;
    return PerfilBasico(
      nombres: body['nombres']?.toString() ?? '',
      apellidos: body['apellidos']?.toString() ?? '',
      correo: body['correo']?.toString() ?? '',
      numeroSocio: body['numeroSocio']?.toString() ?? '',
    );
  } on ProblemDetails {
    return null;
  }
});

/// Para comprar hace falta una sesión: la de un cliente o, si no hay (o venció),
/// una de invitado.
Future<void> ensureSession(WidgetRef ref) async {
  if (!ref.read(sessionProvider).isSignedIn) {
    await ref.read(sessionProvider.notifier).loginGuest();
  }
}
