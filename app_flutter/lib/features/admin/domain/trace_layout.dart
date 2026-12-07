/// Geometría del grafo de nodos de la trazabilidad. Portada tal cual de
/// `frontend/src/lib/trace-layout.ts`: funciones puras, sin Flutter, para
/// probarlas sin pantalla. El backend decide qué nodos y flechas existen.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show immutable;

import 'package:ram_alliance_app/features/admin/domain/trace_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_models.dart';

const nodeW = 132.0;
const nodeH = 46.0;
const graphW = 900.0;

const _columnX = {'cliente': 130.0, 'servicio': 450.0, 'externo': 770.0};
const _rowGap = 90.0;
const _top = 50.0;

@immutable
class Point {
  const Point(this.x, this.y);

  final double x;
  final double y;

  @override
  bool operator ==(Object other) =>
      other is Point && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'Point($x, $y)';
}

/// Un nodo con su posición (centro).
class PlacedNode extends Point {
  const PlacedNode(this.node, super.x, super.y);

  final TrazaNodo node;

  String get id => node.id;
  String get etiqueta => node.etiqueta;
  String get tipo => node.tipo;
}

class Layout {
  const Layout({
    required this.nodes,
    required this.width,
    required this.height,
  });

  final List<PlacedNode> nodes;
  final double width;
  final double height;
}

/// `cliente` a la izquierda, `servicio` al centro, `externo` a la derecha;
/// cualquier otro tipo va al centro. El orden dentro de una columna es el de
/// la API.
Layout layoutNodes(List<TrazaNodo> nodos) {
  final rows = <String, int>{};
  final nodes = [
    for (final n in nodos)
      () {
        final column = _columnX.containsKey(n.tipo) ? n.tipo : 'servicio';
        final row = rows[column] ?? 0;
        rows[column] = row + 1;
        return PlacedNode(n, _columnX[column]!, _top + row * _rowGap);
      }(),
  ];
  final maxRows = math.max(1, rows.values.fold<int>(0, math.max));
  return Layout(
    nodes: nodes,
    width: graphW,
    height: _top * 2 + (maxRows - 1) * _rowGap + nodeH / 2,
  );
}

/// El punto donde el segmento desde el centro de un nodo hacia [towards] sale
/// de su caja.
Point clipToBox(Point center, Point towards) {
  final dx = towards.x - center.x;
  final dy = towards.y - center.y;
  if (dx == 0 && dy == 0) return center;
  final t = math.min(
    dx != 0 ? nodeW / 2 / dx.abs() : double.infinity,
    dy != 0 ? nodeH / 2 / dy.abs() : double.infinity,
  );
  return Point(center.x + dx * t, center.y + dy * t);
}

/// Una flecha: curva cuadrática ([c2] nulo) o cúbica (el lazo de un nodo
/// consigo mismo), y el punto donde va su número.
class EdgeGeometry {
  const EdgeGeometry({
    required this.start,
    required this.c1,
    required this.end,
    required this.label,
    this.c2,
  });

  final Point start;
  final Point c1;
  final Point? c2;
  final Point end;
  final Point label;

  /// El mismo trazo que el atributo `d` del SVG de React.
  String get path => c2 == null
      ? 'M ${start.x} ${start.y} Q ${c1.x} ${c1.y} ${end.x} ${end.y}'
      : 'M ${start.x} ${start.y} C ${c1.x} ${c1.y} ${c2!.x} ${c2!.y} '
            '${end.x} ${end.y}';

  /// La tangente de llegada, para orientar la punta de la flecha.
  Point get arrivalFrom => c2 ?? c1;

  /// Puntos de la curva (para saber qué flecha tocó la persona).
  List<Point> sample([int steps = 24]) {
    Point at(double t) {
      final u = 1 - t;
      final cubic = c2;
      if (cubic == null) {
        return Point(
          u * u * start.x + 2 * u * t * c1.x + t * t * end.x,
          u * u * start.y + 2 * u * t * c1.y + t * t * end.y,
        );
      }
      return Point(
        u * u * u * start.x +
            3 * u * u * t * c1.x +
            3 * u * t * t * cubic.x +
            t * t * t * end.x,
        u * u * u * start.y +
            3 * u * u * t * c1.y +
            3 * u * t * t * cubic.y +
            t * t * t * end.y,
      );
    }

    return [for (var i = 0; i <= steps; i++) at(i / steps)];
  }
}

