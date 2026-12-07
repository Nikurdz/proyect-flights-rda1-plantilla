import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/features/checkout/domain/checkout_logic.dart';

/// Cuenta atrás de la reserva: «Tu reserva expira en: 14:59». Con menos de 2
/// minutos pasa a rojo con icono y texto (nunca solo color); el aviso a
/// lectores de pantalla solo se da a los 5 y 1 minutos.
class Countdown extends StatefulWidget {
  const Countdown({
    this.venceEn,
    this.initialSeconds,
    this.onExpire,
    this.compact = false,
    super.key,
  });

  /// Instante (ISO) en que vence la reserva.
  final String? venceEn;

  /// Segundos que quedan según el servidor al cargar (manda sobre `venceEn`
  /// para no depender del reloj del dispositivo).
  final int? initialSeconds;
  final VoidCallback? onExpire;

  /// Versión corta («Expira en 14:59») para la barra de teléfonos; el aviso a
  /// lectores de pantalla sigue siendo el completo.
  final bool compact;

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  late int _seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _seconds = _initial();
    _start();
  }

  int _initial() {
    final given = widget.initialSeconds;
    if (given != null) return given < 0 ? 0 : given;
    final until = widget.venceEn;
    if (until != null) {
      final diff = DateTime.parse(until).difference(DateTime.now()).inSeconds;
      return diff < 0 ? 0 : diff;
    }
    return 900;
  }

  void _start() {
    _timer?.cancel();
    if (widget.venceEn == null && widget.initialSeconds == null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_seconds <= 1) {
        timer.cancel();
        setState(() => _seconds = 0);
        widget.onExpire?.call();
        return;
      }
      setState(() => _seconds--);
    });
  }

  @override
  void didUpdateWidget(Countdown old) {
    super.didUpdateWidget(old);
    if (old.venceEn != widget.venceEn ||
        old.initialSeconds != widget.initialSeconds) {
      _seconds = _initial();
      _start();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final urgent = _seconds < 120;
    final warning = !urgent && _seconds < 360;
    final (Color bg, Color fg) = urgent
        ? (t.dangerSoft, t.danger)
        : warning
        ? (t.warningSoft, t.warning)
        : (t.goldSoft, t.ink);
    final announcement = _seconds == 0
        ? 'Tu reserva expiró.'
        : _seconds <= 60
        ? 'Queda menos de 1 minuto para que expire tu reserva.'
        : _seconds <= 300
        ? 'Quedan menos de 5 minutos para que expire tu reserva.'
        : '';
    return Semantics(
      container: true,
      label:
          'Tu reserva expira en ${formatCountdown(_seconds)}'
          '${announcement.isEmpty ? '' : '. $announcement'}',
      liveRegion: announcement.isNotEmpty,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  urgent ? LucideIcons.triangleAlert : LucideIcons.clock,
                  size: 14,
                  color: fg,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: widget.compact
                              ? 'Expira en '
                              : 'Tu reserva expira en: ',
                          style: ramStyle(12, 16, fg, weight: 600),
                        ),
                        TextSpan(
                          text: formatCountdown(_seconds),
                          style: numStyle(ramStyle(12, 16, fg, weight: 600)),
                        ),
                        if (urgent && _seconds > 0 && !widget.compact)
                          TextSpan(
                            text: ' · Quedan menos de 2 minutos',
                            style: ramStyle(12, 16, fg, weight: 600),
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
    );
  }
}
