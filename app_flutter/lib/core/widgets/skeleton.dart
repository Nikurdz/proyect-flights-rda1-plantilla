import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Bloque gris de marcador de posición mientras llegan los datos. Late
/// suavemente (como `animate-pulse` de Tailwind: la opacidad baja a la mitad y
/// vuelve cada 2 s); con «reducir movimiento» queda quieto.
class Skeleton extends StatefulWidget {
  const Skeleton({this.width, this.height = 16, this.radius = 8, super.key});

  final double? width;
  final double height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  /// `cubic-bezier(.4, 0, .6, 1)`, la curva de `animate-pulse`.
  static const _curve = Cubic(0.4, 0, 0.6, 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: Tween<double>(
          begin: 1,
          end: 0.5,
        ).animate(CurvedAnimation(parent: _controller, curve: _curve)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.ram.ink.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
          child: SizedBox(width: widget.width, height: widget.height),
        ),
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
