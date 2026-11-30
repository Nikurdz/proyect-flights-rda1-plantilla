import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_logo.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';

/// Marco común de inicio de sesión, registro, verificación y perfil
/// (`AuthShell.tsx`): emblema sobre fondo oscuro, título, subtítulo y una
/// tarjeta con el contenido.
class AuthShell extends StatelessWidget {
  const AuthShell({
    required this.title,
    required this.child,
    this.subtitle,
    this.wide = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  /// Formularios largos (registro, perfil) usan más ancho.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final compact = context.screenSize == ScreenSize.compact;
    return ContentWidth(
      maxWidth: wide ? 720 : 480,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 32 : 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.chrome,
                  borderRadius: BorderRadius.circular(RamRadius.xl),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: RamLogo(showWordmark: false, inverted: true),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                title,
                style: compact
                    ? text.headlineMedium
                    : text.headlineMedium?.copyWith(fontSize: 31),
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, style: text.bodyMedium?.copyWith(color: t.muted)),
            ],
            const SizedBox(height: 24),
            RamCard(padding: EdgeInsets.all(compact ? 24 : 32), child: child),
          ],
        ),
      ),
    );
  }
}

/// Enlace de texto dentro de una tarjeta o párrafo (`text-gold-text underline`).
class InlineLink extends StatelessWidget {
  const InlineLink({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: t.goldText,
            decoration: TextDecoration.underline,
            decorationColor: t.goldText,
          ),
        ),
      ),
    );
  }
}

/// Texto con enlaces en línea: «¿Aún no tienes cuenta? [Crear cuenta]».
class LinkLine extends StatelessWidget {
  const LinkLine({
    required this.lead,
    required this.linkLabel,
    required this.onTap,
    super.key,
  });

  final String lead;
  final String linkLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Text(lead, style: text.bodySmall),
        InlineLink(label: linkLabel, onTap: onTap),
      ],
    );
  }
}
