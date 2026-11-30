import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_layout.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_models.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_parts.dart';

/// Cuánto tiempo se resalta una flecha que no estaba en la actualización
/// anterior.
const newEdgeHighlight = Duration(seconds: 5);

Color _toneColor(RamTokens t, AuditTone tone) => switch (tone) {
  AuditTone.success => t.success,
  AuditTone.warning => t.warning,
  AuditTone.danger => t.danger,
  AuditTone.neutral => t.muted,
};

/// Grafo de nodos de la comunicación entre componentes (`TraceFlowGraph.tsx`),
/// pintado con `CustomPainter` dentro de un `InteractiveViewer` (zoom con
/// pellizco o botones, arrastre). Es solo una vista: el backend decide qué
/// nodos y flechas existen. Al lado (o debajo en pantallas estrechas) va la
/// lista de pasos con el mismo contenido en texto, que es lo que leen los
/// lectores de pantalla y lo cómodo en el móvil; elegir un paso o tocar una
/// flecha muestra su detalle.
class TraceFlowGraph extends StatefulWidget {
  const TraceFlowGraph({
    required this.nodos,
    this.aristas,
    this.enlaces,
    this.truncado = false,
    super.key,
  });

  final List<TrazaNodo> nodos;

  /// Flujo de una operación: flechas numeradas.
  final List<TrazaArista>? aristas;

  /// Mapa general: flechas con su total, rojas si hubo errores.
  final List<TrazaEnlace>? enlaces;
  final bool truncado;

  @override
  State<TraceFlowGraph> createState() => _TraceFlowGraphState();
}

class _TraceFlowGraphState extends State<TraceFlowGraph> {
  final _controller = TransformationController();
  Timer? _freshTimer;
  late List<DrawEdge> _edges;
  late Layout _layout;
  late List<PlacedEdge> _placed;
  late Map<String, String> _labels;
  String? _selectedKey;
  Set<String> _fresh = const {};
  Set<String>? _seen;
  String? _fittedFor;
  Size _viewport = Size.zero;

  bool get _isFlow => widget.aristas != null;

  @override
  void initState() {
    super.initState();
    _compute();
    _seen = {for (final e in _edges) e.key};
  }

  @override
  void didUpdateWidget(TraceFlowGraph old) {
    super.didUpdateWidget(old);
    _compute();
    final keys = {for (final e in _edges) e.key};
    final previous = _seen;
    _seen = keys;
    if (previous == null) return;
    final added = keys.difference(previous);
    if (added.isEmpty) return;
    _freshTimer?.cancel();
    _fresh = added;
    _freshTimer = Timer(newEdgeHighlight, () {
      if (mounted) setState(() => _fresh = const {});
    });
  }

