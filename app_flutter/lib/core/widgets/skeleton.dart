import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Bloque gris de marcador de posición mientras llegan los datos. Sin
/// animación: respeta a quien pide menos movimiento y no frena las pruebas.
class Skeleton extends StatelessWidget {
  const Skeleton({this.width, this.height = 16, this.radius = 8, super.key});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.ram.ink.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: SizedBox(width: width, height: height),
      ),
    );
  }
}

/// Zona de carga con etiqueta para lectores de pantalla.
class LoadingBlock extends StatelessWidget {
  const LoadingBlock({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(liveRegion: true, label: label, child: child);
}
