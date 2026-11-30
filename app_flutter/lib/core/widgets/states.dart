import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';

/// Estado vacío: explica qué falta y qué hacer, no solo «no hay nada».
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    this.description,
    this.icon = LucideIcons.inbox,
    this.action,
    super.key,
  });

  final String title;
  final String? description;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: t.goldSoft,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Icon(icon, color: t.goldText, size: 24),
                ),
              ),
              const SizedBox(height: 16),
              Text(title, style: text.titleMedium, textAlign: TextAlign.center),
              if (description != null) ...[
                const SizedBox(height: 6),
                Text(
                  description!,
                  style: text.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[const SizedBox(height: 20), action!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Estado de carga con texto para lectores de pantalla.
class LoadingState extends StatelessWidget {
  const LoadingState({this.label = 'Cargando…', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Semantics(
          liveRegion: true,
          label: label,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: t.goldText,
                ),
              ),
              const SizedBox(height: 12),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Estado de error: muestra el [ProblemDetails] en español, los campos
/// señalados y el identificador de correlación para soporte.
class ErrorState extends StatelessWidget {
  const ErrorState({required this.error, this.onRetry, super.key});

  /// Normalmente un [ProblemDetails]; cualquier otro error se muestra genérico.
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final problem = error is ProblemDetails
        ? error as ProblemDetails
        : ProblemDetails(status: 500);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Semantics(
            liveRegion: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.dangerSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Icon(
                      problem.status == 503
                          ? LucideIcons.wifiOff
                          : LucideIcons.triangleAlert,
                      color: t.danger,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  problem.title ?? 'No pudimos completar la operación',
                  style: text.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  problem.message,
                  style: text.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                if (problem.invalidParams.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final field in problem.invalidParams)
                    Text(
                      '${field.label}: ${field.reason}',
                      style: text.bodySmall?.copyWith(color: t.danger),
                      textAlign: TextAlign.center,
                    ),
                ],
                if (problem.correlationId != null) ...[
                  const SizedBox(height: 12),
                  SelectableText(
                    'Código de soporte: ${problem.correlationId}',
                    style: text.labelMedium,
                  ),
                ],
                if (onRetry != null) ...[
                  const SizedBox(height: 20),
                  RamButton(
                    label: 'Reintentar',
                    icon: LucideIcons.refreshCw,
                    variant: RamButtonVariant.secondary,
                    onPressed: onRetry,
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
