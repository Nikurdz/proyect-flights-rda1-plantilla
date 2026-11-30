import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/theme/theme_mode_controller.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';

/// Selector de tema claro / oscuro / sistema (se recuerda entre sesiones).
class ThemeToggle extends ConsumerWidget {
  const ThemeToggle({super.key});

  static IconData _icon(ThemeMode mode) => switch (mode) {
    ThemeMode.light => LucideIcons.sun,
    ThemeMode.dark => LucideIcons.moon,
    ThemeMode.system => LucideIcons.monitor,
  };

  static String _label(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'Claro',
    ThemeMode.dark => 'Oscuro',
    ThemeMode.system => 'Sistema',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final t = context.ram;
    return PopupMenuButton<ThemeMode>(
      tooltip: 'Tema: ${_label(mode)}',
      initialValue: mode,
      onSelected: (value) => ref.read(themeModeProvider.notifier).set(value),
      color: t.surface,
      itemBuilder: (context) => [
        for (final option in ThemeMode.values)
          PopupMenuItem(
            value: option,
            child: Row(
              children: [
                Icon(_icon(option), size: 18, color: t.muted),
                const SizedBox(width: 10),
                Text(_label(option)),
              ],
            ),
          ),
      ],
      child: Padding(
        padding: EdgeInsets.all((context.minTouch - 20) / 2),
        child: Icon(_icon(mode), size: 20, semanticLabel: 'Cambiar tema'),
      ),
    );
  }
}
