import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';

/// Indicador de pasos (`Stepper.tsx`). Los pasos ya completados se pueden
/// tocar para volver; el actual lleva el nombre y un número. En pantallas
/// estrechas solo el paso actual muestra su nombre.
class RamStepper extends StatelessWidget {
  const RamStepper({
    required this.labels,
    required this.current,
    required this.onStepTap,
    this.semanticLabel = 'Progreso de tu compra',
    super.key,
  });

  final List<String> labels;
  final int current;
  final ValueChanged<int> onStepTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final compact = context.screenSize == ScreenSize.compact;
    return Semantics(
      container: true,
      label:
          '$semanticLabel: paso ${current + 1} de ${labels.length}, '
          '${labels[current]}',
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ColoredBox(
                    color: i <= current ? t.goldText : t.line,
                    child: const SizedBox(height: 2),
                  ),
                ),
              ),
            _StepDot(
              index: i,
              label: labels[i],
              state: i < current
                  ? _StepState.done
                  : i == current
                  ? _StepState.current
                  : _StepState.upcoming,
              showLabel: !compact || i == current,
              onTap: i < current ? () => onStepTap(i) : null,
            ),
          ],
        ],
      ),
    );
  }
}

enum _StepState { done, current, upcoming }

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.index,
    required this.label,
    required this.state,
    required this.showLabel,
    required this.onTap,
  });

  final int index;
  final String label;
  final _StepState state;
  final bool showLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final (Color bg, Color fg, Color border) = switch (state) {
      _StepState.done => (t.goldText, t.surface, t.goldText),
      _StepState.current => (t.ink, t.onInk, t.ink),
      _StepState.upcoming => (t.surface, t.muted, t.lineStrong),
    };
    return Semantics(
      button: onTap != null,
      selected: state == _StepState.current,
      label:
          'Paso ${index + 1}: $label'
          '${state == _StepState.done ? ', completado' : ''}',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    border: Border.all(color: border),
                  ),
                  child: SizedBox.square(
                    dimension: 28,
                    child: Center(
                      child: state == _StepState.done
                          ? Icon(LucideIcons.check, size: 16, color: fg)
                          : Text(
                              '${index + 1}',
                              style: ramStyle(13, 16, fg, weight: 600),
                            ),
                    ),
                  ),
                ),
                if (showLabel) ...[
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: ramStyle(
                      14,
                      20,
                      state == _StepState.upcoming ? t.muted : t.ink,
                      weight: state == _StepState.current ? 600 : 500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
