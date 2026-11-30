import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';

/// Pantalla de una página que aún no se migró desde React.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({required this.name, super.key});

  /// Nombre de la página de React que se está migrando (p. ej. `ResultsPage`).
  final String name;

  @override
  Widget build(BuildContext context) {
    return ContentWidth(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: EmptyState(
          icon: LucideIcons.hammer,
          title: 'En migración',
          description:
              'La pantalla «$name» todavía está en la versión anterior del '
              'sitio y llegará a esta app en una próxima fase.',
          action: RamButton(
            label: 'Volver al inicio',
            variant: RamButtonVariant.secondary,
            onPressed: () => context.go('/'),
          ),
        ),
      ),
    );
  }
}
