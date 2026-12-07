import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/catalog.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/money/money.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/boarding_pass.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/ram_badge.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/features/search/domain/search_params.dart';

/// Un vuelo de los resultados como pase de abordar con talón de precio
/// (`FlightCard.tsx`).
class FlightCard extends StatelessWidget {
  const FlightCard({
    required this.itinerario,
    required this.onSelect,
    this.passengerCount = 1,
    this.group = const PassengerCounts(),
    this.bestValue = false,
    this.fastest = false,
    this.recommended = false,
    super.key,
  });

  final Itinerario itinerario;
  final VoidCallback onSelect;

  /// Pasajeros que necesitan asiento, para el aviso de agotado.
  final int passengerCount;

  /// El grupo buscado, para mostrar el total junto al precio por adulto.
  final PassengerCounts group;

  /// El vuelo de menor total de la lista: «Más conveniente».
  final bool bestValue;

  /// El único vuelo estrictamente más rápido (sin insignia en un empate).
  final bool fastest;

  /// El único vuelo recomendado de la lista.
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final it = itinerario;
    final soldOut = it.agotado;
    final departure = formatTime(it.salida);
    final arrival = formatTime(it.llegada);
    final price = it.precioDesde;
    final perAdult = price?.formatted ?? '-';
    final currency = price?.moneda ?? 'USD';
    final totalMinor = groupTotalMinorFromAdultPrice(price?.money.minor, group);
    final multiple = group.total > 1;
    final stops = it.escalas > 0
        ? '${it.escalas} ${it.escalas == 1 ? 'escala' : 'escalas'}'
        : 'Directo';
    final operador = it.operador?.nombre ?? '';

    final badges = <Widget>[
      if (bestValue && !soldOut)
        const RamBadge(
          label: 'Más conveniente',
          variant: RamBadgeVariant.secondary,
          icon: LucideIcons.wallet,
        ),
      if (recommended && !soldOut)
        const RamBadge(
          label: 'Recomendado',
          variant: RamBadgeVariant.warning,
          icon: LucideIcons.star,
        ),
      if (fastest && !soldOut)
        const RamBadge(label: 'Más rápido', icon: LucideIcons.clock),
      if (soldOut)
        const RamBadge(
          label: 'Agotado',
          variant: RamBadgeVariant.primary,
          icon: LucideIcons.ban,
        ),
      if (!soldOut && it.ultimosAsientos)
        const RamBadge(
          label: 'Últimos asientos a este precio',
          variant: RamBadgeVariant.danger,
          icon: LucideIcons.triangleAlert,
        ),
      if (it.cruceDeDia) const RamBadge(label: 'Llega al día siguiente'),
    ];

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (badges.isNotEmpty) ...[
          Wrap(spacing: 6, runSpacing: 6, children: badges),
          const SizedBox(height: 8),
        ],
        Text(
          '$stops · Vuelo ${it.numeroVuelo}'
          '${operador.isNotEmpty ? ' · $operador' : ''}'
          ' · Tarifa desde ${fareFamilyLabel(it.familiaDesde)}',
        ),
      ],
    );

    final Widget stub = soldOut
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Agotado', style: text.titleMedium),
              const SizedBox(height: 4),
              Text(
                passengerCount > 1
                    ? 'Sin asientos para $passengerCount pasajeros en este vuelo.'
                    : 'Sin asientos disponibles en este vuelo.',
                style: text.bodySmall,
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Por adulto, desde', style: text.bodySmall),
              Text(
                perAdult,
                style: numStyle(
                  ramStyle(RamType.title, 32, t.ink, weight: 600),
                ),
              ),
              if (multiple) ...[
                const SizedBox(height: 4),
                if (totalMinor != null)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: Money(totalMinor, currency: currency).format(),
                          style: numStyle(ramStyle(14, 20, t.ink, weight: 700)),
                        ),
                        TextSpan(
                          text: ' en total para ${describePassengers(group)}',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    'El total de tu grupo se calcula al elegir la tarifa.',
                    style: text.bodySmall,
                  ),
              ],
              const SizedBox(height: 4),
              Text('Impuestos incluidos', style: text.bodySmall),
              const SizedBox(height: 12),
              Semantics(
                label: 'Elegir vuelo ${it.numeroVuelo}, $departure',
                excludeSemantics: true,
                button: true,
                child: RamButton(
                  label: 'Elegir',
                  expand: true,
                  onPressed: onSelect,
                ),
              ),
            ],
          );

    return Opacity(
      opacity: soldOut ? 0.7 : 1,
      child: BoardingPass(
        semanticLabel:
            'Vuelo ${it.numeroVuelo} de ${it.origen.ciudad} a ${it.destino.ciudad}',
        origin: BoardingPassEndpoint(
          code: it.origen.iata,
          city: it.origen.ciudad,
          time: departure,
          date: formatShortDay(it.salida),
        ),
        destination: BoardingPassEndpoint(
          code: it.destino.iata,
          city: it.destino.ciudad,
          time: arrival,
        ),
        duration: formatDuration(it.duracionMinutos),
        details: details,
        stub: stub,
      ),
    );
  }
}
