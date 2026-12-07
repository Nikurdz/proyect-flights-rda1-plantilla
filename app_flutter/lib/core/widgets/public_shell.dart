import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/auth/session.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_logo.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/skip_link.dart';
import 'package:ram_alliance_app/core/widgets/theme_toggle.dart';
import 'package:ram_alliance_app/core/widgets/wake_up_banner.dart';

class _NavItem {
  const _NavItem(this.to, this.label, {this.exact = false});

  final String to;
  final String label;
  final bool exact;
}

/// Navegación principal, con las palabras del viajero. «Mis viajes» son las
/// órdenes de la cuenta; sin cuenta, la recuperación pública.
List<_NavItem> _navItems({required bool isCustomer}) => [
  const _NavItem('/', 'Buscar vuelos', exact: true),
  if (isCustomer)
    const _NavItem('/mis-ordenes', 'Mis viajes')
  else
    const _NavItem('/recuperar-orden', 'Gestionar mi viaje'),
  const _NavItem('/experiencias', 'Experiencias'),
  if (isCustomer) const _NavItem('/mis-experiencias', 'Mis experiencias'),
  const _NavItem('/ayuda', 'Ayuda'),
];

bool _isActive(_NavItem item, String location) =>
    item.exact ? location == item.to : location.startsWith(item.to);

/// Diseño público: cabecera (como `Header.tsx`), aviso de servidor despertando,
/// contenido que se desplaza y pie de página.
///
/// Convención: las páginas devuelven un widget de alto natural (sin
/// `Scrollable` propio a pantalla completa); el shell se encarga del scroll.
class PublicShell extends ConsumerStatefulWidget {
  const PublicShell({required this.location, required this.child, super.key});

  /// Ruta actual (para marcar la sección activa).
  final String location;
  final Widget child;

  @override
  ConsumerState<PublicShell> createState() => _PublicShellState();
}

