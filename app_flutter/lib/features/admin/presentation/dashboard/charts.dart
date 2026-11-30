import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_dashboard.dart';
import 'package:ram_alliance_app/features/admin/domain/dashboard_format.dart';

/// Colores de las series, tomados del tema (claro u oscuro); las leyendas y las
/// tablas nunca dependen solo del color.
List<Color> chartPalette(RamTokens t) => [
  t.goldText,
  t.ink,
  t.muted,
  t.success,
  t.danger,
  t.gold,
  t.lineStrong,
  t.warning,
];

/// Datos de la tabla alternativa de una gráfica.
class ChartTable {
  const ChartTable({required this.headers, required this.rows});

  final List<String> headers;
  final List<List<String>> rows;
}

/// Tarjeta de una gráfica: título, resumen para lectores, la gráfica, una línea
/// de lectura (al tocar o pasar el puntero) y los datos en tabla.
class ChartCard extends StatefulWidget {
  const ChartCard({
    required this.title,
    required this.summary,
    required this.table,
    required this.child,
    this.readout,
    super.key,
  });

  final String title;
  final String summary;
  final ChartTable table;
  final String? readout;
  final Widget child;

  @override
  State<ChartCard> createState() => _ChartCardState();
}

class _ChartCardState extends State<ChartCard> {
  var _showTable = false;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: widget.title,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
          boxShadow: t.shadowCard,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(widget.title, style: text.titleSmall),
              ),
              const SizedBox(height: 12),
              Semantics(
                label: '${widget.title}. ${widget.summary}',
                image: true,
                child: widget.child,
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 20,
                child: Text(
                  widget.readout ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ramStyle(12, 18, t.ink, weight: 500),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _showTable = !_showTable),
                  icon: Icon(
                    _showTable
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    size: 14,
                  ),
                  label: Text(
                    _showTable ? 'Ocultar la tabla' : 'Ver datos en tabla',
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: t.muted,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(44, 36),
                  ),
                ),
              ),
              if (_showTable) _DataTableView(table: widget.table),
            ],
          ),
        ),
      ),
    );
  }
}

class _DataTableView extends StatelessWidget {
  const _DataTableView({required this.table});

