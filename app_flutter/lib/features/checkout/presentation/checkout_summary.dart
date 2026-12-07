import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/boarding_pass.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/features/checkout/domain/checkout_logic.dart';
import 'package:ram_alliance_app/features/checkout/presentation/countdown.dart';

String _plural(int count, String one, String many) =>
    '$count ${count == 1 ? one : many}';

int _minutes(TrayectoOferta leg) =>
    DateTime.parse(leg.llegada)
        .difference(DateTime.parse(leg.salida))
        .inMinutes;

/// Resumen de la compra: un pase por vuelo, quiénes viajan, el total y hasta
/// cuándo se retiene el cupo (`CheckoutSummary.tsx`).
class CheckoutSummary extends StatelessWidget {
  const CheckoutSummary({
    required this.oferta,
    this.onExpire,
    this.showCountdown = true,
    super.key,
  });

  final OfertaView oferta;
  final VoidCallback? onExpire;

  /// En teléfonos la barra fija muestra la cuenta atrás, así no se anuncia dos
  /// veces.
  final bool showCountdown;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final c = oferta.pasajeros;
    final until = holdUntil(oferta);
    final travellers = [
      _plural(c.adultos, 'adulto', 'adultos'),
      if (c.jovenes > 0) _plural(c.jovenes, 'joven', 'jóvenes'),
      if (c.ninos > 0) _plural(c.ninos, 'niño', 'niños'),
      if (c.infantes > 0)
        _plural(c.infantes, 'infante en brazos', 'infantes en brazos'),
    ];
    final legs = oferta.trayectos;
    final total = oferta.total;

    return Semantics(
      container: true,
      label: 'Resumen de tu compra',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < legs.length; i++) ...[
            BoardingPass(
              semanticLabel:
                  '${legs.length > 1 ? '${i == 0 ? 'Ida' : 'Vuelta'}: ' : ''}'
                  'vuelo ${legs[i].numeroVuelo} de ${legs[i].origen} a ${legs[i].destino}',
              origin: BoardingPassEndpoint(
                code: legs[i].origen,
                time: formatTime(legs[i].salida),
                date: formatWeekdayDate(legs[i].salida),
              ),
              destination: BoardingPassEndpoint(
                code: legs[i].destino,
                time: formatTime(legs[i].llegada),
                date: formatWeekdayDate(legs[i].llegada),
              ),
              duration: formatDuration(_minutes(legs[i])),
              details: Text.rich(
                TextSpan(
                  children: [
                    if (legs.length > 1)
                      TextSpan(
                        text: '${i == 0 ? 'Ida' : 'Vuelta'}. ',
                        style: TextStyle(
                          color: t.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    TextSpan(
                      text:
                          'Vuelo ${legs[i].numeroVuelo}, tarifa '
                          '${fareFamilyLabel(legs[i].familia)}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          RamCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(LucideIcons.users, size: 16, color: t.muted),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${travellers.join(', ')}. Horas de Ecuador.',
                        style: text.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(color: t.line, height: 1),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total del grupo', style: text.labelLarge),
                          Text(
                            'Tarifas e impuestos de todos los pasajeros, en dólares.',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    MoneyText(
                      amount: total?.monto,
                      currency: total?.moneda ?? oferta.moneda,
                      size: MoneySize.xxl,
                    ),
                  ],
                ),
                if (oferta.venceEn != null) ...[
                  const SizedBox(height: 16),
                  Divider(color: t.line, height: 1),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Text(
                        until.isNotEmpty
                            ? 'Tu cupo está retenido hasta las $until.'
                            : 'Tu cupo está retenido.',
                        style: text.bodySmall,
                      ),
                      if (showCountdown)
                        Countdown(
                          venceEn: oferta.venceEn,
                          initialSeconds: oferta.segundosRestantes,
                          onExpire: onExpire,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
