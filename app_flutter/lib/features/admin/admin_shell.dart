import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_logo.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/skip_link.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/core/widgets/theme_toggle.dart';
import 'package:ram_alliance_app/core/widgets/wake_up_banner.dart';
import 'package:ram_alliance_app/features/admin/admin_nav.dart';

/// Diseño del back office. Ancho: barra lateral con grupos. Medio: riel de
/// iconos. Compacto: cajón de navegación detrás de un botón de menú.
class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  /// El contenido de la página: a donde lleva «Saltar al contenido».
  final _content = FocusNode(debugLabel: 'contenido');

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = widget.location;
    final child = widget.child;
    final session = ref.watch(sessionProvider).session;
    // Las guardas deciden qué mostrar; la API es la barrera real.
    if (session == null || !session.isAdmin) {
      return const AdminOnlyNotice();
    }
    final size = context.screenSize;
    final current = currentAdminItem(location);
    final t = context.ram;

    return Scaffold(
      drawer: size == ScreenSize.compact
          ? Drawer(
              child: SafeArea(
                child: _Sidebar(location: location, inDrawer: true),
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            SkipLink(target: _content),
            Expanded(child: _body(size, current, t, location, child)),
          ],
        ),
      ),
    );
  }

  Widget _body(
    ScreenSize size,
    AdminNavItem? current,
    RamTokens t,
    String location,
    Widget child,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (size == ScreenSize.wide)
          SizedBox(
            width: 264,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                border: Border(right: BorderSide(color: t.line)),
              ),
              child: _Sidebar(location: location),
            ),
          ),
        if (size == ScreenSize.medium) _Rail(location: location),
        Expanded(
          child: Column(
            children: [
              _TopBar(
                title: current?.label ?? 'Administración',
                showMenu: size == ScreenSize.compact,
              ),
              const WakeUpBanner(),
              Expanded(
                child: SingleChildScrollView(
                  child: Focus(
                    focusNode: _content,
                    skipTraversal: true,
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.showMenu});

  final String title;
  final bool showMenu;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: SizedBox(
        height: 60,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              if (showMenu)
                Builder(
                  builder: (context) => IconButton(
                    tooltip: 'Abrir menú de administración',
                    icon: const Icon(LucideIcons.menu),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              const ThemeToggle(),
              TextButton.icon(
                onPressed: () => context.go('/'),
                icon: const Icon(LucideIcons.arrowLeft, size: 16),
                label: const Text('Ir al sitio'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.location, this.inDrawer = false});

  final String location;
  final bool inDrawer;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(8, 8, 8, 16),
          child: RamLogo(),
        ),
        for (final group in adminNav) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: Text(
              group.label,
              style: ramStyle(12, 16, t.muted, weight: 600, letterSpacing: 0.3),
            ),
          ),
          for (final item in group.items)
            _SidebarItem(
              item: item,
              active: currentAdminItem(location) == item,
              onTap: () {
                if (inDrawer) Navigator.of(context).pop();
                context.go(item.to);
              },
            ),
        ],
      ],
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final AdminNavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Semantics(
      link: true,
      selected: active,
      child: InkWell(
        borderRadius: BorderRadius.circular(RamRadius.lg),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: active ? t.ink.withValues(alpha: 0.07) : null,
            borderRadius: BorderRadius.circular(RamRadius.lg),
          ),
          child: Row(
            children: [
              Icon(item.icon, size: 18, color: active ? t.goldText : t.muted),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.label,
                  style: ramStyle(
                    RamType.small,
                    20,
                    active ? t.ink : t.muted,
                    weight: active ? 600 : 500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Riel de iconos para anchos medios (con scroll: son once páginas).
class _Rail extends StatelessWidget {
  const _Rail({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return SizedBox(
      width: 76,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          border: Border(right: BorderSide(color: t.line)),
        ),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          children: [
            const Center(child: RamLogo(showWordmark: false)),
            const SizedBox(height: 12),
            for (final group in adminNav) ...[
              Divider(color: t.line),
              for (final item in group.items)
                Tooltip(
                  message: item.label,
                  child: Semantics(
                    label: item.label,
                    link: true,
                    selected: currentAdminItem(location) == item,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(RamRadius.lg),
                      onTap: () => context.go(item.to),
                      child: Container(
                        height: 48,
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        decoration: BoxDecoration(
                          color: currentAdminItem(location) == item
                              ? t.ink.withValues(alpha: 0.07)
                              : null,
                          borderRadius: BorderRadius.circular(RamRadius.lg),
                        ),
                        child: Icon(
                          item.icon,
                          size: 20,
                          color: currentAdminItem(location) == item
                              ? t.goldText
                              : t.muted,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lo que ve quien inició sesión sin rol de administrador: por qué y qué hacer.
class AdminOnlyNotice extends ConsumerWidget {
  const AdminOnlyNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.ram.surface,
                  borderRadius: BorderRadius.circular(RamRadius.xl),
                  border: Border.all(color: context.ram.line),
                ),
                child: EmptyState(
                  icon: LucideIcons.shieldAlert,
                  title: 'Esta sección es solo para administradores',
                  description:
                      'Tu cuenta no tiene permiso para ver esta página. Si '
                      'crees que debería tenerlo, pídelo a un administrador o '
                      'entra con otra cuenta.',
                  action: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      RamButton(
                        label: 'Volver al inicio',
                        onPressed: () => context.go('/'),
                      ),
                      RamButton(
                        label: 'Iniciar sesión con otra cuenta',
                        variant: RamButtonVariant.secondary,
                        onPressed: () async {
                          final next = Uri.encodeComponent(
                            GoRouterState.of(context).uri.toString(),
                          );
                          await ref.read(sessionProvider.notifier).logout();
                          if (context.mounted) context.go('/login?next=$next');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
