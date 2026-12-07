import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Cabecera de una tarjeta de formulario: icono sobre fondo dorado suave,
/// título y, si hay, una línea de ayuda; con un acceso opcional a la derecha.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: text.titleLarge)),
        if (subtitle != null) Text(subtitle!, style: text.bodySmall),
      ],
    );
    final iconBox = ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.goldSoft,
          borderRadius: BorderRadius.circular(RamRadius.lg),
        ),
        child: SizedBox.square(
          dimension: 36,
          child: Icon(icon, size: 20, color: t.goldText),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            // Con poco ancho la acción baja bajo el título, alineada con él:
            // a su lado el texto se partiría casi letra a letra.
            final stacked = trailing != null && c.maxWidth < 520;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    iconBox,
                    const SizedBox(width: 12),
                    Expanded(child: titleBlock),
                    if (trailing != null && !stacked) ...[
                      const SizedBox(width: 8),
                      trailing!,
                    ],
                  ],
                ),
                if (trailing != null && stacked) ...[
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerLeft, child: trailing),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Divider(color: t.line, height: 1),
        const SizedBox(height: 16),
      ],
    );
  }
}
