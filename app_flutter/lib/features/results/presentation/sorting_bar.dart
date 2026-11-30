import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/features/search/domain/search_params.dart';

/// Cuántos vuelos hay y cómo ordenarlos (`SortingBar.tsx`).
class SortingBar extends StatelessWidget {
  const SortingBar({
    required this.current,
    required this.onChanged,
    required this.total,
    super.key,
  });

  final Ordenamiento current;
  final ValueChanged<Ordenamiento> onChanged;
  final int total;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final count = Semantics(
      liveRegion: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$total',
              style: numStyle(ramStyle(14, 20, t.ink, weight: 700)),
            ),
            TextSpan(
              text: total == 1
                  ? ' vuelo directo disponible'
                  : ' vuelos directos disponibles',
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
    final sort = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.arrowUpDown, size: 16, color: t.muted),
        const SizedBox(width: 8),
        Text('Ordenar por', style: text.bodySmall),
        const SizedBox(width: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(RamRadius.lg),
            border: Border.all(color: t.lineStrong),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<Ordenamiento>(
                value: current,
                style: text.bodySmall?.copyWith(color: t.ink),
                dropdownColor: t.surface,
                itemHeight: 48,
                items: [
                  for (final o in Ordenamiento.values)
                    DropdownMenuItem(value: o, child: Text(o.label)),
                ],
                onChanged: (v) {
                  if (v != null) onChanged(v);
                },
              ),
            ),
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: LayoutBuilder(
        builder: (context, c) => c.maxWidth < 560
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [count, const SizedBox(height: 12), sort],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [count, sort],
              ),
      ),
    );
  }
}
