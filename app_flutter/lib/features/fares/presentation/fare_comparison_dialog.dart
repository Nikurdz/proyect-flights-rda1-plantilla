import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/catalog.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_badge.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/skeleton.dart';
import 'package:ram_alliance_app/features/search/application/catalog_providers.dart';
import 'package:ram_alliance_app/features/search/domain/search_params.dart';

/// Abre la comparación de tarifas de un vuelo y devuelve la elegida (o `null`
/// si se cierra).
Future<FamiliaTarifaria?> showFareComparison(
  BuildContext context, {
  required Itinerario itinerario,
  required PassengerCounts passengers,
}) => showDialog<FamiliaTarifaria>(
  context: context,
  builder: (context) =>
      FareComparisonDialog(itinerario: itinerario, passengers: passengers),
);

/// Elige tu tarifa: Basic, Light o Full con lo que incluye cada una
/// (`FareComparisonModal.tsx`).
class FareComparisonDialog extends ConsumerWidget {
  const FareComparisonDialog({
    required this.itinerario,
    required this.passengers,
    super.key,
  });

  final Itinerario itinerario;
  final PassengerCounts passengers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final args = (
      itinerarioId: itinerario.itinerarioId,
      passengers: passengers,
    );
    final tarifas = ref.watch(tarifasProvider(args));
    final media = MediaQuery.sizeOf(context);

    return Dialog(
      backgroundColor: t.surface,
      insetPadding: EdgeInsets.symmetric(
        horizontal: media.width < 600 ? 12 : 24,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RamRadius.xl),
        side: BorderSide(color: t.line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1024),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(media.width < 600 ? 16 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.plane, size: 16, color: t.goldText),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Vuelo ${itinerario.numeroVuelo}'
                      '${itinerario.operador?.nombre.isNotEmpty ?? false ? ' · ${itinerario.operador!.nombre}' : ''}',
                      style: text.labelLarge?.copyWith(color: t.goldText),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    icon: const Icon(LucideIcons.x, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              Semantics(
                header: true,
                child: Text(
                  'Elige tu tarifa: ${itinerario.origen.ciudad} a ${itinerario.destino.ciudad}',
                  style: text.headlineSmall,
                ),
              ),
              const SizedBox(height: 20),
              tarifas.when(
                loading: () => const _FareSkeleton(),
                error: (e, _) => ProblemAlert(
                  error: e,
                  onRetry: () => ref.invalidate(tarifasProvider(args)),
                ),
                data: (data) {
                  final best = lowestTotalIndex([
                    for (final f in data.familias) f.totalGrupo.monto,
                  ]);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LayoutBuilder(
                        builder: (context, c) {
                          final cards = [
                            for (var i = 0; i < data.familias.length; i++)
                              FareFamilyCard(
                                familia: data.familias[i],
                                isBestValue: i == best,
                                onSelect: () =>
                                    Navigator.of(context).pop(data.familias[i]),
                              ),
                          ];
                          if (c.maxWidth < 700) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final card in cards) ...[
                                  card,
                                  const SizedBox(height: 16),
                                ],
                              ],
                            );
                          }
                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var i = 0; i < cards.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 20),
                                  Expanded(child: cards[i]),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                      if (data.vigenteHasta != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Precio válido hasta el ${formatDateTime(data.vigenteHasta!)} (hora de Ecuador).',
                          style: text.bodySmall,
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FareSkeleton extends StatelessWidget {
  const _FareSkeleton();

  @override
  Widget build(BuildContext context) {
    return const LoadingBlock(
      label: 'Cargando tarifas',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton(width: 96, height: 24),
          SizedBox(height: 12),
          Skeleton(width: 144, height: 40),
          SizedBox(height: 16),
          Skeleton(height: 16),
          SizedBox(height: 10),
          Skeleton(height: 16),
          SizedBox(height: 10),
          Skeleton(width: 200, height: 16),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Una tarifa del vuelo con lo que incluye (`FareFamilyCard.tsx`).
class FareFamilyCard extends StatelessWidget {
  const FareFamilyCard({
    required this.familia,
    required this.onSelect,
    this.isBestValue = false,
    super.key,
  });

  final FamiliaTarifaria familia;
  final VoidCallback onSelect;

  /// La de menor total del grupo, calculada con los datos: «Más conveniente».
  final bool isBestValue;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final cond = familia.condiciones;
    final name = familia.displayName;
    final piezas = cond.equipajeBodegaPiezas;
    final rows = [
      (
        LucideIcons.briefcase,
        'Equipaje de mano',
        cond.equipajeManoIncluido,
        'Incluido (${cond.equipajeManoKg} kg en cabina)',
        'Solo un artículo personal',
      ),
      (
        LucideIcons.luggage,
        'Equipaje de bodega',
        piezas > 0,
        '$piezas ${piezas == 1 ? 'pieza' : 'piezas'} de 23 kg incluida',
        'No incluido',
      ),
      (
        LucideIcons.refreshCw,
        'Cambios de fecha',
        cond.cambioPermitido,
        'Permitidos, con cargo o diferencia de tarifa',
        'No permitidos',
      ),
      (
        LucideIcons.undo2,
        'Reembolso',
        cond.devolucionPermitida,
        'Reembolsable',
        'No reembolsable',
      ),
      (
        LucideIcons.armchair,
        'Elegir asiento',
        cond.seleccionAsientoIncluida,
        'Asiento estándar incluido',
        'No incluido',
      ),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(RamRadius.xl),
        border: Border.all(
          color: isBestValue ? t.goldText : t.line,
          width: isBestValue ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(name, style: text.titleLarge),
                    if (isBestValue)
                      const RamBadge(
                        label: 'Más conveniente',
                        variant: RamBadgeVariant.secondary,
                        icon: LucideIcons.wallet,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${familia.asientosDisponibles} asientos disponibles',
                  style: text.bodySmall,
                ),
                const SizedBox(height: 16),
                Divider(color: t.line, height: 1),
                const SizedBox(height: 12),
                Text('Total del grupo', style: text.bodySmall),
                MoneyText(
                  amount: familia.totalGrupo.monto,
                  currency: familia.totalGrupo.moneda,
                  size: MoneySize.xxl,
                ),
                Text('Impuestos incluidos', style: text.bodySmall),
              ],
            ),
          ),
          Divider(color: t.line, height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                for (final (icon, title, included, yes, no) in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(icon, size: 16, color: t.muted),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: text.labelLarge),
                              Text(
                                included ? yes : no,
                                style: text.bodySmall?.copyWith(
                                  color: included ? t.success : t.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Semantics(
              label: 'Elegir tarifa $name',
              excludeSemantics: true,
              button: true,
              child: RamButton(
                label: 'Elegir $name',
                variant: isBestValue
                    ? RamButtonVariant.accent
                    : RamButtonVariant.secondary,
                expand: true,
                onPressed: onSelect,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
