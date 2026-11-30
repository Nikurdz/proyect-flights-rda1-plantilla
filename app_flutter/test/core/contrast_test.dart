import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

double _lin(double c) =>
    c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color c) =>
    0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b);

/// Relación de contraste WCAG 2.1 entre dos colores opacos.
double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  // Pares texto/fondo que la app dibuja de verdad. AA: 4,5:1 para texto
  // normal; 3:1 para controles y bordes que identifican un campo.
  final themes = <String, RamTokens>{
    'claro': RamTokens.light,
    'oscuro': RamTokens.dark,
  };

  group('contraste AA de los tokens', () {
    for (final MapEntry(key: name, value: t) in themes.entries) {
      final text = <String, (Color, Color)>{
        'ink sobre paper': (t.ink, t.paper),
        'ink sobre surface': (t.ink, t.surface),
        'muted sobre paper': (t.muted, t.paper),
        'muted sobre surface': (t.muted, t.surface),
        'goldText sobre paper': (t.goldText, t.paper),
        'goldText sobre surface': (t.goldText, t.surface),
        'goldText sobre goldSoft': (t.goldText, t.goldSoft),
        'ink sobre goldSoft': (t.ink, t.goldSoft),
        'muted sobre goldSoft': (t.muted, t.goldSoft),
        'onInk sobre ink (botón primario)': (t.onInk, t.ink),
        'onGold sobre gold (botón de compra)': (t.onGold, t.gold),
        'onDanger sobre danger': (t.onDanger, t.danger),
        'success sobre surface': (t.success, t.surface),
        'success sobre successSoft': (t.success, t.successSoft),
        'danger sobre surface': (t.danger, t.surface),
        'danger sobre dangerSoft': (t.danger, t.dangerSoft),
        'warning sobre surface': (t.warning, t.surface),
        'warning sobre warningSoft': (t.warning, t.warningSoft),
      };
      for (final MapEntry(key: label, value: (fg, bg)) in text.entries) {
        test('$name: $label >= 4,5:1', () {
          expect(
            contrast(fg, bg),
            greaterThanOrEqualTo(4.5),
            reason: '$label = ${contrast(fg, bg).toStringAsFixed(2)}',
          );
        });
      }
      test('$name: el borde de los controles >= 3:1 sobre surface y paper', () {
        expect(contrast(t.lineStrong, t.surface), greaterThanOrEqualTo(3));
        expect(contrast(t.lineStrong, t.paper), greaterThanOrEqualTo(3));
      });
      test('$name: el relleno dorado se distingue de la superficie (3:1)', () {
        expect(contrast(t.gold, t.surface), greaterThanOrEqualTo(3));
      });
    }
  });
}
