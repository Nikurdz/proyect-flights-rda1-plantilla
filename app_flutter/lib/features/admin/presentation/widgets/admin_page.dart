import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/page_header.dart';
import 'package:ram_alliance_app/features/admin/admin_nav.dart';

/// Marco de una página del back office (`AdminPageHeader`): migas «Administración
/// › Grupo», título, descripción y acciones, con el ancho y el margen del sitio.
class AdminPage extends StatelessWidget {
  const AdminPage({
    required this.route,
    required this.child,
    this.description,
    this.actions,
    super.key,
  });

  /// Ruta de la página (`/admin/vuelos`): de ella salen el título y el grupo.
  final String route;
  final String? description;
  final Widget? actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final item = currentAdminItem(route);
    final group = adminNav.where((g) => g.items.contains(item)).firstOrNull;
    final compact = context.screenSize == ScreenSize.compact;
    return ContentWidth(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (group != null && !compact)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Administración  ›  ${group.label}',
                  style: ramStyle(RamType.small, 20, t.muted),
                ),
              ),
            PageHeader(
              title: item?.label ?? 'Administración',
              description: description,
              actions: actions,
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// Filtros plegables: el botón dice cuántos hay activos (`FilterPanel.tsx`).
class FilterPanel extends StatefulWidget {
  const FilterPanel({
    required this.child,
    this.activeCount = 0,
    this.defaultOpen = false,
    this.label = 'Filtros',
    super.key,
  });

  final Widget child;
  final int activeCount;
  final bool defaultOpen;
  final String label;

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  late bool _open = widget.defaultOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: _open,
              child: InkWell(
                borderRadius: BorderRadius.circular(RamRadius.xl),
                onTap: () => setState(() => _open = !_open),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.slidersHorizontal,
                          size: 16,
                          color: t.muted,
                        ),
                        const SizedBox(width: 8),
                        Text(widget.label, style: text.labelLarge),
                        if (widget.activeCount > 0) ...[
                          const SizedBox(width: 8),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: t.goldSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              child: Text(
                                '${widget.activeCount} '
                                '${widget.activeCount == 1 ? 'activo' : 'activos'}',
                                style: ramStyle(
                                  12,
                                  16,
                                  t.goldText,
                                  weight: 600,
                                ),
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Icon(
                          _open
                              ? LucideIcons.chevronUp
                              : LucideIcons.chevronDown,
                          size: 16,
                          color: t.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_open)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: t.line)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: widget.child,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Reparte [children] en columnas de al menos [minTileWidth] (un `grid` de
/// Tailwind con `auto-fit`), con cada tarjeta a todo el ancho de su columna.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    required this.children,
    this.minTileWidth = 220,
    this.spacing = 16,
    this.maxColumns = 5,
    super.key,
  });

  final List<Widget> children;
  final double minTileWidth;
  final double spacing;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = ((c.maxWidth + spacing) / (minTileWidth + spacing))
            .floor()
            .clamp(1, maxColumns);
        final width = (c.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// Marcador de carga de una lista: bloques grises con etiqueta para lectores.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({this.label = 'Cargando', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Semantics(
      liveRegion: true,
      label: label,
      child: Column(
        children: [
          for (var i = 0; i < 4; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.ink.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(RamRadius.lg),
                ),
                child: const SizedBox(height: 56, width: double.infinity),
              ),
            ),
        ],
      ),
    );
  }
}
