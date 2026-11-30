import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';

/// La acción principal de un paso, tal como la dibuja la barra inferior de los
/// teléfonos.
class BarAction {
  const BarAction({
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.variant = RamButtonVariant.primary,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final RamButtonVariant variant;
  final IconData? icon;
}

/// Lugar donde un paso deja su acción principal para que la barra fija del
/// teléfono la muestre junto al total y la cuenta atrás.
class CheckoutBarScope extends InheritedWidget {
  const CheckoutBarScope({
    required this.action,
    required super.child,
    super.key,
  });

  final ValueNotifier<BarAction?> action;

  static ValueNotifier<BarAction?>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CheckoutBarScope>()?.action;

  @override
  bool updateShouldNotify(CheckoutBarScope old) => old.action != action;
}

/// «Volver» y la acción principal de un paso. En pantallas anchas ambos van al
/// final del formulario; en teléfonos y tabletas estrechas la acción principal
/// sube a la barra fija (con el total y la cuenta atrás) y sigue enviando el
/// formulario.
class StepActions extends StatefulWidget {
  const StepActions({
    required this.submitLabel,
    required this.onSubmit,
    this.loadingLabel,
    this.loading = false,
    this.disabled = false,
    this.reason,
    this.variant = RamButtonVariant.primary,
    this.icon,
    this.backLabel,
    this.onBack,
    this.backDisabled = false,
    super.key,
  });

  final String submitLabel;
  final VoidCallback onSubmit;

  /// Texto mientras el paso se guarda («Guardando…»).
  final String? loadingLabel;
  final bool loading;
  final bool disabled;

  /// Por qué la acción está desactivada, en palabras.
  final String? reason;
  final RamButtonVariant variant;
  final IconData? icon;
  final String? backLabel;
  final VoidCallback? onBack;
  final bool backDisabled;

  @override
  State<StepActions> createState() => _StepActionsState();
}

class _StepActionsState extends State<StepActions> {
  ValueNotifier<BarAction?>? _slot;
  BarAction? _mine;

  /// Corte de React: por debajo de 1024 la acción va a la barra fija.
  static const _barBreakpoint = 1024.0;

  BarAction _build() => BarAction(
    label: widget.loading
        ? (widget.loadingLabel ?? widget.submitLabel)
        : widget.submitLabel,
    onPressed: widget.disabled ? null : widget.onSubmit,
    loading: widget.loading,
    variant: widget.variant,
    icon: widget.icon,
  );

  void _publish(bool inBar) {
    final slot = _slot;
    if (slot == null) return;
    if (inBar) {
      final action = _build();
      _mine = action;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && identical(_mine, action)) slot.value = action;
      });
    } else {
      _retract();
    }
  }

  void _retract() {
    final slot = _slot;
    final mine = _mine;
    _mine = null;
    if (slot == null || mine == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (identical(slot.value, mine)) slot.value = null;
    });
  }

  @override
  void dispose() {
    final slot = _slot;
    final mine = _mine;
    if (slot != null && mine != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (identical(slot.value, mine)) slot.value = null;
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    _slot = CheckoutBarScope.maybeOf(context);
    final inBar =
        _slot != null && MediaQuery.sizeOf(context).width < _barBreakpoint;
    _publish(inBar);

    final showReason =
        widget.reason != null && widget.disabled && !widget.loading;
    final primary = RamButton(
      label: widget.loading
          ? (widget.loadingLabel ?? widget.submitLabel)
          : widget.submitLabel,
      icon: widget.icon,
      variant: widget.variant,
      loading: widget.loading,
      onPressed: widget.disabled ? null : widget.onSubmit,
    );
    final back = widget.onBack == null
        ? null
        : RamButton(
            label: widget.backLabel ?? 'Volver',
            icon: LucideIcons.arrowLeft,
            variant: RamButtonVariant.secondary,
            onPressed: widget.backDisabled ? null : widget.onBack,
          );

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: LayoutBuilder(
        builder: (context, c) {
          final row = c.maxWidth >= 480;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showReason)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    widget.reason!,
                    textAlign: row ? TextAlign.end : TextAlign.start,
                    style: text.bodySmall?.copyWith(color: t.muted),
                  ),
                ),
              if (row)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    back ?? const SizedBox.shrink(),
                    if (!inBar) primary,
                  ],
                )
              else ...[
                if (!inBar) primary,
                if (!inBar && back != null) const SizedBox(height: 12),
                ?back,
              ],
            ],
          );
        },
      ),
    );
  }
}
