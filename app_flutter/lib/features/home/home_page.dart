import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/localidad.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_logo.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';

/// Aeropuertos del catálogo. Primero asegura una sesión (invitado si no hay) y
/// luego pide `GET localidades`: prueba de punta a punta de la fase F0.
final localidadesProvider = FutureProvider<List<Localidad>>((ref) async {
  await ref.watch(ensureSessionProvider.future);
  return await ref.watch(localidadesRepositoryProvider).list();
});

/// Inicio provisional de F0: presenta la marca y lista los aeropuertos. La
/// búsqueda de vuelos llega en la fase F1.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localidades = ref.watch(localidadesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Hero(),
        ContentWidth(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Aeropuertos disponibles',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Estas son las ciudades desde y hacia las que vuela RAM Alliance.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                localidades.when(
                  loading: () =>
                      const LoadingState(label: 'Cargando aeropuertos…'),
                  error: (error, _) => ErrorState(
                    error: error,
                    onRetry: () {
                      ref
                        ..invalidate(ensureSessionProvider)
                        ..invalidate(localidadesProvider);
                    },
                  ),
                  data: (items) => items.isEmpty
                      ? const EmptyState(
                          title: 'Todavía no hay aeropuertos',
                          description: 'Cuando el catálogo tenga aeropuertos aparecerán aquí.',
                        )
                      : _AirportGrid(items: items),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    const night = Color(0xFF0B0E14);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF05070A), night, Color(0xFF0F172A)],
          stops: [0, 0.55, 1],
        ),
      ),
      child: ContentWidth(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: context.screenSize == ScreenSize.compact ? 40 : 72,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Tu próximo vuelo\nempieza aquí',
                        style: ramStyle(
                          context.screenSize == ScreenSize.compact
                              ? RamType.display
                              : RamType.hero,
                          context.screenSize == ScreenSize.compact ? 44 : 56,
                          const Color(0xFFFFFFFF),
                          weight: 600,
                          letterSpacing: -1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Text(
                        'Estamos migrando RAM Alliance a una app única para web, '
                        'Android y Windows. La búsqueda de vuelos llega en la '
                        'siguiente fase.',
                        style: ramStyle(
                          RamType.lead,
                          28,
                          const Color(0xFFB8BFCC),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (context.screenSize != ScreenSize.compact)
                const Padding(
                  padding: EdgeInsets.only(left: 32),
                  child: Opacity(
                    opacity: 0.9,
                    child: SizedBox.square(
                      dimension: 180,
                      child: CustomPaint(painter: RamEmblemPainter()),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AirportGrid extends StatelessWidget {
  const _AirportGrid({required this.items});

  final List<Localidad> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final item in items)
          SizedBox(
            width: switch (context.screenSize) {
              ScreenSize.compact => double.infinity,
              ScreenSize.medium => 280,
              ScreenSize.wide => 300,
            },
            child: _AirportTile(item: item),
          ),
      ],
    );
  }
}

class _AirportTile extends StatelessWidget {
  const _AirportTile({required this.item});

  final Localidad item;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Semantics(
      label: '${item.ciudad}, ${item.nombre}, código ${item.iata}',
      child: RamCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              child: Text(
                item.iata,
                style: ramStyle(
                  RamType.title,
                  30,
                  t.goldText,
                  weight: 700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.ciudad,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    item.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
