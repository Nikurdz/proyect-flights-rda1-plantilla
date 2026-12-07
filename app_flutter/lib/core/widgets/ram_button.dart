import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';

/// Variantes del botón.
enum RamButtonVariant {
  /// Relleno `ink`: acción principal.
  primary,

  /// Relleno dorado: la compra.
  accent,

  /// Contorno: acción secundaria.
  secondary,

  /// Sin fondo: acción terciaria.
  ghost,

  /// Relleno de peligro: acción destructiva (cancelar, eliminar).
  danger,
}

/// Botón del kit RAM: alto mínimo 44 (objetivo táctil), foco visible, estado de
/// carga que bloquea el doble toque.
class RamButton extends StatelessWidget {
  const RamButton({
    required this.label,
    required this.onPressed,
    this.variant = RamButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.focusNode,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final RamButtonVariant variant;
  final IconData? icon;
  final bool loading;

  /// Ocupa todo el ancho disponible.
  final bool expand;

  /// Para llevar el foco al botón desde fuera.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final enabled = onPressed != null && !loading;
    final (Color bg, Color fg, BorderSide side) = switch (variant) {
      RamButtonVariant.primary => (t.ink, t.onInk, BorderSide.none),
      RamButtonVariant.accent => (t.gold, t.onGold, BorderSide.none),
      RamButtonVariant.secondary => (
        Colors.transparent,
        t.ink,
        BorderSide(color: t.lineStrong),
      ),
      RamButtonVariant.ghost => (Colors.transparent, t.ink, BorderSide.none),
      RamButtonVariant.danger => (t.danger, t.onDanger, BorderSide.none),
    };

    final filled =
        variant == RamButtonVariant.primary ||
        variant == RamButtonVariant.accent ||
        variant == RamButtonVariant.danger;

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(44, context.minTouch)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RamRadius.lg),
          side: side,
        ),
      ),
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return filled ? t.ink.withValues(alpha: 0.12) : Colors.transparent;
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)) {
          return filled
              ? bg.withValues(alpha: 0.9)
              : t.ink.withValues(alpha: 0.06);
        }
        return bg;
      }),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) ? t.muted : fg,
      ),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      textStyle: WidgetStatePropertyAll(
        ramStyle(RamType.small, 20, fg, weight: 600),
      ),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: t.goldText, width: 2);
        }
        return side == BorderSide.none ? null : side;
      }),
    );

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else if (icon != null)
          Icon(icon, size: 18),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: TextButton(
        focusNode: focusNode,
        style: style,
        onPressed: enabled ? onPressed : null,
        child: child,
      ),
    );
  }
}