  final ChartTable table;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final style = ramStyle(12, 16, t.ink);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 224),
      child: SingleChildScrollView(
        child: Table(
          border: TableBorder(horizontalInside: BorderSide(color: t.line)),
          children: [
            TableRow(
              children: [
                for (final h in table.headers)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      h,
                      style: style.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
            for (final row in table.rows)
              TableRow(
                children: [
                  for (final cell in row)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(cell, style: style),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class EmptyChart extends StatelessWidget {
  const EmptyChart({this.text = 'Sin datos en esta ventana.', super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Center(
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    ),
  );
}

const _chartHeight = 220.0;
const _padL = 44.0;
const _padR = 12.0;
const _padT = 10.0;
const _padB = 24.0;

void _text(
  Canvas canvas,
  String s,
  Offset at,
  Color color, {
  TextAlign align = TextAlign.center,
  double size = 10,
}) {
  final tp = TextPainter(
    text: TextSpan(text: s, style: ramStyle(size, size + 4, color)),
    textDirection: ui.TextDirection.ltr,
    textAlign: align,
  )..layout();
  final dx = switch (align) {
    TextAlign.end || TextAlign.right => at.dx - tp.width,
    TextAlign.start || TextAlign.left => at.dx,
    _ => at.dx - tp.width / 2,
  };
  tp.paint(canvas, Offset(dx, at.dy - tp.height / 2));
}

void _axis(
  Canvas canvas,
  Size size,
  num max,
  String Function(num) fmt,
  RamTokens t,
) {
  final line = Paint()
    ..color = t.line
    ..strokeWidth = 1;
  for (final f in const [0.0, 0.5, 1.0]) {
    final y = _padT + (1 - f) * (_chartHeight - _padT - _padB);
    canvas.drawLine(Offset(_padL, y), Offset(size.width - _padR, y), line);
    _text(
      canvas,
      fmt(max * f),
      Offset(_padL - 6, y),
      t.muted,
      align: TextAlign.end,
    );
  }
}

void _xLabels(
  Canvas canvas,
  List<String> labels,
  double Function(int) at,
  RamTokens t,
) {
  final step = math.max(1, (labels.length / 8).ceil());
  for (var i = 0; i < labels.length; i++) {
    if (i % step == 0 || i == labels.length - 1) {
      _text(
        canvas,
        shortDay(labels[i]),
        Offset(at(i), _chartHeight - 8),
        t.muted,
      );
    }
  }
}

/// Detecta qué punto o barra queda bajo el puntero y avisa el cambio.
class _Pointer extends StatelessWidget {
  const _Pointer({
    required this.indexAt,
    required this.onActive,
    required this.child,
  });

  final int? Function(double dx) indexAt;
  final ValueChanged<int?> onActive;
  final Widget child;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onHover: (e) => onActive(indexAt(e.localPosition.dx)),
    onExit: (_) => onActive(null),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (d) => onActive(indexAt(d.localPosition.dx)),
      onHorizontalDragUpdate: (d) => onActive(indexAt(d.localPosition.dx)),
      child: child,
    ),
  );
}

/// Serie diaria como una línea sobre un área dorada. Valores en centavos.
class RevenueAreaChart extends StatefulWidget {
  const RevenueAreaChart({
    required this.title,
    required this.days,
    required this.formatValue,
    super.key,
  });

  final String title;
  final List<DashDia> days;
  final String Function(int minor) formatValue;

  @override
  State<RevenueAreaChart> createState() => _RevenueAreaChartState();
}

class _RevenueAreaChartState extends State<RevenueAreaChart> {
  int? _active;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final days = widget.days;
    final fmt = widget.formatValue;
    final total = days.fold<int>(0, (n, d) => n + d.ingresosMinor);
    DashDia? best;
    for (final d in days) {
      if (best == null || d.ingresosMinor > best.ingresosMinor) best = d;
    }
    final active = _active;
    return ChartCard(
      title: widget.title,
      summary:
          'Total ${fmt(total)} en ${days.length} días. Mejor día: '
          '${best == null ? 'sin datos' : '${best.fecha} con ${fmt(best.ingresosMinor)}'}.',
      table: ChartTable(
        headers: const ['Fecha', 'Ingresos'],
        rows: [
          for (final d in days) [d.fecha, fmt(d.ingresosMinor)],
        ],
      ),
      readout: active != null && active < days.length
          ? '${days[active].fecha}: ${fmt(days[active].ingresosMinor)}'
          : null,
      child: days.isEmpty
          ? const EmptyChart()
          : LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                double x(int i) => days.length <= 1
                    ? (_padL + w - _padR) / 2
                    : _padL + i * (w - _padL - _padR) / (days.length - 1);
                return _Pointer(
                  onActive: (i) => setState(() => _active = i),
                  indexAt: (dx) {
                    var nearest = 0;
                    for (var i = 1; i < days.length; i++) {
                      if ((x(i) - dx).abs() < (x(nearest) - dx).abs()) {
                        nearest = i;
                      }
                    }
                    return nearest;
                  },
                  child: CustomPaint(
                    size: Size(w, _chartHeight),
                    painter: _AreaPainter(
                      days: days,
                      tokens: t,
                      active: active,
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _AreaPainter extends CustomPainter {
  _AreaPainter({
    required this.days,
    required this.tokens,
    required this.active,
  });

  final List<DashDia> days;
  final RamTokens tokens;
  final int? active;

  @override
  void paint(Canvas canvas, Size size) {
    final max = niceMax(
      days.fold<int>(0, (m, d) => math.max(m, d.ingresosMinor)),
    );
    _axis(canvas, size, max, compactUsd, tokens);
    final w = size.width;
    double x(int i) => days.length <= 1
        ? (_padL + w - _padR) / 2
        : _padL + i * (w - _padL - _padR) / (days.length - 1);
    double y(num v) => _padT + (1 - v / max) * (_chartHeight - _padT - _padB);
    final pts = [
      for (var i = 0; i < days.length; i++)
        Offset(x(i), y(days[i].ingresosMinor)),
    ];
    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      line.lineTo(p.dx, p.dy);
    }
    final area = Path.from(line)
      ..lineTo(pts.last.dx, y(0))
      ..lineTo(pts.first.dx, y(0))
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, _padT),
            const Offset(0, _chartHeight - _padB),
            [
              tokens.gold.withValues(alpha: 0.55),
              tokens.gold.withValues(alpha: 0.05),
            ],
          ),
      )
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..color = tokens.goldText,
      );
    for (var i = 0; i < pts.length; i++) {
      final r = active == i ? 5.0 : (days.length > 40 ? 2.0 : 3.5);
      canvas
        ..drawCircle(pts[i], r, Paint()..color = tokens.ink)
        ..drawCircle(
          pts[i],
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = tokens.gold,
        );
    }
    _xLabels(canvas, [for (final d in days) d.fecha], x, tokens);
  }

  @override
  bool shouldRepaint(_AreaPainter old) =>
      old.days != days || old.active != active || old.tokens != tokens;
}

/// Dos series de barras por día: dorado macizo = órdenes, rojo rayado =
/// cancelaciones.
class DailyBarsChart extends StatefulWidget {
  const DailyBarsChart({required this.title, required this.days, super.key});

  final String title;
  final List<DashDia> days;

  @override
  State<DailyBarsChart> createState() => _DailyBarsChartState();
}

class _DailyBarsChartState extends State<DailyBarsChart> {
  int? _active;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final days = widget.days;
    final totO = days.fold<int>(0, (n, d) => n + d.ordenes);
    final totC = days.fold<int>(0, (n, d) => n + d.cancelaciones);
    final active = _active;
    return ChartCard(
      title: widget.title,
      summary: '$totO órdenes y $totC cancelaciones en ${days.length} días.',
      table: ChartTable(
        headers: const ['Fecha', 'Órdenes', 'Cancelaciones'],
        rows: [
          for (final d in days) [d.fecha, '${d.ordenes}', '${d.cancelaciones}'],
        ],
      ),
      readout: active != null && active < days.length
          ? '${days[active].fecha}: ${days[active].ordenes} órdenes, '
                '${days[active].cancelaciones} cancelaciones'
          : null,
      child: days.isEmpty
          ? const EmptyChart()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(
                    spacing: 16,
                    children: [
                      _LegendDot(
                        color: t.goldText,
                        label: 'Órdenes',
                        style: text.labelSmall,
                      ),
                      _LegendDot(
                        color: t.danger,
                        label: 'Cancelaciones',
                        hatched: true,
                        style: text.labelSmall,
                      ),
                    ],
                  ),
                ),
                LayoutBuilder(
                  builder: (context, c) {
                    final w = c.maxWidth;
                    final slot = (w - _padL - _padR) / days.length;
                    return _Pointer(
                      onActive: (i) => setState(() => _active = i),
                      indexAt: (dx) {
                        final i = ((dx - _padL) / slot).floor();
                        return i < 0 || i >= days.length ? null : i;
                      },
                      child: CustomPaint(
                        size: Size(w, _chartHeight),
                        painter: _BarsPainter(
                          days: days,
                          tokens: t,
                          active: active,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    this.hatched = false,
    this.style,
  });

  final Color color;
  final String label;
  final bool hatched;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CustomPaint(
        size: const Size(12, 12),
        painter: _SwatchPainter(color: color, hatched: hatched),
      ),
      const SizedBox(width: 6),
      Text(label, style: style),
    ],
  );
}

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter({required this.color, required this.hatched});

  final Color color;
  final bool hatched;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(2),
    );
    if (!hatched) {
      canvas.drawRRect(r, Paint()..color = color);
      return;
    }
    _hatch(canvas, Offset.zero & size, color);
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.color != color || old.hatched != hatched;
}

/// Rectángulo rayado en diagonal con borde: distingue una serie sin color.
void _hatch(Canvas canvas, Rect rect, Color color) {
  canvas
    ..save()
    ..clipRect(rect)
    ..drawRect(rect, Paint()..color = color.withValues(alpha: 0.15));
  final p = Paint()
    ..color = color
    ..strokeWidth = 1.4;
  for (var x = rect.left - rect.height; x < rect.right; x += 4) {
    canvas.drawLine(
      Offset(x, rect.bottom),
      Offset(x + rect.height, rect.top),
      p,
    );
  }
  canvas
    ..restore()
    ..drawRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = color,
    );
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.days,
    required this.tokens,
    required this.active,
  });

  final List<DashDia> days;
  final RamTokens tokens;
  final int? active;

  @override
  void paint(Canvas canvas, Size size) {
    final max = niceMax(
      days.fold<int>(
        0,
        (m, d) => math.max(m, math.max(d.ordenes, d.cancelaciones)),
      ),
    );
    _axis(canvas, size, max, (v) => '${v.round()}', tokens);
    final slot = (size.width - _padL - _padR) / days.length;
    // ignore: prefer_int_literals
    final bw = math.max(1.5, math.min(14.0, slot / 2 - 1));
    const baseY = _chartHeight - _padB;
    double h(num v) => v / max * (_chartHeight - _padT - _padB);
    for (var i = 0; i < days.length; i++) {
      final d = days[i];
      final cx = _padL + slot * i + slot / 2;
      final dim = active != null && active != i;
      final o = Paint()
        ..color = tokens.goldText.withValues(alpha: dim ? 0.55 : 1);
      canvas.drawRect(
        Rect.fromLTWH(cx - bw - 0.5, baseY - h(d.ordenes), bw, h(d.ordenes)),
        o,
      );
      if (d.cancelaciones > 0) {
        _hatch(
          canvas,
          Rect.fromLTWH(
            cx + 0.5,
            baseY - h(d.cancelaciones),
            bw,
            h(d.cancelaciones),
          ),
          tokens.danger.withValues(alpha: dim ? 0.55 : 1),
        );
      }
    }
    _xLabels(
      canvas,
      [for (final d in days) d.fecha],
      (i) => _padL + slot * i + slot / 2,
      tokens,
    );
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.days != days || old.active != active || old.tokens != tokens;
}

/// Una barra horizontal de [HBarsChart].
class HBarItem {
  const HBarItem({
    required this.label,
    required this.value,
    required this.display,
    this.highlight = false,
    this.note,
  });

  final String label;
  final double value;
  final String display;
  final bool highlight;
  final String? note;
}

/// Barras horizontales; las resaltadas van en rojo y llevan una marca de texto
/// para que el color no sea la única pista.
class HBarsChart extends StatefulWidget {
  const HBarsChart({
    required this.title,
    required this.items,
    required this.valueHeader,
    required this.summary,
    this.max,
    this.flagText = 'alta',
    this.empty,
    super.key,
  });

  final String title;
  final List<HBarItem> items;
  final double? max;
  final String valueHeader;
  final String summary;
  final String flagText;
  final String? empty;

  @override
  State<HBarsChart> createState() => _HBarsChartState();
}

class _HBarsChartState extends State<HBarsChart> {
  int? _active;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final items = widget.items;
    final top =
        widget.max ?? items.fold<double>(0, (m, i) => math.max(m, i.value));
    final active = _active;
    return ChartCard(
      title: widget.title,
      summary: widget.summary,
      table: ChartTable(
        headers: ['Elemento', widget.valueHeader],
        rows: [
          for (final i in items) [i.label, i.display],
        ],
      ),
      readout: active != null && active < items.length
          ? '${items[active].label}: ${items[active].display}'
                '${items[active].note != null ? ' (${items[active].note})' : ''}'
          : null,
      child: items.isEmpty
          ? EmptyChart(text: widget.empty ?? 'Sin datos en esta ventana.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, it) in items.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Semantics(
                      button: true,
                      label:
                          '${it.label}: ${it.display}'
                          '${it.highlight ? ', ${widget.flagText}' : ''}',
                      excludeSemantics: true,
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
                                Flexible(
                                  child: Text(
                                    it.label,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.labelLarge,
                                  ),
                                ),
                                if (it.highlight) ...[
                                  const SizedBox(width: 6),
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: t.dangerSoft,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      child: Text(
                                        widget.flagText,
                                        style: ramStyle(
                                          11,
                                          14,
                                          t.danger,
                                          weight: 700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                Text(
                                  it.display,
                                  style: ramStyle(13, 18, t.ink, weight: 700)
                                      .copyWith(
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: SizedBox(
                                height: 10,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: ColoredBox(
                                        color: t.ink.withValues(alpha: 0.08),
                                      ),
                                    ),
                                    FractionallySizedBox(
                                      widthFactor: top > 0
                                          ? (it.value / top).clamp(
                                              it.value > 0 ? 0.02 : 0.0,
                                              1.0,
                                            )
                                          : 0,
                                      child: ColoredBox(
                                        color: it.highlight
                                            ? t.danger
                                            : t.goldText,
                                        child: const SizedBox.expand(),
                                      ),
                                    ),
                                  ],
                                ),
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

/// Dona con una leyenda que repite valores y porcentajes.
class DonutChart extends StatefulWidget {
  const DonutChart({
    required this.title,
    required this.slices,
    this.empty,
    super.key,
  });

  final String title;
  final List<Slice> slices;
  final String? empty;

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart> {
  int? _active;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final slices = widget.slices;
    final total = slices.fold<int>(0, (n, s) => n + s.value);
    final palette = chartPalette(t);
    final active = _active;
    return ChartCard(
      title: widget.title,
      summary: slices.isEmpty
          ? 'Sin datos.'
          : 'Total $total. ${slices.map((s) => '${s.label} ${sharePct(s.value, total)}').join(', ')}.',
      table: ChartTable(
        headers: const ['Categoría', 'Cantidad', 'Porcentaje'],
        rows: [
          for (final s in slices)
            [s.label, '${s.value}', sharePct(s.value, total)],
        ],
      ),
      readout: active != null && active < slices.length
          ? '${slices[active].label}: ${slices[active].value} '
                '(${sharePct(slices[active].value, total)})'
          : null,
      child: slices.isEmpty
          ? EmptyChart(text: widget.empty ?? 'Sin datos en esta ventana.')
          : Wrap(
              spacing: 20,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GestureDetector(
                  onTapDown: (d) {
                    const c = Offset(72, 72);
                    final v = d.localPosition - c;
                    var a = math.atan2(v.dy, v.dx) + math.pi / 2;
                    if (a < 0) a += 2 * math.pi;
                    var acc = 0.0;
                    for (var i = 0; i < slices.length; i++) {
                      acc += slices[i].value / total * 2 * math.pi;
                      if (a <= acc) {
                        setState(() => _active = i);
                        return;
                      }
                    }
                  },
                  child: CustomPaint(
                    size: const Size(144, 144),
                    painter: _DonutPainter(
                      slices: slices,
                      palette: palette,
                      track: t.ink.withValues(alpha: 0.08),
                      ink: t.ink,
                      active: active,
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 160,
                    maxWidth: 320,
                  ),
                  child: Column(
                    children: [
                      for (final (i, s) in slices.indexed)
                        InkWell(
                          onTap: () =>
                              setState(() => _active = active == i ? null : i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: palette[i % palette.length],
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: const SizedBox.square(dimension: 10),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    s.label,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodySmall?.copyWith(
                                      color: t.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${s.value} · ${sharePct(s.value, total)}',
                                  style: ramStyle(12, 16, t.ink, weight: 700),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.slices,
    required this.palette,
    required this.track,
    required this.ink,
    required this.active,
  });

  final List<Slice> slices;
  final List<Color> palette;
  final Color track;
  final Color ink;
  final int? active;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const radius = 52.0 * 144 / 140;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..color = track,
    );
    final total = slices.fold<int>(0, (n, s) => n + s.value);
    var start = -math.pi / 2;
    for (var i = 0; i < slices.length; i++) {
      final sweep = slices[i].value / total * 2 * math.pi;
      final gap = slices.length > 1 ? math.min(0.02, sweep / 2) : 0.0;
      canvas.drawArc(
        rect,
        start,
        math.max(0.001, sweep - gap),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = active == i ? 24 : 20
          ..color = palette[i % palette.length],
      );
      start += sweep;
    }
    final tp = TextPainter(
      text: TextSpan(text: '$total', style: ramStyle(18, 22, ink, weight: 700)),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.slices != slices || old.active != active || old.ink != ink;
}
