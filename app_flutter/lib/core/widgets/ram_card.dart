import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Tarjeta: superficie con borde fino y sombra mínima (`rounded-xl border`).
class RamCard extends StatelessWidget {
  const RamCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Si se da, la tarjeta es un objetivo táctil con foco visible.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final radius = BorderRadius.circular(RamRadius.xl);
    final body = Padding(padding: padding, child: child);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: radius,
        border: Border.all(color: t.line),
        boxShadow: t.shadowCard,
      ),
      child: onTap == null
          ? body
          : Material(
              type: MaterialType.transparency,
              child: InkWell(borderRadius: radius, onTap: onTap, child: body),
            ),
    );
  }
}
