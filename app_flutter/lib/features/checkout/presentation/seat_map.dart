import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/features/checkout/domain/seats.dart';

/// Elección sobre un asiento: la etiqueta corta (número del pasajero) y si es
/// del pasajero que está eligiendo ahora.
class SeatPick {
  const SeatPick({required this.tag, required this.mine});

  final String tag;
  final bool mine;
}

const _left = ['A', 'B', 'C'];
const _right = ['D', 'E', 'F'];

/// Cabina de un pasillo: A-B-C | D-E-F, una fila por línea. Solo presenta: la
/// página tiene el estado. Cada estado se distingue por más que el color
/// (libre, espacio extra, elección propia/otra, apartado con reloj y trama,
/// ocupado con cruz).
class SeatMap extends StatelessWidget {
  const SeatMap({
    required this.filas,
    required this.picks,
    required this.onSelect,
    this.takenInfo = const {},
    super.key,
  });

  final List<FilaAsientos> filas;
  final Map<String, SeatPick> picks;
  final ValueChanged<String> onSelect;

  /// Nota por asiento tomado (p. ej. la reserva que lo tiene), para el back
  /// office.
  final Map<String, String> takenInfo;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return LayoutBuilder(
      builder: (context, c) {
        // 6 asientos + etiqueta de fila + pasillo + márgenes; el asiento se
        // encoge para caber hasta en 320 px (mínimo 28).
        const gap = 5.0;
        const label = 24.0;
        const aisle = 20.0;
        const pad = 12.0;
        final available = c.maxWidth - pad * 2 - label - aisle - gap * 7;
        final size = (available / 6).clamp(28.0, 38.0);
        return Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: t.paper,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.line),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: pad,
                vertical: 16,
              ),
              child: Semantics(
                container: true,
                label: 'Mapa de asientos',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(width: label + gap),
                          for (final col in _left) ...[
                            SizedBox(
                              width: size,
                              child: Center(
                                child: Text(
                                  col,
                                  style: ramStyle(12, 16, t.muted, weight: 500),
                                ),
                              ),
                            ),
                            const SizedBox(width: gap),
                          ],
                          const SizedBox(width: aisle),
                          for (final col in _right) ...[
                            SizedBox(
                              width: size,
                              child: Center(
                                child: Text(
                                  col,
                                  style: ramStyle(12, 16, t.muted, weight: 500),
                                ),
                              ),
                            ),
                            const SizedBox(width: gap),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final fila in filas)
                      Padding(
                        padding: const EdgeInsets.only(bottom: gap),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: label,
                              child: ExcludeSemantics(
                                child: Text(
                                  '${fila.rowNumber}',
                                  textAlign: TextAlign.end,
                                  style: numStyle(ramStyle(12, 16, t.muted)),
                                ),
                              ),
                            ),
                            const SizedBox(width: gap),
                            for (final col in _left) ...[
                              _SeatCell(
                                column: col,
                                seat: _byColumn(fila.seats, col),
                                size: size,
                                picks: picks,
                                takenInfo: takenInfo,
                                onSelect: onSelect,
                              ),
                              const SizedBox(width: gap),
                            ],
                            const SizedBox(width: aisle),
                            for (final col in _right) ...[
                              _SeatCell(
                                column: col,
                                seat: _byColumn(fila.seats, col),
                                size: size,
                                picks: picks,
                                takenInfo: takenInfo,
                                onSelect: onSelect,
                              ),
                              const SizedBox(width: gap),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

AsientoMapa? _byColumn(List<AsientoMapa> seats, String column) {
  for (final s in seats) {
    if (s.seatNumber.endsWith(column)) return s;
  }
  return null;
}

/// Colores de cada estado, compartidos por el mapa y la leyenda para que no
/// puedan discrepar.
class SeatTone {
  const SeatTone(this.fill, this.border, this.fg, {this.dashed = false});

  final Color fill;
  final Color border;
  final Color fg;
  final bool dashed;
}

SeatTone seatTone(RamTokens t, SeatKind kind) => switch (kind) {
  SeatKind.free => SeatTone(t.surface, t.lineStrong, t.ink),
  SeatKind.extra => SeatTone(
    t.goldSoft,
    t.goldText.withValues(alpha: 0.6),
    t.goldText,
  ),
  SeatKind.taken => SeatTone(t.ink.withValues(alpha: 0.1), t.line, t.muted),
  SeatKind.held => SeatTone(t.surface, t.muted, t.muted, dashed: true),
  SeatKind.mine => SeatTone(t.gold, t.gold, t.onGold),
  SeatKind.other => SeatTone(t.ink, t.ink, t.onInk),
};

enum SeatKind { free, extra, taken, held, mine, other }

class _SeatCell extends StatelessWidget {
  const _SeatCell({
    required this.column,
    required this.seat,
    required this.size,
    required this.picks,
    required this.takenInfo,
    required this.onSelect,
  });

  final String column;
  final AsientoMapa? seat;
  final double size;
  final Map<String, SeatPick> picks;
  final Map<String, String> takenInfo;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final s = seat;
    // La última fila puede ser más corta.
    if (s == null) return SizedBox.square(dimension: size);

    final pick = picks[s.seatNumber];
    final state = seatStateOf(s);
    final taken = state == SeatState.held || state == SeatState.occupied;
    final held = state == SeatState.held;
    final traits = seatTraits(s.characteristics);
    final holder = takenInfo[s.seatNumber];

    final kind = pick != null
        ? (pick.mine ? SeatKind.mine : SeatKind.other)
        : taken
        ? (held ? SeatKind.held : SeatKind.taken)
        : state == SeatState.extra
        ? SeatKind.extra
        : SeatKind.free;
    final tone = seatTone(t, kind);

    final stateText = pick != null
        ? (pick.mine ? 'tu elección' : 'elegido (pasajero ${pick.tag})')
        : taken
        ? (holder != null
              ? 'reservado ($holder)'
              : held
              ? 'apartado por otro cliente'
              : 'ocupado')
        : 'libre';

    final Widget content = pick != null
        ? Text(pick.tag, style: ramStyle(12, 16, tone.fg, weight: 600))
        : held
        ? Icon(LucideIcons.clock3, size: 14, color: tone.fg)
        : taken
        ? Text('×', style: ramStyle(14, 16, tone.fg, weight: 600))
        : Text(column, style: ramStyle(12, 16, tone.fg, weight: 600));

    return Semantics(
      button: true,
      enabled: !taken || pick != null,
      selected: pick?.mine ?? false,
      label:
          'Asiento ${s.seatNumber}, $stateText${traits.isEmpty ? '' : ', $traits'}',
      excludeSemantics: true,
      child: Tooltip(
        message:
            '${s.seatNumber}${traits.isEmpty ? '' : ' · $traits'}'
            '${holder != null
                ? ' · $holder'
                : held && pick == null
                ? ' · apartado por otro cliente'
                : ''}',
        child: InkWell(
          onTap: taken && pick == null ? null : () => onSelect(s.seatNumber),
          borderRadius: BorderRadius.circular(8),
          child: CustomPaint(
            painter: tone.dashed ? _HatchPainter(tone.border) : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tone.dashed ? null : tone.fill,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: tone.border,
                  width: kind == SeatKind.mine ? 2 : 1,
                ),
              ),
              child: SizedBox.square(
                dimension: size,
                child: Center(child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Trama diagonal del asiento apartado: lo distingue del ocupado sin color.
class _HatchPainter extends CustomPainter {
  const _HatchPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;
    canvas.clipRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
    );
    for (var x = -size.height; x < size.width; x += 5) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_HatchPainter old) => old.color != color;
}

/// Leyenda: cada estado con su muestra y su palabra, nunca solo color.
class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;

    Widget item(SeatKind kind, String label, [Widget? child]) {
      final tone = seatTone(t, kind);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            painter: tone.dashed ? _HatchPainter(tone.border) : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tone.dashed ? null : tone.fill,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: tone.border),
              ),
              child: SizedBox.square(
                dimension: 20,
                child: Center(child: child),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: text.bodySmall)),
        ],
      );
    }

    return Semantics(
      container: true,
      label: 'Significado de los asientos',
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 8,
        children: [
          item(SeatKind.free, 'Libre'),
          item(SeatKind.extra, 'Más espacio o salida de emergencia'),
          item(SeatKind.mine, 'Tu elección'),
          item(SeatKind.other, 'Otro pasajero tuyo'),
          item(
            SeatKind.held,
            'Apartado',
            Icon(
              LucideIcons.clock3,
              size: 12,
              color: seatTone(t, SeatKind.held).fg,
            ),
          ),
          item(
            SeatKind.taken,
            'Ocupado',
            Text('×', style: ramStyle(12, 14, seatTone(t, SeatKind.taken).fg)),
          ),
        ],
      ),
    );
  }
}