class _PublicShellState extends ConsumerState<PublicShell> {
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
    final t = context.ram;
    final session = ref.watch(sessionProvider).session;
    final isCustomer = session?.isCustomer ?? false;
    // La navegación va en línea solo si cabe: con el texto ampliado (1,3×) las
    // pestañas ya no caben en 1280 px y pasan al menú.
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final inline =
        context.screenSize == ScreenSize.wide &&
        MediaQuery.sizeOf(context).width / textScale >= 1100;
    final items = _navItems(isCustomer: isCustomer);
    // Se lee aquí, sobre el `Scaffold`: dentro del cuerpo ya se descuenta.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      endDrawer: inline
          ? null
          : _MenuDrawer(items: items, location: location, session: session),
      // Orden de teclado = orden de lectura: enlace de salto, cabecera,
      // contenido, pie (sin esto el pie y la cabecera se recorrían al revés).
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Column(
          children: [
            FocusTraversalOrder(
              order: const NumericFocusOrder(0),
              child: SkipLink(target: _content),
            ),
            FocusTraversalOrder(
              order: const NumericFocusOrder(1),
              child: _Header(items: items, location: location, inline: inline),
            ),
            const WakeUpBanner(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  // Con el teclado abierto el `Scaffold` encoge el cuerpo; los
                  // mínimos se calculan con el alto sin teclado para que el
                  // contenido no se recoloque en cada fotograma de la animación.
                  final fullHeight = box.maxHeight + keyboard;
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: fullHeight),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: (fullHeight - 120).clamp(0, 4000),
                            ),
                            child: FocusTraversalOrder(
                              order: const NumericFocusOrder(2),
                              child: Focus(
                                focusNode: _content,
                                skipTraversal: true,
                                child: child,
                              ),
                            ),
                          ),
                          FocusTraversalOrder(
                            order: const NumericFocusOrder(3),
                            child: ColoredBox(
                              color: t.surface,
                              child: const _Footer(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({
    required this.items,
    required this.location,
    required this.inline,
  });

  final List<_NavItem> items;
  final String location;
  final bool inline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.ram;
    final session = ref.watch(sessionProvider).session;
    final isCustomer = session?.isCustomer ?? false;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: ContentWidth(
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                Semantics(
                  link: true,
                  label: 'RAM Alliance, inicio',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(RamRadius.lg),
                    onTap: () => context.go('/'),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: context.minTouch),
                      child: const Center(widthFactor: 1, child: RamLogo()),
                    ),
                  ),
                ),
                if (inline) ...[
                  const SizedBox(width: 24),
                  for (final item in items)
                    _NavLink(
                      label: item.label,
                      active: _isActive(item, location),
                      onTap: () => context.go(item.to),
                    ),
                ],
                const Spacer(),
                if (inline) ...[
                  const ThemeToggle(),
                  if (session?.isAdmin ?? false)
                    _NavLink(
                      label: 'Administración',
                      icon: LucideIcons.shieldCheck,
                      onTap: () => context.go('/admin'),
                    ),
                  if (isCustomer) ...[
                    _NavLink(
                      label: 'Mi cuenta',
                      onTap: () => context.go('/mi-cuenta'),
                    ),
                    _NavLink(
                      label: 'Salir',
                      icon: LucideIcons.logOut,
                      onTap: () async {
                        await ref.read(sessionProvider.notifier).logout();
                        if (context.mounted) context.go('/');
                      },
                    ),
                  ] else ...[
                    _NavLink(
                      label: 'Iniciar sesión',
                      onTap: () => context.go('/login'),
                    ),
                    const SizedBox(width: 4),
                    RamButton(
                      label: 'Crear cuenta',
                      onPressed: () => context.go('/registro'),
                    ),
                  ],
                ] else
                  Builder(
                    builder: (context) => IconButton(
                      tooltip: 'Abrir menú',
                      iconSize: 24,
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      icon: const Icon(LucideIcons.menu),
                      onPressed: () => Scaffold.of(context).openEndDrawer(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.onTap,
    this.active = false,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final bool active;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Semantics(
      link: true,
      selected: active,
      child: InkWell(
        borderRadius: BorderRadius.circular(RamRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: DecoratedBox(
            decoration: const BoxDecoration(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: t.goldText),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: ramStyle(
                    RamType.small,
                    20,
                    active ? t.ink : t.muted,
                    weight: active ? 600 : 500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuDrawer extends ConsumerWidget {
  const _MenuDrawer({
    required this.items,
    required this.location,
    required this.session,
  });

  final List<_NavItem> items;
  final String location;
  final Session? session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCustomer = session?.isCustomer ?? false;
    final isAdmin = session?.isAdmin ?? false;

    void go(String to) {
      Navigator.of(context).pop();
      context.go(to);
    }

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            for (final item in items)
              _DrawerLink(
                label: item.label,
                active: _isActive(item, location),
                onTap: () => go(item.to),
              ),
            const Divider(height: 24),
            if (isAdmin)
              _DrawerLink(label: 'Administración', onTap: () => go('/admin')),
            if (isCustomer) ...[
              _DrawerLink(label: 'Mi cuenta', onTap: () => go('/mi-cuenta')),
              _DrawerLink(
                label: 'Salir',
                onTap: () async {
                  Navigator.of(context).pop();
                  await ref.read(sessionProvider.notifier).logout();
                  if (context.mounted) context.go('/');
                },
              ),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: RamButton(
                        label: 'Iniciar sesión',
                        variant: RamButtonVariant.secondary,
                        onPressed: () => go('/login'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RamButton(
                        label: 'Crear cuenta',
                        onPressed: () => go('/registro'),
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tema', style: Theme.of(context).textTheme.bodySmall),
                  const ThemeToggle(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerLink extends StatelessWidget {
  const _DrawerLink({
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool active;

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
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: active ? t.ink.withValues(alpha: 0.07) : null,
            borderRadius: BorderRadius.circular(RamRadius.lg),
          ),
          child: Text(
            label,
            style: ramStyle(RamType.body, 24, t.ink, weight: 500),
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final links = <(String, String)>[
      ('Transparencia de precios', '/transparencia'),
      ('Condiciones de transporte', '/condiciones-transporte'),
      ('Términos de uso', '/terminos'),
      ('Política de privacidad', '/privacidad'),
      ('Ayuda', '/ayuda'),
      ('Contacto', '/ayuda#contacto'),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.line)),
      ),
      child: ContentWidth(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Wrap(
            spacing: 20,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const RamLogo(showWordmark: false, size: 24),
              for (final (label, to) in links)
                InkWell(
                  onTap: () => context.go(to),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      label,
                      style: ramStyle(RamType.small, 20, t.muted, weight: 500),
                    ),
                  ),
                ),
              Text(
                'Vuelos directos desde y hacia Ecuador. Precios en dólares '
                'estadounidenses (USD). Pagos simulados con fines académicos.',
                style: ramStyle(13, 18, t.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
