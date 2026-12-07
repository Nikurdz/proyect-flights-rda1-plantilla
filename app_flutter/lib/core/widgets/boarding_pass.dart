import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';

/// Un extremo del pase: código grande, hora y, si hay, ciudad y día.
class BoardingPassEndpoint {
  const BoardingPassEndpoint({
    required this.code,
    required this.time,
    this.city,
    this.date,
  });

  /// Código del aeropuerto ("UIO").
  final String code;
  final String time;
  final String? city;
  final String? date;
}

/// El pase de abordar: códigos grandes con la hora debajo, una línea de ruta con
/// la duración y un talón separado por una perforación. En pantallas estrechas
/// el talón pasa debajo. Los colores salen del tema: sirve en claro y oscuro.
class BoardingPass extends StatelessWidget {
  const BoardingPass({
    required this.origin,
    required this.destination,
    required this.duration,
    this.details,
    this.stub,
    this.semanticLabel,
    this.highlighted = false,
    super.key,
  });

  final BoardingPassEndpoint origin;
  final BoardingPassEndpoint destination;
  final String duration;

  /// Línea bajo la ruta (aerolínea, vuelo, tarifa).
  final Widget? details;

  /// El talón: precio, código de reserva, un botón.
  final Widget? stub;
  final String? semanticLabel;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final radius = BorderRadius.circular(16);
    return Semantics(
      container: true,
      label: semanticLabel ?? 'Vuelo ${origin.code} a ${destination.code}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: radius,
          border: Border.all(
            color: highlighted ? t.goldText : t.line,
            width: highlighted ? 2 : 1,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 560;
            final main = _Main(
              origin: origin,
              destination: destination,
              duration: duration,
              details: details,
              compact: c.maxWidth < 420,
            );
            if (stub == null) return main;
            if (wide) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: main),
                    SizedBox(
                      width: 224,
                      child: CustomPaint(
                        foregroundPainter: _PerforationPainter(
                          vertical: true,
                          line: t.lineStrong,
                          edge: t.line,
                          paper: t.paper,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [stub!],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                main,
                CustomPaint(
                  foregroundPainter: _PerforationPainter(
                    vertical: false,
                    line: t.lineStrong,
                    edge: t.line,
                    paper: t.paper,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [stub!],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Main extends StatelessWidget {
  const _Main({
    required this.origin,
    required this.destination,
    required this.duration,
    required this.details,
    required this.compact,
  });

  final BoardingPassEndpoint origin;
  final BoardingPassEndpoint destination;
  final String duration;
  final Widget? details;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Endpoint(data: origin, compact: compact),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 18, left: 8, right: 8),
                  child: Semantics(
                    label: 'Duración $duration',
                    child: ExcludeSemantics(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: t.goldText,
                                    width: 2,
                                  ),
                                ),
                                child: const SizedBox.square(dimension: 8),
                              ),
                              Expanded(
                                child: ColoredBox(
                                  color: t.lineStrong,
                                  child: const SizedBox(height: 1),
                                ),
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: t.goldText,
                                ),
                                child: const SizedBox.square(dimension: 8),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            duration,
                            style: numStyle(ramStyle(13, 18, t.muted)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _Endpoint(data: destination, compact: compact, alignEnd: true),
            ],
          ),
          if (details != null) ...[
            const SizedBox(height: 16),
            DefaultTextStyle.merge(
              style: ramStyle(14, 20, t.muted),
              child: details!,
            ),
          ],
        ],
      ),
    );
  }
}

class _Endpoint extends StatelessWidget {
  const _Endpoint({
    required this.data,
    required this.compact,
    this.alignEnd = false,
  });

  final BoardingPassEndpoint data;
  final bool compact;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final caption = [data.city, data.date].whereType<String>().join(' · ');
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 150),
      child: Column(
        crossAxisAlignment: alignEnd
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Semantics(
            label: data.city != null
                ? '${data.city} (${data.code})'
                : data.code,
            child: ExcludeSemantics(
              child: Text(
                data.code,
                style: numStyle(
                  ramStyle(
                    compact ? RamType.heading : RamType.display,
                    compact ? 34 : 40,
                    t.ink,
                    weight: 600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            data.time,
            style: numStyle(ramStyle(RamType.lead, 28, t.ink, weight: 500)),
          ),
          if (caption.isNotEmpty)
            Text(
              caption,
              textAlign: alignEnd ? TextAlign.end : TextAlign.start,
              style: ramStyle(13, 18, t.muted),
            ),
        ],
      ),
    );
  }
}

/// Línea punteada de la perforación y las dos muescas semicirculares.
class _PerforationPainter extends CustomPainter {
  const _PerforationPainter({
    required this.vertical,
    required this.line,
    required this.edge,
    required this.paper,
  });

  final bool vertical;
  final Color line;
  final Color edge;
  final Color paper;

  static const _notch = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final dash = Paint()
      ..color = line
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final fill = Paint()..color = paper;
    final stroke = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final length = vertical ? size.height : size.width;
    // Trazos de 6 con huecos de 4, dejando sitio a las muescas.
    for (var d = _notch + 4; d < length - _notch - 4; d += 10) {
      final from = vertical ? Offset(0, d) : Offset(d, 0);
      final to = vertical ? Offset(0, d + 6) : Offset(d + 6, 0);
      canvas.drawLine(from, to, dash);
    }

    void notch(Offset center, double startAngle) {
      canvas
        ..drawCircle(center, _notch, fill)
        ..drawArc(
          Rect.fromCircle(center: center, radius: _notch),
          startAngle,
          3.141592653589793,
          false,
          stroke,
        );
    }

    const pi = 3.141592653589793;
    if (vertical) {
      // Arriba entra la mitad de abajo; abajo, la de arriba.
      notch(Offset.zero, 0);
      notch(Offset(0, size.height), pi);
    } else {
      // A la izquierda entra la mitad derecha; a la derecha, la izquierda.
      notch(Offset.zero, -pi / 2);
      notch(Offset(size.width, 0), pi / 2);
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter old) =>
      old.vertical != vertical ||
      old.line != line ||
      old.edge != edge ||
      old.paper != paper;
}