/// Trazo de la flecha número [index] entre [count] entre el mismo par de
/// nodos. [forward] dice si va en el sentido canónico del par, para que las
/// flechas opuestas se curven a lados opuestos y no se pisen.
EdgeGeometry edgeGeometry(
  Point from,
  Point to,
  int index,
  int count, {
  required bool forward,
}) {
  final offset = (index - (count - 1) / 2) * 44;
  final dx = to.x - from.x;
  final dy = to.y - from.y;
  final len = math.sqrt(dx * dx + dy * dy);
  final length = len == 0 ? 1.0 : len;
  final sign = forward ? 1.0 : -1.0;
  // Perpendicular al sentido canónico (de `from` a `to` si va hacia delante).
  final px = (-dy / length) * sign;
  final py = (dx / length) * sign;
  final mid = Point((from.x + to.x) / 2, (from.y + to.y) / 2);
  final control = Point(mid.x + px * offset * 2, mid.y + py * offset * 2);
  final start = clipToBox(from, control);
  final end = clipToBox(to, control);
  final label = Point(
    0.25 * start.x + 0.5 * control.x + 0.25 * end.x,
    0.25 * start.y + 0.5 * control.y + 0.25 * end.y,
  );
  return EdgeGeometry(start: start, c1: control, end: end, label: label);
}

/// Un lazo en el lado derecho del nodo (`ordenes -> ordenes`); varios lazos
/// crecen hacia fuera.
EdgeGeometry loopGeometry(Point at, int index) {
  final size = 46.0 + index * 26;
  final x = at.x + nodeW / 2;
  return EdgeGeometry(
    start: Point(x, at.y - 10),
    c1: Point(x + size, at.y - size),
    c2: Point(x + size, at.y + size),
    end: Point(x, at.y + 10),
    label: Point(x + size * 0.75, at.y),
  );
}

/// Una flecha con su trazo ya calculado.
class PlacedEdge {
  const PlacedEdge(this.edge, this.geometry);

  final DrawEdge edge;
  final EdgeGeometry geometry;
}

String _pairKey(DrawEdge e) => ([e.desde, e.hasta]..sort()).join('|');

/// Margen libre alrededor de un nodo que una flecha no debe pisar.
const _clearance = 8.0;

/// Cuánto sale hacia fuera el primer carril lateral y cuánto se separa cada
/// carril siguiente de la misma columna.
const _laneFirst = 30.0;
const _laneStep = 18.0;

bool _touches(Point p, PlacedNode n) =>
    (p.x - n.x).abs() < nodeW / 2 + _clearance &&
    (p.y - n.y).abs() < nodeH / 2 + _clearance;

/// Cuántos puntos de [geometry] caen sobre un nodo que no sea [a] ni [b].
int _collisions(EdgeGeometry geometry, Layout layout, String a, String b) {
  var hits = 0;
  final others = [
    for (final n in layout.nodes)
      if (n.id != a && n.id != b) n,
  ];
  for (final p in geometry.sample(48)) {
    if (others.any((n) => _touches(p, n))) hits++;
  }
  return hits;
}

/// Una flecha cúbica con el tramo central ([midY]) a esa altura y el rótulo en
/// su punto medio.
EdgeGeometry _viaGap(PlacedNode a, PlacedNode b, double midY) {
  final s = b.x >= a.x ? 1.0 : -1.0;
  final start = Point(a.x + s * nodeW / 2, a.y);
  final end = Point(b.x - s * nodeW / 2, b.y);
  final dx = end.x - start.x;
  // y(0,5) de una cúbica con c1.y = c2.y = c es (a.y + 6c + b.y) / 8.
  final c = (8 * midY - start.y - end.y) / 6;
  final c1 = Point(start.x + dx * 0.35, c);
  final c2 = Point(end.x - dx * 0.35, c);
  return EdgeGeometry(
    start: start,
    c1: c1,
    c2: c2,
    end: end,
    label: Point(
      (start.x + 3 * c1.x + 3 * c2.x + end.x) / 8,
      (start.y + 3 * c1.y + 3 * c2.y + end.y) / 8,
    ),
  );
}

