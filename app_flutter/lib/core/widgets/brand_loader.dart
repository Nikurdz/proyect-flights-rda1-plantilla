import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Dorado de marca (igual en claro y oscuro).
const _brandGold = Color(0xFFAB9159);

/// Duración de un trazo del cargador (`ram-draw` de `web/index.html`).
const _cycle = Duration(milliseconds: 1600);

/// Curva `cubic-bezier(.65, 0, .35, 1)` del trazo.
const _drawCurve = Cubic(0.65, 0, 0.35, 1);

/// Cargador de marca: el emblema se dibuja y se borra en bucle, con el punto
/// que se enciende al final. Port de `#ram-loader` de `web/index.html`.
///
/// Con «reducir movimiento» queda el emblema quieto y completo.
class BrandLoader extends StatefulWidget {
  const BrandLoader({this.size = 72, super.key});

  final double size;

  @override
  State<BrandLoader> createState() => _BrandLoaderState();
}

class _BrandLoaderState extends State<BrandLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _cycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 1;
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
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(painter: _LoaderPainter(_controller)),
        ),
      ),
    );
  }
}

class _LoaderPainter extends CustomPainter {
  _LoaderPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  /// Largo de la parte visible de un arco: `stroke-dasharray` menos el
  /// desplazamiento, recortado al largo real del trazo.
  void _arc(Canvas canvas, Path path, double dash, double progress) {
    final metric = path.computeMetrics().first;
    final visible = (dash * progress).clamp(0.0, metric.length);
    if (visible < 0.1) return;
    canvas.drawPath(
      metric.extractPath(0, visible),
      Paint()
        ..color = _brandGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.shortestSide / 64);
    final v = animation.value;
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
    _arc(canvas, outer, 120, _drawCurve.transform(v));
    // El arco interior arranca 0,25 s después.
    final delayed = ((v * 1.6 - 0.25) / 1.6).clamp(0.0, 1.0);
    _arc(canvas, inner, 52, _drawCurve.transform(delayed));
    // El punto sube de 0,2 a 1 de opacidad hasta el 60 % del ciclo.
    final dot = 0.2 + 0.8 * Curves.easeInOut.transform((v / 0.6).clamp(0, 1));
    canvas.drawCircle(
      const Offset(50, 32),
      3.2,
      Paint()..color = _brandGold.withValues(alpha: dot),
    );
  }

  @override
  bool shouldRepaint(_LoaderPainter oldDelegate) =>
      oldDelegate.animation != animation;
}

/// Un mensaje del cargador y el momento (desde que se abre) en que aparece.
class BrandLoaderStep {
  const BrandLoaderStep(this.after, this.message);

  final Duration after;
  final String message;
}

/// Mensajes de la preparación de una reserva: el último es el aviso de que el
/// servidor (Azure, escala a cero) estaba dormido y tarda unos segundos.
const reservationLoaderSteps = [
  BrandLoaderStep(Duration.zero, 'Preparando tu reserva…'),
  BrandLoaderStep(Duration(milliseconds: 1500), 'Apartando tus asientos…'),
  BrandLoaderStep(
    Duration(seconds: 4),
    'Despertando el servidor, puede tardar unos segundos…',
  ),
];

/// Pantalla completa del cargador: fondo semiopaco, emblema animado, nombre y
/// un mensaje que va cambiando (anunciado a lectores de pantalla).
class BrandLoaderScreen extends StatefulWidget {
  const BrandLoaderScreen({this.steps = reservationLoaderSteps, super.key});

  final List<BrandLoaderStep> steps;

  @override
  State<BrandLoaderScreen> createState() => _BrandLoaderScreenState();
}

class _BrandLoaderScreenState extends State<BrandLoaderScreen> {
  final List<Timer> _timers = [];
  late String _message = widget.steps.first.message;

  @override
  void initState() {
    super.initState();
    for (final step in widget.steps.skip(1)) {
      _timers.add(
        Timer(step.after, () {
          if (mounted) setState(() => _message = step.message);
        }),
      );
    }
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Material(
      color: t.paper.withValues(alpha: 0.94),
      child: SizedBox.expand(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandLoader(),
                const SizedBox(height: 20),
                ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'RAM ',
                          style: ramStyle(
                            15,
                            20,
                            t.ink,
                            weight: 600,
                            letterSpacing: 4.8,
                          ),
                        ),
                        TextSpan(
                          text: 'ALLIANCE',
                          style: ramStyle(
                            15,
                            20,
                            t.ink,
                            weight: 300,
                            letterSpacing: 4.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Semantics(
                  liveRegion: true,
                  label: _message,
                  excludeSemantics: true,
                  child: AnimatedSwitcher(
                    duration: reduce
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    child: Text(
                      _message,
                      key: ValueKey(_message),
                      textAlign: TextAlign.center,
                      style: ramStyle(14, 20, t.muted),
                    ),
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

/// Lo que devuelve [showBrandLoader] para cerrar el cargador.
class BrandLoaderHandle {
  BrandLoaderHandle._(this._close);

  final VoidCallback _close;

  /// Cierra el cargador (no hace nada si ya se cerró).
  void close() => _close();
}

/// Abre el cargador a pantalla completa sobre la capa raíz. No se cierra con un
/// toque fuera ni con el botón atrás: solo con [BrandLoaderHandle.close].
BrandLoaderHandle showBrandLoader(
  BuildContext context, {
  List<BrandLoaderStep> steps = reservationLoaderSteps,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = RawDialogRoute<void>(
    barrierDismissible: false,
    barrierColor: const Color(0x00000000),
    barrierLabel: 'Cargando',
    transitionDuration: const Duration(milliseconds: 180),
    settings: const RouteSettings(name: 'brand-loader'),
    pageBuilder: (context, animation, secondary) =>
        PopScope(canPop: false, child: BrandLoaderScreen(steps: steps)),
    transitionBuilder: (context, animation, secondary, child) =>
        FadeTransition(opacity: animation, child: child),
  );
  navigator.push(route);
  return BrandLoaderHandle._(() {
    if (!route.isActive) return;
    if (route.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(route);
    }
  });
}
