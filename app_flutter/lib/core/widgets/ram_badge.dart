import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Variantes de la insignia (`Badge.tsx` de React).
enum RamBadgeVariant { primary, secondary, outline, success, warning, danger }

/// Insignia con texto y, opcionalmente, un icono: el color nunca va solo.
class RamBadge extends StatelessWidget {
  const RamBadge({
    required this.label,
    this.variant = RamBadgeVariant.outline,
    this.icon,
    super.key,
  });

  final String label;
  final RamBadgeVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final (Color bg, Color fg, Color? border) = switch (variant) {
      RamBadgeVariant.primary => (t.ink, t.onInk, null),
      RamBadgeVariant.secondary => (t.goldSoft, t.goldText, null),
      RamBadgeVariant.outline => (Colors.transparent, t.ink, t.lineStrong),
      RamBadgeVariant.success => (t.successSoft, t.success, null),
      RamBadgeVariant.warning => (t.warningSoft, t.warning, null),
      RamBadgeVariant.danger => (t.dangerSoft, t.danger, null),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: fg),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(label, style: ramStyle(12, 16, fg, weight: 600)),
            ),
          ],
        ),
      ),
    );
  }
}
