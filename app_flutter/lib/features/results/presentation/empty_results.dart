import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/catalog.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';

/// «No hay vuelos» es una respuesta normal, no un error: se dice claro y se
/// ofrece el siguiente paso (`EmptyState` de resultados).
class EmptyResults extends StatelessWidget {
  const EmptyResults({
    required this.canGoPrevious,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onPickDate,
    required this.onModifySearch,
    this.originLabel,
    this.destinationLabel,
    this.date,
    this.alternatives = const [],
    super.key,
  });

  /// Ciudades si se conocen, si no los códigos.
  final String? originLabel;
  final String? destinationLabel;

  /// AAAA-MM-DD del día sin vuelos.
  final String? date;
  final List<FechaAlternativa> alternatives;
  final bool canGoPrevious;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final ValueChanged<String> onPickDate;
  final VoidCallback onModifySearch;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final route = originLabel != null && destinationLabel != null
        ? '$originLabel a $destinationLabel'
        : null;
    final description = route != null
        ? 'No tenemos vuelos directos de $route'
              '${date != null ? ' el ${formatDay('${date}T12:00:00Z')}' : ''}. '
              'Prueba otro día o cambia tu búsqueda.'
        : 'No encontramos vuelos con estos datos. Prueba otro día o cambia tu búsqueda.';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 672),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(RamRadius.xl),
            border: Border.all(color: t.line),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            child: EmptyState(
              icon: LucideIcons.plane,
              title: 'No hay vuelos disponibles para este día',
              description: description,
              action: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (alternatives.isNotEmpty) ...[
                    Text('Días cercanos con vuelos', style: text.labelLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in alternatives.take(5))
                          InkWell(
                            onTap: () => onPickDate(a.fecha),
                            borderRadius: BorderRadius.circular(RamRadius.lg),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 44),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    RamRadius.lg,
                                  ),
                                  border: Border.all(color: t.lineStrong),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        formatDay('${a.fecha}T12:00:00Z'),
                                        style: text.labelLarge,
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text('desde ', style: text.bodySmall),
                                          MoneyText(
                                            amount: a.precioDesde.monto,
                                            currency: a.precioDesde.moneda,
                                            size: MoneySize.sm,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      RamButton(
                        label: 'Día anterior',
                        icon: LucideIcons.chevronLeft,
                        variant: RamButtonVariant.secondary,
                        onPressed: canGoPrevious ? onPreviousDay : null,
                      ),
                      RamButton(
                        label: 'Día siguiente',
                        icon: LucideIcons.chevronRight,
                        variant: RamButtonVariant.secondary,
                        onPressed: onNextDay,
                      ),
                      RamButton(
                        label: 'Modificar búsqueda',
                        icon: LucideIcons.calendarSearch,
                        onPressed: onModifySearch,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
