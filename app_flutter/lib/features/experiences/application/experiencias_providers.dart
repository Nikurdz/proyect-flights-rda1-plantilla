// Los proveedores con `.family` llevan su tipo en los genéricos de la
// llamada; repetirlo en la variable no aporta.
// ignore_for_file: specify_nonobvious_property_types

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ram_alliance_app/core/api/models/experiencia.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/features/experiences/data/experiencias_repository.dart';
import 'package:ram_alliance_app/features/experiences/domain/experiencias_rules.dart';

final experienciasRepositoryProvider = Provider<ExperienciasRepository>(
  (ref) => ExperienciasRepository(ref.watch(apiClientProvider)),
);

/// Una búsqueda del catálogo: texto y desde qué posición.
typedef ExperienciasQuery = ({String q, int desde});

final experienciasProvider = FutureProvider.autoDispose
    .family<ExperienciasPagina, ExperienciasQuery>(
      (ref, query) => ref
          .watch(experienciasRepositoryProvider)
          .listar(q: query.q, desde: query.desde, limite: experienciasPage),
    );

final experienciaProvider = FutureProvider.autoDispose
    .family<ExperienciaView, String>(
      (ref, id) => ref.watch(experienciasRepositoryProvider).obtener(id),
    );

/// Las reservas de quien tiene la sesión. Depende de quién es: nadie hereda la
/// lista de otra persona.
final misReservasProvider = FutureProvider.autoDispose<List<ReservaExterna>>((
  ref,
) {
  final session = ref.watch(sessionProvider).session;
  if (session == null) return const [];
  return ref.watch(experienciasRepositoryProvider).misReservas();
});
