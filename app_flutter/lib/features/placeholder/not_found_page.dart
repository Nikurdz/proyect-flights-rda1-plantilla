import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';

/// Ruta desconocida (404): como `NotFoundPage.tsx`, con el avión de la marca,
/// «Buscar vuelos» e «Ir a Ayuda».
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return ContentWidth(
      maxWidth: 512,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 80),
        child: Column(
          children: [
            Transform.rotate(
              angle: -math.pi / 4,
              child: Icon(LucideIcons.plane, size: 40, color: t.goldText),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                'No encontramos esta página',
                textAlign: TextAlign.center,
                style: text.headlineMedium?.copyWith(fontSize: 31),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Es posible que el enlace esté incompleto o que la página ya no '
              'exista.',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                RamButton(
                  label: 'Buscar vuelos',
                  onPressed: () => context.go('/'),
                ),
                RamButton(
                  label: 'Ir a Ayuda',
                  variant: RamButtonVariant.secondary,
                  onPressed: () => context.go('/ayuda'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
