import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Dorado de marca del emblema (igual en claro y oscuro).
const _brandGold = Color(0xFFAB9159);

/// Marca RAM Alliance: espiral de dos vueltas (un cuerno de carnero) con un
/// punto en la punta. Port de `components/ui/Logo.tsx`; el nombre es texto, así
/// se mantiene accesible y nítido a cualquier tamaño.
class RamLogo extends StatelessWidget {
  const RamLogo({
    super.key,
    this.showWordmark = true,
    this.inverted = false,
    this.size = 36,
  });

  /// Muestra el emblema y el nombre; si es `false`, solo el emblema.
  final bool showWordmark;

  /// `true` sobre superficies oscuras (nombre en blanco).
  final bool inverted;

  final double size;

  @override
  Widget build(BuildContext context) {
    final color = inverted ? const Color(0xFFFFFFFF) : context.ram.ink;
    final wide = MediaQuery.sizeOf(context).width >= 640;
    return Semantics(
      label: 'RAM Alliance',
      image: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: size,
              child: const CustomPaint(painter: RamEmblemPainter()),
            ),
            if (showWordmark) ...[
              const SizedBox(width: 12),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'RAM ', style: _word(color, 600, wide)),
                      TextSpan(
                        text: 'ALLIANCE',
                        style: _word(color, 300, wide),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  TextStyle _word(Color color, int weight, bool wide) =>
      ramStyle(15, 15, color, weight: weight, letterSpacing: wide ? 4.8 : 3);
}

/// Dibuja el emblema en una caja de 64x64 escalada al tamaño disponible.
class RamEmblemPainter extends CustomPainter {
  const RamEmblemPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 64;
    canvas.scale(scale);
    final stroke = Paint()
      ..color = _brandGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    final outer = Path()
      ..moveTo(32, 14)
      ..arcToPoint(
        const Offset(50, 32),
        radius: const Radius.circular(18),
        largeArc: true,
        clockwise: false,
      );
    final inner = Path()
      ..moveTo(32, 24)
      ..arcToPoint(
        const Offset(40, 32),
        radius: const Radius.circular(8),
        largeArc: true,
        clockwise: false,
      );
    canvas
      ..drawPath(outer, stroke)
      ..drawPath(inner, stroke)
      ..drawCircle(const Offset(50, 32), 3.2, Paint()..color = _brandGold);
  }

  @override
  bool shouldRepaint(RamEmblemPainter oldDelegate) => false;
}
