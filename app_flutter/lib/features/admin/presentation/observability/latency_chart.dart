import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/features/admin/domain/dashboard_format.dart';
import 'package:ram_alliance_app/features/admin/domain/observability_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/system_models.dart';
import 'package:ram_alliance_app/features/admin/presentation/dashboard/charts.dart';

/// Latencia de las rutas más usadas, pintada con `CustomPainter` (sin
/// librería de gráficas): la barra dorada es el promedio y la marca oscura el
/// máximo. Una ruta con errores 5xx se pinta en rojo y lo dice con texto. Los
/// mismos datos están siempre en la tabla de debajo («Ver datos en tabla»).
///
/// Es el equivalente de `LatencyChart.tsx` de React (que dibuja el historial
/// de un proveedor, una pantalla que React ya no enlaza) aplicado a lo que
/// informan los contadores del proceso.
class RouteLatencyChart extends StatefulWidget {
  const RouteLatencyChart({required this.routes, super.key});

  final List<RuntimeRuta> routes;

  @override
  State<RouteLatencyChart> createState() => _RouteLatencyChartState();
}

class _RouteLatencyChartState extends State<RouteLatencyChart> {
  int? _active;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final routes = widget.routes.take(10).toList();
    final slowest = routes.fold<int>(0, (m, r) => r.maxMs > m ? r.maxMs : m);
    final top = niceMax(slowest);
    final active = _active;
    return ChartCard(
      title: 'Latencia de las rutas más usadas',
      summary: routes.isEmpty
          ? 'Aún sin tráfico.'
          : '${routes.length} rutas. La más lenta tardó $slowest ms.',
      table: ChartTable(
        headers: const ['Ruta', 'Veces', 'Prom. (ms)', 'Máx. (ms)'],
        rows: [
          for (final r in routes)
            [shortRoute(r.route), '${r.count}', '${r.avgMs}', '${r.maxMs}'],
        ],
      ),
      readout: active != null && active < routes.length
          ? '${shortRoute(routes[active].route)}: prom. '
                '${routes[active].avgMs} ms, máx. ${routes[active].maxMs} ms'
          : null,
      child: routes.isEmpty
          ? const EmptyChart(text: 'Aún sin tráfico.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    children: [
                      _Key(color: t.goldText, label: 'Promedio'),
                      _Key(color: t.ink, label: 'Máximo'),
                      _Key(color: t.danger, label: 'Con errores 5xx'),
                    ],
                  ),
                ),
                for (final (i, r) in routes.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Semantics(
                      button: true,
                      excludeSemantics: true,
                      label:
                          '${shortRoute(r.route)}: promedio ${r.avgMs} ms, '
                          'máximo ${r.maxMs} ms'
                          '${r.serverErrors > 0 ? ', con errores 5xx' : ''}',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(RamRadius.lg),
                        onTap: () =>
                            setState(() => _active = active == i ? null : i),
                        onHover: (h) => setState(() => _active = h ? i : null),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    shortRoute(r.route),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.labelMedium,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${r.avgMs} / ${r.maxMs} ms'
                                  '${r.serverErrors > 0 ? ' · 5xx' : ''}',
                                  style:
                                      ramStyle(
                                        12,
                                        16,
                                        r.serverErrors > 0 ? t.danger : t.ink,
                                        weight: 700,
                                      ).copyWith(
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            CustomPaint(
                              size: const Size(double.infinity, 12),
                              painter: LatencyBarPainter(
                                avg: r.avgMs,
                                max: r.maxMs,
                                top: top,
                                track: t.ink.withValues(alpha: 0.08),
                                avgColor: r.serverErrors > 0
                                    ? t.danger
                                    : t.goldText,
                                maxColor: t.ink,
                                highlight: active == i,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
        child: const SizedBox.square(dimension: 10),
      ),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ],
  );
}

/// Una fila de la gráfica: pista, barra del promedio y marca del máximo.
class LatencyBarPainter extends CustomPainter {
  const LatencyBarPainter({
    required this.avg,
    required this.max,
    required this.top,
    required this.track,
    required this.avgColor,
    required this.maxColor,
    this.highlight = false,
  });

  final int avg;
  final int max;
  final double top;
  final Color track;
  final Color avgColor;
  final Color maxColor;
  final bool highlight;

  /// Ancho de una barra de [value] ms en una pista de [width] px; un valor
  /// pequeño pero no nulo sigue visible.
  static double barWidth(num value, double top, double width) =>
      top > 0 && value > 0 ? (value / top * width).clamp(3.0, width) : 0;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final r = Radius.circular(h / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, r),
      Paint()..color = track,
    );
    final avgW = barWidth(avg, top, size.width);
    if (avgW > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, avgW, h), r),
        Paint()..color = avgColor.withValues(alpha: highlight ? 1 : 0.9),
      );
    }
    final maxW = barWidth(max, top, size.width);
    if (maxW > 0) {
      final x = (maxW - 1.5).clamp(0.0, size.width - 3);
      canvas.drawRect(
        Rect.fromLTWH(x, -2, 3, h + 4),
        Paint()..color = maxColor,
      );
    }
  }

  @override
  bool shouldRepaint(LatencyBarPainter old) =>
      old.avg != avg ||
      old.max != max ||
      old.top != top ||
      old.avgColor != avgColor ||
      old.highlight != highlight;
}
