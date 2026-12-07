import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/providers.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Aviso cuando la API tarda más de 4 s (escala a cero y está despertando).
class WakeUpBanner extends ConsumerWidget {
  const WakeUpBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(wakeUpProvider);
    if (!status.isWakingUp) return const SizedBox.shrink();
    final t = context.ram;
    return Semantics(
      liveRegion: true,
      child: ColoredBox(
        color: t.warningSoft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: t.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'El servidor está despertando (${status.elapsedSeconds} s). '
                  'La primera respuesta puede tardar hasta un minuto.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: t.warning),
                ),
              ),
              Icon(LucideIcons.hourglass, size: 16, color: t.warning),
            ],
          ),
        ),
      ),
    );
  }
}
