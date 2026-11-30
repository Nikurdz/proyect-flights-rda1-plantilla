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

/// El trazo de cada flecha: las que unen el mismo par de nodos se abren en
/// abanico (las opuestas a lados opuestos) y los lazos de un nodo consigo
/// mismo crecen hacia fuera. Una flecha a un nodo que no está en [layout] se
/// descarta.
List<PlacedEdge> placeEdges(Layout layout, List<DrawEdge> edges) {
  final pos = {for (final n in layout.nodes) n.id: n};
  final pairs = <String, List<DrawEdge>>{};
  final loops = <String, int>{};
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
    placed.add(
      PlacedEdge(
        e,
        edgeGeometry(
          a,
          b,
          group.indexOf(e),
          group.length,
          forward: e.desde.compareTo(e.hasta) < 0,
        ),
      ),
    );
  }
  return placed;
}
