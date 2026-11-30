import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

const networkMessage =
    'No pudimos conectar con el servidor. Revisa tu conexión e inténtalo de nuevo.';

const _generic =
    'No pudimos completar la operación. Intenta de nuevo en unos segundos.';

/// Un fallo de red: no hubo respuesta del servidor (un 503 real de la API trae
/// identificador de correlación).
bool isNetworkError(Object? error) =>
    error is ProblemDetails &&
    error.code == 'SERVICE_UNAVAILABLE' &&
    error.correlationId == null;

/// Aviso de error en línea (`ProblemAlert.tsx`): solo llegan a pantalla los
/// mensajes escritos por nosotros, con los campos señalados y el código de
/// soporte.
class ProblemAlert extends StatefulWidget {
  const ProblemAlert({
    required this.error,
    this.onRetry,
    this.title,
    this.message,
    super.key,
  });

  final Object error;
  final VoidCallback? onRetry;
  final String? title;

  /// Texto propio para un contexto concreto (reemplaza el mensaje del código).
  final String? message;

  @override
  State<ProblemAlert> createState() => _ProblemAlertState();
}

class _ProblemAlertState extends State<ProblemAlert> {
  var _copied = false;

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final error = widget.error;
    final problem = error is ProblemDetails ? error : null;
    final network = isNetworkError(error);
    final message = network
        ? networkMessage
        : problem != null
        ? (widget.message ?? problem.message)
        : _generic;
    final fields = problem?.invalidParams ?? const <FieldProblem>[];
    final supportCode = problem?.correlationId == null
        ? null
        : '${problem!.code}·${problem.correlationId}';
    final heading =
        widget.title ??
        (network
            ? 'Sin conexión con el servidor'
            : 'No pudimos completar la acción');

    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.dangerSoft,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.danger.withValues(alpha: 0.4)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  network ? LucideIcons.wifiOff : LucideIcons.circleAlert,
                  size: 20,
                  color: t.danger,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      heading,
                      style: text.labelLarge?.copyWith(color: t.danger),
                    ),
                    const SizedBox(height: 4),
                    Text(message, style: text.bodyMedium),
                    if (fields.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      for (final f in fields)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${f.label}: ',
                                  style: text.bodySmall?.copyWith(
                                    color: t.ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: f.reason,
                                  style: text.bodySmall?.copyWith(color: t.ink),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                    if (widget.onRetry != null || supportCode != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(
                          spacing: 16,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (widget.onRetry != null)
                              TextButton(
                                onPressed: widget.onRetry,
                                child: Text(
                                  'Reintentar',
                                  style: text.labelLarge?.copyWith(
                                    color: t.danger,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            if (supportCode != null) ...[
                              TextButton(
                                onPressed: () => _copy(supportCode),
                                child: Text(
                                  _copied
                                      ? 'Código copiado'
                                      : 'Copiar código para soporte',
                                  style: text.bodySmall?.copyWith(
                                    color: t.danger,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                              SelectableText(
                                'Código para soporte: $supportCode',
                                style: text.labelSmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
