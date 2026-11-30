import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/experiencia.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_badge.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/core/widgets/skeleton.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/features/experiences/application/experiencias_providers.dart';
import 'package:ram_alliance_app/features/experiences/domain/experiencias_rules.dart';
import 'package:ram_alliance_app/features/experiences/presentation/experience_image.dart';

/// Catálogo de experiencias de los socios (`ExperiencesPage.tsx`): búsqueda con
/// espera de 350 ms y paginación Anterior/Siguiente de 12 en 12.
class ExperiencesPage extends ConsumerStatefulWidget {
  const ExperiencesPage({super.key});

  @override
  ConsumerState<ExperiencesPage> createState() => _ExperiencesPageState();
}

class _ExperiencesPageState extends ConsumerState<ExperiencesPage> {
  final _search = TextEditingController();
  Timer? _debounce;
  var _q = '';
  var _desde = 0;

  /// Última página recibida: se sigue mostrando mientras llega la nueva
  /// (`keepPreviousData`).
  ExperienciasPagina? _previous;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      // Una búsqueda nueva vuelve a la primera página.
      setState(() {
        _q = value.trim();
        _desde = 0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final query = (q: _q, desde: _desde);
    final async = ref.watch(experienciasProvider(query));
    final data = async.value ?? _previous;
    if (async.hasValue) _previous = async.value;

    final Widget body;
    if (async.hasError && data == null) {
      body = ProblemAlert(
        error: async.error!,
        onRetry: () => ref.invalidate(experienciasProvider(query)),
      );
    } else if (data == null) {
      body = const _LoadingGrid();
    } else if (data.items.isEmpty) {
      body = async.hasError
          ? ProblemAlert(
              error: async.error!,
              onRetry: () => ref.invalidate(experienciasProvider(query)),
            )
          : EmptyState(
              icon: LucideIcons.ticket,
              title: _q.isNotEmpty
                  ? 'No encontramos experiencias con esa búsqueda'
                  : 'Aún no hay experiencias disponibles',
              description: _q.isNotEmpty
                  ? 'Prueba con otra palabra.'
                  : 'Vuelve pronto: nuestros socios están preparando su '
                        'catálogo.',
            );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (async.hasError) ...[
            ProblemAlert(
              error: async.error!,
              onRetry: () => ref.invalidate(experienciasProvider(query)),
            ),
            const SizedBox(height: 24),
          ],
          _Grid(items: data.items),
          const SizedBox(height: 24),
          _Pager(
            desde: _desde,
            total: data.total,
            onPrev: () => setState(
              () => _desde = (_desde - experienciasPage).clamp(0, _desde),
            ),
            onNext: () => setState(() => _desde += experienciasPage),
          ),
        ],
      );
    }

    return ContentWidth(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              runSpacing: 16,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 576),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Experiencias',
                          style: text.headlineMedium?.copyWith(fontSize: 31),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tours, museos y actividades de nuestros socios para '
                        'completar tu viaje. Precios en dólares (USD).',
                        style: text.bodyMedium?.copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/mis-experiencias'),
                  child: Text(
                    'Mis experiencias',
                    style: text.labelLarge?.copyWith(
                      color: t.goldText,
                      decoration: TextDecoration.underline,
                      decorationColor: t.goldText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 576),
                child: RamTextField(
                  label: 'Buscar experiencias',
                  fieldKey: const ValueKey('exp-search'),
                  controller: _search,
                  hint: 'Tour, museo, parque…',
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.search,
                  prefixIcon: const Icon(LucideIcons.search, size: 16),
                  onChanged: _onChanged,
                ),
              ),
            ),
            const SizedBox(height: 24),
            body,
          ],
        ),
      ),
    );
  }
}

int _columns(BuildContext context) => switch (context.screenSize) {
  ScreenSize.compact => 1,
  ScreenSize.medium => 2,
  ScreenSize.wide => 3,
};

class _LoadingGrid extends StatelessWidget {
  const _LoadingGrid();

  @override
  Widget build(BuildContext context) {
    final cols = _columns(context);
    return LoadingBlock(
      label: 'Cargando',
      child: Row(
        children: [
          for (var i = 0; i < cols; i++) ...[
            if (i > 0) const SizedBox(width: 20),
            const Expanded(child: Skeleton(height: 320, radius: 12)),
          ],
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.items});

  final List<ExperienciaView> items;

  @override
  Widget build(BuildContext context) {
    final cols = _columns(context);
    final rows = <List<ExperienciaView>>[
      for (var i = 0; i < items.length; i += cols)
        items.sublist(i, (i + cols).clamp(0, items.length)),
    ];
    return Column(
      children: [
        for (final row in rows) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < cols; i++) ...[
                  if (i > 0) const SizedBox(width: 20),
                  Expanded(
                    child: i < row.length
                        ? ExperienceCard(experiencia: row[i])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}

/// Tarjeta de una experiencia: imagen, tipo, proveedor, descripción, duración
/// y precio por persona con el botón «Ver y reservar».
class ExperienceCard extends StatelessWidget {
  const ExperienceCard({required this.experiencia, super.key});

  final ExperienciaView experiencia;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final e = experiencia;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(RamRadius.xl),
        border: Border.all(color: t.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(RamRadius.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExperienceImage(url: e.imagenUrl, height: 176),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        RamBadge(label: e.tipo),
                        if (e.cancelacionGratis)
                          const RamBadge(
                            label: 'Cancelación gratuita',
                            variant: RamBadgeVariant.success,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      header: true,
                      child: Text(e.nombre, style: text.titleLarge),
                    ),
                    const SizedBox(height: 2),
                    Text('Ofrece ${e.proveedor}', style: text.bodySmall),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Text(
                        e.descripcion,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                    ),
                    if (e.duracion != null && e.duracion!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(LucideIcons.clock, size: 16, color: t.muted),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(e.duracion!, style: text.bodySmall),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: t.line)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.end,
                          runSpacing: 8,
                          spacing: 12,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Por persona', style: text.bodySmall),
                                MoneyText(
                                  amount: e.precio.monto,
                                  currency: e.precio.moneda,
                                  size: MoneySize.xl,
                                ),
                              ],
                            ),
                            Semantics(
                              label: 'Ver y reservar ${e.nombre}',
                              excludeSemantics: true,
                              child: RamButton(
                                label: 'Ver y reservar',
                                onPressed: () =>
                                    context.go('/experiencias/${e.id}'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pager extends StatelessWidget {
  const _Pager({
    required this.desde,
    required this.total,
    required this.onPrev,
    required this.onNext,
  });

  final int desde;
  final int total;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final to = (desde + experienciasPage).clamp(0, total);
    return Semantics(
      container: true,
      label: 'Paginación de experiencias',
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 12,
        spacing: 12,
        children: [
          Text(
            'Mostrando ${desde + 1} a $to de '
            '${total == 1 ? '1 experiencia' : '$total experiencias'}',
            style: text.bodySmall,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RamButton(
                label: 'Anterior',
                variant: RamButtonVariant.secondary,
                onPressed: desde <= 0 ? null : onPrev,
              ),
              const SizedBox(width: 8),
              RamButton(
                label: 'Siguiente',
                variant: RamButtonVariant.secondary,
                onPressed: desde + experienciasPage >= total ? null : onNext,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
