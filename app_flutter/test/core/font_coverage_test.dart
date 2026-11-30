import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Lee el `cmap` de un TTF (formatos 4 y 12) y devuelve los puntos de código
/// que la fuente dibuja.
Set<int> cmapOf(String path) {
  final bytes = File(path).readAsBytesSync();
  final d = ByteData.sublistView(bytes);
  final tables = d.getUint16(4);
  var cmapOffset = -1;
  for (var i = 0; i < tables; i++) {
    final rec = 12 + i * 16;
    final tag = String.fromCharCodes(bytes.sublist(rec, rec + 4));
    if (tag == 'cmap') cmapOffset = d.getUint32(rec + 8);
  }
  expect(cmapOffset, greaterThan(0), reason: 'sin tabla cmap en $path');
  final subtables = d.getUint16(cmapOffset + 2);
  final out = <int>{};
  for (var i = 0; i < subtables; i++) {
    final off = cmapOffset + d.getUint32(cmapOffset + 4 + i * 8 + 4);
    final format = d.getUint16(off);
    if (format == 4) {
      final segX2 = d.getUint16(off + 6);
      final ends = off + 14;
      final starts = ends + segX2 + 2;
      for (var s = 0; s < segX2 ~/ 2; s++) {
        final end = d.getUint16(ends + s * 2);
        final start = d.getUint16(starts + s * 2);
        if (start == 0xFFFF) continue;
        for (var c = start; c <= end; c++) {
          out.add(c);
        }
      }
    } else if (format == 12) {
      final groups = d.getUint32(off + 12);
      for (var g = 0; g < groups; g++) {
        final base = off + 16 + g * 12;
        for (var c = d.getUint32(base); c <= d.getUint32(base + 4); c++) {
          out.add(c);
        }
      }
    }
  }
  return out;
}

void main() {
  // Instrument Sans (latino) + SymbolsFallback (subconjunto de DejaVu Sans).
  // Si una cadena de `lib/` usa un símbolo que ninguna de las dos trae, saldría
  // como «tofu» en Android/Windows sin red: añádelo al subconjunto de
  // `assets/fonts/SymbolsFallback-Regular.ttf` (ver README, «Fuente»).
  test('todo carácter no ASCII de lib/ se dibuja con la fuente empaquetada', () {
    final covered = {
      ...cmapOf('assets/fonts/InstrumentSans-Variable.ttf'),
      ...cmapOf('assets/fonts/SymbolsFallback-Regular.ttf'),
    };
    // U+FEFF es la marca BOM de los CSV: no se dibuja nunca.
    const invisible = {0xFEFF};
    final used = <int, String>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('.g.dart') || f.path.endsWith('.freezed.dart')) {
        continue;
      }
      for (final rune in f.readAsStringSync().runes) {
        if (rune > 0x7e && !invisible.contains(rune)) {
          used.putIfAbsent(rune, () => f.path);
        }
      }
    }
    final missing = {
      for (final e in used.entries)
        if (!covered.contains(e.key))
          'U+${e.key.toRadixString(16).toUpperCase()} (${String.fromCharCode(e.key)}) en ${e.value}',
    };
    expect(missing, isEmpty, reason: 'glifos sin fuente: $missing');
  });

  test('el respaldo cubre las flechas y comparaciones que usa la app', () {
    final fallback = cmapOf('assets/fonts/SymbolsFallback-Regular.ttf');
    for (final c in '→←↑↓≥≤≠✓×·…•–—‹'.split('')) {
      final r = c.runes.first;
      final inSans = cmapOf('assets/fonts/InstrumentSans-Variable.ttf')
          .contains(r);
      expect(inSans || fallback.contains(r), isTrue, reason: 'falta $c');
    }
  });
}