  @override
  void dispose() {
    _freshTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _compute() {
    _edges = widget.aristas != null
        ? flowEdges(widget.aristas!)
        : mapEdges(widget.enlaces ?? const []);
    final all = nodesWithEdgeEnds(widget.nodos, _edges);
    _layout = layoutNodes(all);
    _labels = {for (final n in all) n.id: n.etiqueta};
    _placed = placeEdges(_layout, _edges);
  }

  String _name(String id) => _labels[id] ?? id;

  String _describe(DrawEdge e) =>
      '${e.orden != null ? 'Paso ${e.orden}: ' : ''}${_name(e.desde)} a '
      '${_name(e.hasta)}, ${e.etiqueta}. Estado: ${estadoTraza(e.estado).label}';

  void _select(String key) => setState(() => _selectedKey = key);

  /// Ajusta el diagrama completo al recuadro (una vez por tamaño de recuadro y
  /// de diagrama) y lo centra.
  void _fit(Size viewport) {
    final key = '${viewport.width}x${viewport.height}/${_layout.height}';
    if (_fittedFor == key) return;
    _fittedFor = key;
    final scale = math
        .min(
          1,
          math.min(
            viewport.width / _layout.width,
            viewport.height / _layout.height,
          ),
        )
        .toDouble();
    final dx = (viewport.width - _layout.width * scale) / 2;
    _controller.value = Matrix4.identity()
      ..translateByDouble(dx, 0, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  void _zoom(double factor, Size viewport) {
    final current = _controller.value.getMaxScaleOnAxis();
    final next = (current * factor).clamp(0.3, 3.0);
    final ratio = next / current;
    final focal = Offset(viewport.width / 2, viewport.height / 2);
    final m = _controller.value.clone()
      ..translateByDouble(focal.dx, focal.dy, 0, 1)
      ..scaleByDouble(ratio, ratio, 1, 1)
      ..translateByDouble(-focal.dx, -focal.dy, 0, 1);
    _controller.value = m;
  }

  DrawEdge? get _selected {
    for (final e in _edges) {
      if (e.key == _selectedKey) return e;
    }
    return null;
  }

  /// La flecha más cercana a un toque (en coordenadas del diagrama).
  String? _hit(Offset p) {
    String? best;
    var bestDistance = 16.0;
    for (final pe in _placed) {
      var d = (Offset(pe.geometry.label.x, pe.geometry.label.y) - p).distance;
      for (final s in pe.geometry.sample()) {
        d = math.min(d, (Offset(s.x, s.y) - p).distance);
      }
      if (d < bestDistance) {
        bestDistance = d;
        best = pe.edge.key;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final compact = context.screenSize == ScreenSize.compact;
    final side = _SidePanel(
      isFlow: _isFlow,
      edges: _edges,
      selected: _selected,
      fresh: _fresh,
      selectedKey: _selectedKey,
      name: _name,
      onSelect: _select,
    );
    final frame = Semantics(
      container: true,
      label:
          'Diagrama de nodos de la comunicación entre componentes: '
          '${_layout.nodes.length} nodos y ${_edges.length} flechas. La lista '
          'de pasos tiene el mismo contenido en texto.',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.paper,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(RamRadius.xl),
          child: LayoutBuilder(
            builder: (context, c) {
              // El recuadro se ajusta al diagrama ya reducido al ancho, para no
              // dejar un hueco vacío debajo.
              final fitScale = math.min(1, c.maxWidth / _layout.width);
              final height = (_layout.height * fitScale + 32).clamp(
                140.0,
                compact ? 320.0 : 520.0,
              );
              _viewport = Size(c.maxWidth, height);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _fit(_viewport);
              });
              return SizedBox(
                width: c.maxWidth,
                height: height,
                child: InteractiveViewer(
                  transformationController: _controller,
                  constrained: false,
                  minScale: 0.3,
                  maxScale: 3,
                  boundaryMargin: const EdgeInsets.all(48),
                  child: GestureDetector(
                    key: const ValueKey('trace-canvas'),
                    onTapUp: (d) {
                      final key = _hit(d.localPosition);
                      if (key != null) _select(key);
                    },
                    child: CustomPaint(
                      key: const ValueKey('trace-graph'),
                      size: Size(_layout.width, _layout.height),
                      painter: TraceGraphPainter(
                        layout: _layout,
                        edges: _placed,
                        tokens: t,
                        selectedKey: _selectedKey,
                        fresh: _fresh,
                        onSelect: _select,
                        describe: _describe,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    final viewer = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        frame,
        Align(
          alignment: Alignment.centerRight,
          child: _ZoomButtons(
            onIn: () => _zoom(1.25, _viewport),
            onOut: () => _zoom(0.8, _viewport),
            onFit: () {
              _fittedFor = null;
              _fit(_viewport);
            },
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.truncado)
          AdminNote.text(
            'El flujo se cortó en 500 pasos: se muestran solo los primeros.',
            icon: LucideIcons.triangleAlert,
            tone: BadgeTone.warning,
          ),
        if (!compact)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: viewer),
              const SizedBox(width: 16),
              Expanded(child: side),
            ],
          )
        else ...[
          viewer,
          const SizedBox(height: 4),
          Text(
            'Pellizca para acercar y arrastra para mover el diagrama; la '
            'lista de abajo tiene los mismos pasos.',
            style: text.bodySmall,
          ),
          const SizedBox(height: 12),
          side,
        ],
      ],
    );
  }
}

class _ZoomButtons extends StatelessWidget {
  const _ZoomButtons({
    required this.onIn,
    required this.onOut,
    required this.onFit,
  });

  final VoidCallback onIn;
  final VoidCallback onOut;
  final VoidCallback onFit;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(RamRadius.lg),
        border: Border.all(color: t.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Acercar el diagrama',
            icon: const Icon(LucideIcons.zoomIn, size: 18),
            onPressed: onIn,
          ),
          IconButton(
            tooltip: 'Alejar el diagrama',
            icon: const Icon(LucideIcons.zoomOut, size: 18),
            onPressed: onOut,
          ),
          IconButton(
            tooltip: 'Ajustar el diagrama al ancho',
            icon: const Icon(LucideIcons.maximize, size: 18),
            onPressed: onFit,
          ),
        ],
      ),
    );
  }
}

/// Detalle de la flecha elegida y la lista de pasos.
class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.isFlow,
    required this.edges,
    required this.selected,
    required this.fresh,
    required this.selectedKey,
    required this.name,
    required this.onSelect,
  });