/// Una flecha entre dos nodos de la misma columna con otros en medio: sale por
/// un lado, rodea la columna por el carril [lane] y vuelve. La columna de la
/// derecha usa su lado izquierdo para no salirse del lienzo.
EdgeGeometry _viaLane(PlacedNode a, PlacedNode b, int lane) {
  final s = a.x > graphW - 200 ? -1.0 : 1.0;
  final bulge = _laneFirst + lane * _laneStep;
  final x = a.x + s * nodeW / 2;
  final control = x + s * bulge / 0.75;
  return EdgeGeometry(
    start: Point(x, a.y),
    c1: Point(control, a.y),
    c2: Point(control, b.y),
    end: Point(x, b.y),
    label: Point(x + s * bulge, (a.y + b.y) / 2),
  );
}

/// Si el trazo directo atraviesa otros nodos (p. ej. API Vuelos → Webhooks con
/// Pagos en medio), busca otro que no los toque: un carril lateral en la misma
/// columna, o un paso por la franja libre entre dos filas si cruza columnas.
EdgeGeometry _avoiding(
  Layout layout,
  PlacedNode a,
  PlacedNode b,
  EdgeGeometry direct,
  Map<double, int> lanes,
) {
  if (_collisions(direct, layout, a.id, b.id) == 0) return direct;
  if ((a.x - b.x).abs() < 1) {
    final lane = lanes[a.x] ?? 0;
    lanes[a.x] = lane + 1;
    return _viaLane(a, b, lane);
  }
  final mid = (a.y + b.y) / 2;
  final rows = {for (final n in layout.nodes) n.y}.toList()..sort();
  final gaps = <double>[
    rows.first - _rowGap / 2,
    for (var i = 0; i + 1 < rows.length; i++) (rows[i] + rows[i + 1]) / 2,
    rows.last + _rowGap / 2,
  ]..sort((p, q) => (p - mid).abs().compareTo((q - mid).abs()));
  var best = direct;
  var bestHits = _collisions(direct, layout, a.id, b.id);
  for (final gap in gaps) {
    final g = _viaGap(a, b, gap);
    final hits = _collisions(g, layout, a.id, b.id);
    if (hits < bestHits) {
      best = g;
      bestHits = hits;
      if (hits == 0) break;
    }
  }
  return best;
}

/// El trazo de cada flecha: las que unen el mismo par de nodos se abren en
/// abanico (las opuestas a lados opuestos), los lazos de un nodo consigo mismo
/// crecen hacia fuera y las que atravesarían otros nodos los rodean por un
/// carril lateral. Una flecha a un nodo que no está en [layout] se descarta.
List<PlacedEdge> placeEdges(Layout layout, List<DrawEdge> edges) {
  final pos = {for (final n in layout.nodes) n.id: n};
  final pairs = <String, List<DrawEdge>>{};
  final loops = <String, int>{};
  final lanes = <double, int>{};
  for (final e in edges) {
    if (e.desde == e.hasta) continue;
    pairs.putIfAbsent(_pairKey(e), () => []).add(e);
  }
  final placed = <PlacedEdge>[];
  for (final e in edges) {
    final a = pos[e.desde];
    final b = pos[e.hasta];
    if (a == null || b == null) continue;
    if (e.desde == e.hasta) {
      final i = loops[e.desde] ?? 0;
      loops[e.desde] = i + 1;
      placed.add(PlacedEdge(e, loopGeometry(a, i)));
      continue;
    }
    final group = pairs[_pairKey(e)]!;
    final direct = edgeGeometry(
      a,
      b,
      group.indexOf(e),
      group.length,
      forward: e.desde.compareTo(e.hasta) < 0,
    );
    placed.add(PlacedEdge(e, _avoiding(layout, a, b, direct, lanes)));
  }
  return placed;
}
