import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Lista desplegable con etiqueta visible encima (como `Select.tsx`).
class RamDropdown<T> extends StatelessWidget {
  const RamDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.errorText,
    this.helper,
    super.key,
  });

  final String label;
  final T value;

  /// Valor -> texto visible.
  final Map<T, String> items;
  final ValueChanged<T> onChanged;
  final String? errorText;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: text.labelLarge),
        const SizedBox(height: 6),
        InputDecorator(
          decoration: InputDecoration(
            errorText: errorText,
            errorMaxLines: 3,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 2,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              isExpanded: true,
              value: items.containsKey(value) ? value : null,
              style: text.bodyMedium,
              dropdownColor: t.surface,
              menuMaxHeight: 320,
              items: [
                for (final e in items.entries)
                  DropdownMenuItem<T>(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ),
        if (helper != null && errorText == null) ...[
          const SizedBox(height: 6),
          Text(helper!, style: text.bodySmall?.copyWith(color: t.muted)),
        ],
      ],
    );
  }
}