  final bool isFlow;
  final List<DrawEdge> edges;
  final DrawEdge? selected;
  final Set<String> fresh;
  final String? selectedKey;
  final String Function(String id) name;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final sel = selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          container: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(RamRadius.xl),
              border: Border.all(color: t.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Detalle de la flecha', style: text.titleSmall),
                  const SizedBox(height: 6),
                  if (sel == null)
                    Text(
                      'Elige una flecha (toque, clic o un paso de la lista) '
                      'para ver su detalle.',
                      style: text.bodySmall,
                    )
                  else
                    _Detail(edge: sel, name: name),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(
            isFlow ? 'Pasos del flujo' : 'Enlaces',
            style: text.titleSmall,
          ),
        ),
        const SizedBox(height: 6),
        if (edges.isEmpty)
          Text('Sin comunicaciones registradas.', style: text.bodySmall)
        else
          Semantics(
            container: true,
            label: isFlow
                ? 'Pasos del flujo en orden'
                : 'Enlaces entre componentes',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in edges)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _StepTile(
                      edge: e,
                      name: name,
                      fresh: fresh.contains(e.key),
                      selected: e.key == selectedKey,
                      onTap: () => onSelect(e.key),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.edge, required this.name});

  final DrawEdge edge;
  final String Function(String id) name;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget row(String k, Widget v) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(
              k,
              style: text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(child: v),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row(
          'Ruta',
          Text(
            '${name(edge.desde)} → ${name(edge.hasta)}',
            style: text.bodySmall,
          ),
        ),
        row('Etiqueta', Text(edge.etiqueta, style: text.bodySmall)),
        if (edge.fuente != null)
          row('Fuente', Text(fuenteLabel(edge.fuente!), style: text.bodySmall)),
        row(
          'Estado',
          Align(
            alignment: Alignment.centerLeft,
            child: TraceStatusBadge(estado: edge.estado),
          ),
        ),
        if (edge.ms != null)
          row(
            'Duración',
            Text(formatDuration(edge.ms!), style: text.bodySmall),
          ),
        if (edge.en != null)
          row(
            'Hora (Ecuador)',
            Text(formatAdminDateTime(edge.en!), style: text.bodySmall),
          ),
        if (edge.correlationId != null)
          row(
            'Id de solicitud',
            SelectableText(
              edge.correlationId!,
              style: numStyleOf(text.bodySmall),
            ),
          ),
        if (edge.total != null)
          row(
            'Total',
            Text(
              '${edge.total} (${edge.errores ?? 0} con error)',
              style: text.bodySmall,
            ),
          ),
      ],
    );
  }
}

