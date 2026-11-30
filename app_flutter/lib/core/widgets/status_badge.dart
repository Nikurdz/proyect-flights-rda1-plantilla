import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';

/// Tono de una insignia de estado.
enum BadgeTone { neutral, success, warning, danger }

/// Insignia de estado: el color nunca va solo, siempre lleva texto.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.label,
    this.tone = BadgeTone.neutral,
    super.key,
  });

  /// Insignia de una orden a partir del código de estado de la API.
  factory StatusBadge.order(String status, {Key? key}) => StatusBadge(
    key: key,
    label: orderStatusLabel(status),
    tone: orderStatusTone(status),
  );

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final (Color bg, Color fg) = switch (tone) {
      BadgeTone.success => (t.successSoft, t.success),
      BadgeTone.warning => (t.warningSoft, t.warning),
      BadgeTone.danger => (t.dangerSoft, t.danger),
      BadgeTone.neutral => (t.line, t.ink),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(label, style: ramStyle(12, 16, fg, weight: 600)),
      ),
    );
  }
}

const _orderStatus = <String, String>{
  'PENDIENTE_PAGO': 'Pendiente de pago',
  'PAGO_EN_VERIFICACION': 'Pago en verificación',
  'PAGADA': 'Pagada',
  'EMITIDA': 'Confirmada',
  'FALLIDA_COMPENSADA': 'No emitida (sin cobro)',
  'MODIFICADA': 'Modificada',
  'DEVOLUCION_EN_CURSO': 'Reembolso en curso',
  'REEMBOLSADA': 'Reembolsada',
  'EN_VIAJE': 'En viaje',
  'COMPLETADA': 'Completada',
  'EXPIRADA': 'Vencida',
};

/// Texto en español de un estado de orden (por defecto «En proceso»).
String orderStatusLabel(String status) => _orderStatus[status] ?? 'En proceso';

/// Tono de la insignia para un estado de orden.
BadgeTone orderStatusTone(String status) {
  switch (status) {
    case 'EMITIDA':
    case 'COMPLETADA':
    case 'EN_VIAJE':
      return BadgeTone.success;
    case 'FALLIDA_COMPENSADA':
    case 'EXPIRADA':
      return BadgeTone.danger;
    case 'PENDIENTE_PAGO':
    case 'PAGO_EN_VERIFICACION':
    case 'PAGADA':
      return BadgeTone.warning;
    default:
      return BadgeTone.neutral;
  }
}
