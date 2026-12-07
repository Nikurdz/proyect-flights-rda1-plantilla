import 'package:material_ui/material_ui.dart';

/// Puntos de corte: compacto < 600, medio 600-1024, ancho > 1024.
enum ScreenSize {
  compact,
  medium,
  wide;

  static ScreenSize forWidth(double width) {
    if (width < 600) return ScreenSize.compact;
    if (width <= 1024) return ScreenSize.medium;
    return ScreenSize.wide;
  }
}

extension ScreenSizeContext on BuildContext {
  ScreenSize get screenSize =>
      ScreenSize.forWidth(MediaQuery.sizeOf(this).width);
}

/// Lado mínimo de un objetivo táctil: 48 px en compacto (la guía de Android y
/// de Material para el dedo) y 44 px donde manda el puntero.
extension TouchTargetContext on BuildContext {
  double get minTouch => screenSize == ScreenSize.compact ? 48 : 44;
}

/// Ancho máximo del contenido (equivale a `max-w-7xl`).
const double maxContentWidth = 1280;

/// Centra [child] con el ancho máximo y el margen lateral según el tamaño.
class ContentWidth extends StatelessWidget {
  const ContentWidth({required this.child, this.maxWidth, super.key});

  final Widget child;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final padding = switch (context.screenSize) {
      ScreenSize.compact => 16.0,
      ScreenSize.medium => 24.0,
      ScreenSize.wide => 32.0,
    };
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth ?? maxContentWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: padding),
          child: child,
        ),
      ),
    );
  }
}
