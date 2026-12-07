import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/features/search/domain/search_params.dart';

/// Campo «Pasajeros»: muestra el resumen y abre un panel con un contador por
/// tipo (adultos, jóvenes, niños y bebés), con las reglas de React.
class PassengerSelector extends StatelessWidget {
  const PassengerSelector({
    required this.counts,
    required this.onChanged,
    this.maxTotal = maxPassengers,
    super.key,
  });

  final PassengerCounts counts;
  final ValueChanged<PassengerCounts> onChanged;
  final int maxTotal;

  Future<void> _open(BuildContext context) async {
    var current = counts;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => _PassengerPanel(
          counts: current,
          maxTotal: maxTotal,
          onChanged: (next) {
            setState(() => current = next);
            onChanged(next);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final summary = describePassengers(counts);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pasajeros', style: text.labelLarge),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label: 'Pasajeros: $summary. Toca para cambiar.',
          child: ExcludeSemantics(
            child: InkWell(
              onTap: () => _open(context),
              borderRadius: BorderRadius.circular(RamRadius.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: BorderRadius.circular(RamRadius.lg),
                    border: Border.all(color: t.lineStrong),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Icon(LucideIcons.users, size: 20, color: t.muted),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            summary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PassengerPanel extends StatelessWidget {
  const _PassengerPanel({
    required this.counts,
    required this.maxTotal,
    required this.onChanged,
  });

  final PassengerCounts counts;
  final int maxTotal;
  final ValueChanged<PassengerCounts> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final total = counts.total;
    void change(PassengerKind kind, int delta) => onChanged(
      updatePassengerCounts(counts, kind, delta, maxTotal: maxTotal),
    );

    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RamRadius.xl),
        side: BorderSide(color: t.line),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text('Elegir pasajeros', style: text.titleMedium),
              ),
              const SizedBox(height: 8),
              _CounterRow(
                title: 'Adultos',
                hint: 'Desde 18 años',
                noun: 'adultos',
                count: counts.adt,
                removeLabel: 'Restar adulto',
                addLabel: 'Sumar adulto',
                removeDisabled: counts.adt <= 1,
                addDisabled: total >= maxTotal,
                onRemove: () => change(PassengerKind.adt, -1),
                onAdd: () => change(PassengerKind.adt, 1),
              ),
              _CounterRow(
                title: 'Joven (12 a 17 años)',
                hint: 'Viajan con asiento propio',
                noun: 'jóvenes',
                count: counts.yth,
                removeLabel: 'Restar joven',
                addLabel: 'Sumar joven',
                removeDisabled: counts.yth <= 0,
                addDisabled: total >= maxTotal,
                onRemove: () => change(PassengerKind.yth, -1),
                onAdd: () => change(PassengerKind.yth, 1),
              ),
              _CounterRow(
                title: 'Niños',
                hint: 'De 2 a 11 años',
                noun: 'niños',
                count: counts.chd,
                removeLabel: 'Restar niño',
                addLabel: 'Sumar niño',
                removeDisabled: counts.chd <= 0,
                addDisabled: total >= maxTotal,
                onRemove: () => change(PassengerKind.chd, -1),
                onAdd: () => change(PassengerKind.chd, 1),
              ),
              _CounterRow(
                title: 'Bebés',
                hint: 'Menores de 2 años (en brazos)',
                noun: 'bebés',
                count: counts.inf,
                removeLabel: 'Restar bebé',
                addLabel: 'Sumar bebé',
                removeDisabled: counts.inf <= 0,
                addDisabled: counts.inf >= counts.adt || total >= maxTotal,
                onRemove: () => change(PassengerKind.inf, -1),
                onAdd: () => change(PassengerKind.inf, 1),
              ),
              const Divider(height: 24),
              Text(
                'Máximo $maxTotal pasajeros por reserva. Cada bebé viaja en '
                'brazos de un adulto.',
                style: text.bodySmall,
              ),
              const SizedBox(height: 16),
              RamButton(
                label: 'Listo',
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({
    required this.title,
    required this.hint,
    required this.noun,
    required this.count,
    required this.removeLabel,
    required this.addLabel,
    required this.removeDisabled,
    required this.addDisabled,
    required this.onRemove,
    required this.onAdd,
  });

  final String title;
  final String hint;
  final String noun;
  final int count;
  final String removeLabel;
  final String addLabel;
  final bool removeDisabled;
  final bool addDisabled;
  final VoidCallback onRemove;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    Widget stepButton(
      String label,
      IconData icon,
      bool disabled,
      VoidCallback f,
    ) {
      return Semantics(
        button: true,
        enabled: !disabled,
        label: label,
        child: ExcludeSemantics(
          child: Opacity(
            opacity: disabled ? 0.35 : 1,
            child: InkWell(
              onTap: disabled ? null : f,
              customBorder: const CircleBorder(),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: t.lineStrong),
                ),
                child: SizedBox.square(
                  dimension: 44,
                  child: Icon(icon, size: 16, color: t.ink),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(hint, style: text.bodySmall),
              ],
            ),
          ),
          stepButton(removeLabel, LucideIcons.minus, removeDisabled, onRemove),
          Semantics(
            liveRegion: true,
            label: '$count $noun',
            child: SizedBox(
              width: 32,
              child: Text(
                '$count',
                textAlign: TextAlign.center,
                style: text.titleMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          stepButton(addLabel, LucideIcons.plus, addDisabled, onAdd),
        ],
      ),
    );
  }
}
