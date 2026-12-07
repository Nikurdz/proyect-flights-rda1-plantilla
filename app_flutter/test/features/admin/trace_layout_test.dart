import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_layout.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_models.dart';

TrazaNodo node(String id, String tipo) =>
    TrazaNodo(id: id, etiqueta: id.toUpperCase(), tipo: tipo);

DrawEdge edge(String desde, String hasta, {int orden = 1}) => DrawEdge(
  key: '$orden|$desde|$hasta',
  desde: desde,
  hasta: hasta,
  etiqueta: 'x',
  estado: 'OK',
  orden: orden,
);

void main() {
  group('layoutNodes', () {
    test(
      'cliente a la izquierda, servicio al centro, externo a la derecha',
      () {
        final l = layoutNodes([
          node('web', 'cliente'),
          node('api', 'servicio'),
          node('booking', 'externo'),
        ]);
        expect([for (final n in l.nodes) n.x], [130, 450, 770]);
        expect([for (final n in l.nodes) n.y], [50, 50, 50]);
        expect(l.width, 900);
      },
    );

    test('un tipo desconocido va al centro y las filas bajan por columna', () {
      final l = layoutNodes([
        node('a', 'servicio'),
        node('b', 'raro'),
        node('c', 'servicio'),
        node('d', 'cliente'),
      ]);
      final byId = {for (final n in l.nodes) n.id: n};
      expect(byId['b']!.x, 450);
      expect(byId['b']!.y, 140);
      expect(byId['c']!.y, 230);
      expect(byId['d']!.y, 50);
    });

    test('la altura crece con la columna más larga', () {
      expect(layoutNodes([node('a', 'servicio')]).height, 50 * 2 + 23);
      final tall = layoutNodes([
        for (var i = 0; i < 5; i++) node('n$i', 'servicio'),
      ]);
      expect(tall.height, 100 + 4 * 90 + 23);
      // Sin nodos sigue habiendo un alto mínimo.
      expect(layoutNodes(const []).height, 123);
      expect(layoutNodes(const []).nodes, isEmpty);
    });
  });

  group('clipToBox', () {
    test('sale por el borde derecho si el destino está a la derecha', () {
      const c = Point(100, 100);
      final p = clipToBox(c, const Point(500, 100));
      expect(p.x, 100 + nodeW / 2);
      expect(p.y, 100);
    });

    test('sale por abajo si el destino está debajo', () {
      final p = clipToBox(const Point(0, 0), const Point(0, 300));
      expect(p.x, 0);
      expect(p.y, nodeH / 2);
    });

    test('un destino en el mismo punto devuelve el centro', () {
      expect(
        clipToBox(const Point(5, 5), const Point(5, 5)),
        const Point(5, 5),
      );
    });
  });

  group('edgeGeometry', () {
    const a = Point(130, 50);
    const b = Point(450, 50);

    test('una sola flecha va recta entre los bordes de los nodos', () {
      final g = edgeGeometry(a, b, 0, 1, forward: true);
      expect(g.start.x, closeTo(130 + nodeW / 2, 1e-9));
      expect(g.end.x, closeTo(450 - nodeW / 2, 1e-9));
      expect(g.c1.y, 50);
      expect(g.label.y, closeTo(50, 1e-9));
      expect(g.c2, isNull);
      expect(g.path, startsWith('M '));
      expect(g.path, contains(' Q '));
    });

    test('las flechas de ida y vuelta se curvan a lados opuestos', () {
      // Las dos son del mismo par: una es la 0 de 2 y la otra la 1 de 2.
      final ida = edgeGeometry(a, b, 0, 2, forward: true);
      final vuelta = edgeGeometry(b, a, 1, 2, forward: false);
      expect(ida.label.y, isNot(closeTo(vuelta.label.y, 1)));
      expect((ida.label.y - 50).sign, isNot((vuelta.label.y - 50).sign));
    });

    test('varias flechas del mismo par se abren en abanico', () {
      final ys = [
        for (var i = 0; i < 3; i++)
          edgeGeometry(a, b, i, 3, forward: true).label.y,
      ];
      expect(ys[0], lessThan(ys[1]));
      expect(ys[1], lessThan(ys[2]));
      // La del medio queda en la recta.
      expect(ys[1], closeTo(50, 1e-9));
    });

    test('la curva se muestrea de un extremo al otro', () {
      final g = edgeGeometry(a, b, 0, 2, forward: true);
      final pts = g.sample(8);
      expect(pts, hasLength(9));
      expect(pts.first.x, closeTo(g.start.x, 1e-9));
      expect(pts.last.x, closeTo(g.end.x, 1e-9));
      expect(g.arrivalFrom, g.c1);
    });
  });

  group('loopGeometry', () {
    test('un lazo sale y vuelve al lado derecho del nodo', () {
      const at = Point(450, 140);
      final g = loopGeometry(at, 0);
      expect(g.start, const Point(450 + nodeW / 2, 130));
      expect(g.end, const Point(450 + nodeW / 2, 150));
      expect(g.c2, isNotNull);
      expect(g.path, contains(' C '));
      expect(g.label.y, 140);
      expect(g.arrivalFrom, g.c2);
    });

    test('varios lazos crecen hacia fuera', () {
      const at = Point(450, 140);
      expect(
        loopGeometry(at, 1).label.x,
        greaterThan(loopGeometry(at, 0).label.x),
      );
      expect(loopGeometry(at, 2).c1.y, lessThan(loopGeometry(at, 1).c1.y));
    });

    test('el muestreo del lazo termina en su extremo', () {
      final g = loopGeometry(const Point(0, 0), 0);
      final last = g.sample().last;
      expect(
        math.sqrt(
          math.pow(last.x - g.end.x, 2) + math.pow(last.y - g.end.y, 2),
        ),
        lessThan(1e-9),
      );
    });
  });

  group('placeEdges', () {
    final layout = layoutNodes([
      node('web', 'cliente'),
      node('api', 'servicio'),
      node('pagos', 'servicio'),
    ]);

    test('coloca cada flecha, también los lazos', () {
      final placed = placeEdges(layout, [
        edge('web', 'api'),
        edge('api', 'pagos', orden: 2),
        edge('api', 'api', orden: 3),
        edge('api', 'api', orden: 4),
      ]);
      expect(placed, hasLength(4));
      expect(placed[2].geometry.c2, isNotNull);
      // El segundo lazo del mismo nodo queda más afuera.
      expect(
        placed[3].geometry.label.x,
        greaterThan(placed[2].geometry.label.x),
      );
    });

    test('ida y vuelta entre dos nodos no se superponen', () {
      final placed = placeEdges(layout, [
        edge('api', 'pagos'),
        edge('pagos', 'api', orden: 2),
      ]);
      expect(
        placed[0].geometry.label.x,
        isNot(closeTo(placed[1].geometry.label.x, 1)),
      );
    });

    test('una flecha a un nodo que no existe se descarta', () {
      final placed = placeEdges(layout, [edge('web', 'nada')]);
      expect(placed, isEmpty);
    });

    group('flechas entre nodos no contiguos', () {
      final tall = layoutNodes([
        node('web', 'cliente'),
        node('api', 'servicio'),
        node('pagos', 'servicio'),
        node('webhooks', 'servicio'),
        node('booking', 'externo'),
      ]);

      bool overlaps(EdgeGeometry g, Set<String> except) => g
          .sample(60)
          .any(
            (p) => tall.nodes.any(
              (n) =>
                  !except.contains(n.id) &&
                  (p.x - n.x).abs() < nodeW / 2 &&
                  (p.y - n.y).abs() < nodeH / 2,
            ),
          );

      test('API → Webhooks rodea a Pagos por un carril lateral', () {
        final placed = placeEdges(tall, [edge('api', 'webhooks')]);
        final g = placed.single.geometry;
        expect(g.c2, isNotNull);
        expect(overlaps(g, {'api', 'webhooks'}), isFalse);
        // Sale por el lado derecho de la columna, nunca por dentro de ella.
        expect(
          g.sample(60).every((p) => p.x >= 450 + nodeW / 2 - 0.01),
          isTrue,
        );
      });

      test(
        'dos flechas no contiguas de una columna usan carriles distintos',
        () {
          final placed = placeEdges(tall, [
            edge('api', 'webhooks'),
            edge('webhooks', 'api', orden: 2),
          ]);
          expect(
            placed[0].geometry.label.x,
            lessThan(placed[1].geometry.label.x),
          );
        },
      );

      test('una flecha entre nodos contiguos no cambia', () {
        final placed = placeEdges(tall, [edge('api', 'pagos')]);
        expect(placed.single.geometry.c2, isNull);
      });

      test('cliente → externo no atraviesa la columna central', () {
        final placed = placeEdges(tall, [edge('web', 'booking')]);
        expect(overlaps(placed.single.geometry, {'web', 'booking'}), isFalse);
      });

      test('la columna de la derecha rodea por su lado izquierdo', () {
        final right = layoutNodes([
          node('b1', 'externo'),
          node('b2', 'externo'),
          node('b3', 'externo'),
        ]);
        final g = placeEdges(right, [edge('b1', 'b3')]).single.geometry;
        expect(g.label.x, lessThan(770 - nodeW / 2));
      });
    });
  });
}
