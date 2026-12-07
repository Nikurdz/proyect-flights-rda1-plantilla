import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Casilla con texto a su lado (`<label><input type="checkbox">…`): toda la
/// fila es el objetivo táctil (mínimo 44) y el error, si lo hay, va debajo.
class RamCheckRow extends StatelessWidget {
  const RamCheckRow({
    required this.value,
    required this.onChanged,
    required this.label,
    this.errorText,
    this.semanticsLabel,
    super.key,
  });

  final bool value;

  /// `null` la deshabilita (por ejemplo mientras se guarda).
  final ValueChanged<bool>? onChanged;

  /// El texto; puede llevar enlaces (`Text.rich`).
  final Widget label;
  final String? errorText;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          checked: value,
          enabled: onChanged != null,
          label: semanticsLabel,
          child: InkWell(
            borderRadius: BorderRadius.circular(RamRadius.lg),
            onTap: onChanged == null ? null : () => onChanged!(!value),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: Checkbox(
                      value: value,
                      onChanged: onChanged == null
                          ? null
                          : (v) => onChanged!(v ?? false),
                      activeColor: t.ink,
                      checkColor: t.onInk,
                      side: BorderSide(
                        color: errorText == null ? t.lineStrong : t.danger,
                        width: 1.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12, right: 4),
                      child: DefaultTextStyle.merge(
                        style: text.bodyMedium?.copyWith(fontSize: 14),
                        child: label,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 44, bottom: 4),
            child: Semantics(
              liveRegion: true,
              child: Text(
                errorText!,
                style: text.bodySmall?.copyWith(
                  color: t.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