TextStyle numStyleOf(TextStyle? style) => (style ?? const TextStyle()).copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.edge,
    required this.name,
    required this.fresh,
    required this.selected,
    required this.onTap,
  });

  final DrawEdge edge;
  final String Function(String id) name;
  final bool fresh;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final e = edge;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(RamRadius.lg),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fresh ? t.warningSoft : t.surface,
            borderRadius: BorderRadius.circular(RamRadius.lg),
            border: Border.all(
              color: selected
                  ? t.goldText
                  : fresh
                  ? t.warning
                  : t.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      if (e.orden != null)
                        TextSpan(
                          text: '${e.orden}. ',
                          style: numStyleOf(text.labelLarge),
                        ),
                      TextSpan(
                        text: '${name(e.desde)} → ${name(e.hasta)}',
                        style: text.labelLarge,
                      ),
                      TextSpan(text: ': ${e.etiqueta}'),
                    ],
                  ),
                  style: text.bodySmall?.copyWith(color: t.ink),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TraceStatusBadge(estado: e.estado),
                    if (e.ms != null)
                      Text(formatDuration(e.ms!), style: text.bodySmall),
                    if (e.en != null)
                      Text(
                        formatAdminDateTime(e.en!),
                        style: numStyleOf(text.bodySmall),
                      ),
                    if (fresh)
                      Text(
                        'Nuevo',
                        style: text.bodySmall?.copyWith(
                          color: t.warning,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pinta los nodos y las flechas del grafo. Cada flecha se anuncia a los
/// lectores de pantalla como un botón (`semanticsBuilder`).
class TraceGraphPainter extends CustomPainter {
  const TraceGraphPainter({
    required this.layout,
    required this.edges,
    required this.tokens,
    required this.selectedKey,
    required this.fresh,
    required this.onSelect,
    required this.describe,
  });

  final Layout layout;
  final List<PlacedEdge> edges;
  final RamTokens tokens;
  final String? selectedKey;
  final Set<String> fresh;
  final ValueChanged<String> onSelect;
  final String Function(DrawEdge edge) describe;

  static TextPainter _text(
    String s,
    TextStyle style, {
    double maxWidth = double.infinity,
  }) => TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: ui.TextDirection.ltr,
    textAlign: TextAlign.center,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);

  double _weight(DrawEdge e) => e.total != null
      ? 1.5 + math.min(5, math.log(e.total! + 1) / math.ln2)
      : 2;

  @override
  void paint(Canvas canvas, Size size) {
    final t = tokens;
    // Nodos.
    for (final n in layout.nodes) {
      final rect = Rect.fromCenter(
        center: Offset(n.x, n.y),
        width: nodeW,
        height: nodeH,
      );
      final rr = RRect.fromRectAndRadius(rect, const Radius.circular(10));
      canvas
        ..drawRRect(rr, Paint()..color = t.surface)
        ..drawRRect(
          rr,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = t.ink,
        );
      final tp = _text(
        n.etiqueta,
        ramStyle(13, 18, t.ink, weight: 700),
        maxWidth: nodeW - 12,
      );
      tp.paint(canvas, Offset(n.x - tp.width / 2, n.y - tp.height / 2));
    }
    // Flechas.
    for (final pe in edges) {
      final e = pe.edge;
      final g = pe.geometry;
      final tone = estadoTraza(e.estado).tone;
      final color = _toneColor(t, tone);
      final isSelected = e.key == selectedKey;
      final isNew = fresh.contains(e.key);
      final width = isSelected || isNew ? _weight(e) + 2 : _weight(e);
      final path = Path()..moveTo(g.start.x, g.start.y);
      if (g.c2 == null) {
        path.quadraticBezierTo(g.c1.x, g.c1.y, g.end.x, g.end.y);
      } else {
        path.cubicTo(g.c1.x, g.c1.y, g.c2!.x, g.c2!.y, g.end.x, g.end.y);
      }
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color;
      if (tone == AuditTone.danger) {
        _dashed(canvas, path, stroke);
      } else {
        canvas.drawPath(path, stroke);
      }
      _arrowHead(canvas, g, color);
      final center = Offset(g.label.x, g.label.y);
      canvas
        ..drawCircle(
          center,
          11,
          Paint()..color = isNew ? t.warningSoft : t.surface,
        )
        ..drawCircle(
          center,
          11,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = isSelected ? 3 : 2
            ..color = color,
        );
      final number = _text(
        '${e.numero ?? ''}',
        ramStyle(11, 14, t.ink, weight: 800),
      );
      number.paint(
        canvas,
        center - Offset(number.width / 2, number.height / 2),
      );
      if (e.orden != null) {
        final halo = _text(
          e.etiqueta,
          ramStyle(11, 14, t.ink).copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..color = t.paper,
          ),
          maxWidth: 180,
        );
        final label = _text(e.etiqueta, ramStyle(11, 14, t.ink), maxWidth: 180);
        final at = center - Offset(label.width / 2, 16 + label.height);
        halo.paint(canvas, at);
        label.paint(canvas, at);
      }
    }
  }

  void _arrowHead(Canvas canvas, EdgeGeometry g, Color color) {
    final from = g.arrivalFrom;
    final dx = g.end.x - from.x;
    final dy = g.end.y - from.y;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len == 0) return;
    final ux = dx / len;
    final uy = dy / len;
    const size = 9.0;
    final tip = Offset(g.end.x, g.end.y);
    final base = tip - Offset(ux, uy) * size;
    final perp = Offset(-uy, ux) * (size * 0.5);
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(base.dx + perp.dx, base.dy + perp.dy)
        ..lineTo(base.dx - perp.dx, base.dy - perp.dy)
        ..close(),
      Paint()..color = color,
    );
  }

  void _dashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(TraceGraphPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.edges != edges ||
      oldDelegate.tokens != tokens ||
      oldDelegate.selectedKey != selectedKey ||
      !_sameSet(oldDelegate.fresh, fresh);

  static bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (final n in layout.nodes)
          CustomPainterSemantics(
            rect: Rect.fromCenter(
              center: Offset(n.x, n.y),
              width: nodeW,
              height: nodeH,
            ),
            properties: SemanticsProperties(
              label: 'Componente ${n.etiqueta}',
              textDirection: ui.TextDirection.ltr,
            ),
          ),
        for (final pe in edges)
          CustomPainterSemantics(
            rect: Rect.fromCenter(
              center: Offset(pe.geometry.label.x, pe.geometry.label.y),
              width: 28,
              height: 28,
            ),
            properties: SemanticsProperties(
              label: describe(pe.edge),
              button: true,
              selected: pe.edge.key == selectedKey,
              textDirection: ui.TextDirection.ltr,
              onTap: () => onSelect(pe.edge.key),
            ),
          ),
      ];

  @override
  bool shouldRebuildSemantics(TraceGraphPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.edges != edges ||
      oldDelegate.selectedKey != selectedKey;
}
