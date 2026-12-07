import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Imagen del socio o, si no hay o no carga, un marcador neutro con una brújula.
/// Es decorativa: el nombre siempre va al lado.
class ExperienceImage extends StatelessWidget {
  const ExperienceImage({required this.url, required this.height, super.key});

  final String? url;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final placeholder = ColoredBox(
      color: t.goldSoft,
      child: Center(
        child: Icon(LucideIcons.compass, size: 40, color: t.goldText),
      ),
    );
    final src = url;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: src == null || src.isEmpty
            ? placeholder
            : Image.network(
                src,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : placeholder,
              ),
      ),
    );
  }
}
