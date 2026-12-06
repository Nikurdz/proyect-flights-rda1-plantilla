import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/core/widgets/skeleton.dart';
import 'package:ram_alliance_app/features/checkout/application/checkout_providers.dart';
import 'package:ram_alliance_app/features/checkout/domain/seats.dart';
import 'package:ram_alliance_app/features/checkout/presentation/seat_map.dart';

/// Cada cuánto se refresca el mapa de asientos mientras la app está a la vista.
const seatMapRefresh = Duration(seconds: 5);

/// Un pasajero que ocupa asiento.
class SeatPassenger {
  const SeatPassenger({required this.id, required this.label});

  final String id;

  /// Lo que ve la persona: su nombre cuando lo escribió, si no «Pasajero 1».
  final String label;
}

/// Elección opcional de asientos, un tramo cada vez. Las elecciones viven en
/// el padre para viajar con los pasajeros.
class SeatSelector extends StatefulWidget {
  const SeatSelector({
    required this.oferta,
    required this.passengers,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final OfertaView oferta;

  /// Solo quienes ocupan asiento (los bebés en brazos quedan fuera).
  final List<SeatPassenger> passengers;
  final SeatSelections value;
  final ValueChanged<SeatSelections> onChanged;

  @override
  State<SeatSelector> createState() => _SeatSelectorState();
}

class _SeatSelectorState extends State<SeatSelector> {
  var _leg = 0;

  @override
  Widget build(BuildContext context) {
    final legs = widget.oferta.trayectos;
    if (legs.isEmpty || widget.passengers.isEmpty) {
      return const SizedBox.shrink();
    }
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final index = _leg < legs.length ? _leg : 0;

    return RamCard(
      child: Semantics(
        container: true,
        label: 'Elige tus asientos',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.goldSoft,
                    borderRadius: BorderRadius.circular(RamRadius.lg),
                  ),
                  child: SizedBox.square(
                    dimension: 36,
                    child: Icon(
                      LucideIcons.armchair,
                      size: 20,
                      color: t.goldText,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Elige tus asientos ',
                              style: text.titleLarge,
                            ),
                            TextSpan(
                              text: '(opcional)',
                              style: text.bodyMedium?.copyWith(color: t.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Sin costo adicional. Si no eliges, te asignamos uno en '
                        'el check-in. El asiento queda confirmado al pagar.',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            if (legs.length > 1) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < legs.length; i++)
                    ChoiceChip(
                      label: Text(
                        '${i == 0 ? 'Ida' : 'Vuelta'}: ${legs[i].origen} a ${legs[i].destino}',
                      ),
                      selected: i == index,
                      onSelected: (_) => setState(() => _leg = i),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            _LegSeats(
              key: ValueKey(legs[index].itinerarioId),
              oferta: widget.oferta,
              leg: legs[index],
              passengers: widget.passengers,
              value: widget.value,
              onChanged: widget.onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _LegSeats extends ConsumerStatefulWidget {
  const _LegSeats({
    required this.oferta,
    required this.leg,
    required this.passengers,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final OfertaView oferta;
  final TrayectoOferta leg;
  final List<SeatPassenger> passengers;
  final SeatSelections value;
  final ValueChanged<SeatSelections> onChanged;

  @override
  ConsumerState<_LegSeats> createState() => _LegSeatsState();
}

class _LegSeatsState extends ConsumerState<_LegSeats> {
  String? _activeId;
  Timer? _timer;

  /// Aviso de asientos que dejaron de estar disponibles; se cierra a mano o al
  /// elegir de nuevo.
  String? _notice;

  late final ({String ofertaId, String trayectoId}) _args = (
    ofertaId: widget.oferta.ofertaId,
    trayectoId: widget.leg.itinerarioId,
  );

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(seatMapRefresh, (_) {
      // No se refresca con la app en segundo plano.
      final state = SchedulerBinding.instance.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) {
        ref.invalidate(mapaAsientosProvider(_args));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onMap(MapaAsientos map) {
    final out = dropUnavailable(widget.value, widget.leg.itinerarioId, map);
    if (out.removed.isEmpty) return;
    widget.onChanged(out.selections);
    setState(() => _notice = unavailableSeatsNotice(out.removed));
  }

  String get _active {
    final ids = widget.passengers.map((p) => p.id);
    return ids.contains(_activeId) ? _activeId! : widget.passengers.first.id;
  }

  void _select(String seat) {
    final legId = widget.leg.itinerarioId;
    final next = toggleSeat(widget.value, _active, legId, seat);
    if (identical(next, widget.value)) return;
    _notice = null;
    widget.onChanged(next);
    // Tras elegir (no tras quitar) se pasa a quien aún no tiene asiento.
    if (next[_active]?[legId] == seat) {
      setState(() {
        _activeId = nextWithoutSeat(
          next,
          [for (final p in widget.passengers) p.id],
          legId,
          _active,
        );
      });
    }
  }

  void _clear(String passengerId) {
    final legId = widget.leg.itinerarioId;
    final seat = widget.value[passengerId]?[legId];
    if (seat != null) {
      widget.onChanged(toggleSeat(widget.value, passengerId, legId, seat));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final leg = widget.leg;
    final args = _args;
    ref.listen(mapaAsientosProvider(args), (_, next) {
      // Solo un mapa nuevo ya cargado; el aviso de «recargando» no cuenta.
      if (next is AsyncData<MapaAsientos>) _onMap(next.value);
    });
    final mapa = ref.watch(mapaAsientosProvider(args));
    final current = mapa.value;
    final active = _active;

    final picks = <String, SeatPick>{};
    for (var i = 0; i < widget.passengers.length; i++) {
      final p = widget.passengers[i];
      final seat = widget.value[p.id]?[leg.itinerarioId];
      if (seat != null) {
        picks[seat] = SeatPick(tag: '${i + 1}', mine: p.id == active);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Vuelo ', style: text.bodySmall),
              TextSpan(
                text: leg.numeroVuelo,
                style: numStyle(
                  text.bodySmall!.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextSpan(
                text: ', de ${leg.origen} a ${leg.destino}',
                style: text.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          container: true,
          label: 'Pasajero que elige asiento',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < widget.passengers.length; i++)
                _PassengerChip(
                  number: i + 1,
                  passenger: widget.passengers[i],
                  seat:
                      widget.value[widget.passengers[i].id]?[leg.itinerarioId],
                  active: widget.passengers[i].id == active,
                  onTap: () =>
                      setState(() => _activeId = widget.passengers[i].id),
                  onClear: () => _clear(widget.passengers[i].id),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_notice != null) ...[
          _SeatNotice(
            message: _notice!,
            onClose: () => setState(() => _notice = null),
          ),
          const SizedBox(height: 12),
        ],
        // Se pinta el último mapa bueno: un refresco que falla no lo reemplaza
        // por el error; este solo sale si aún no hay mapa.
        if (current != null)
          Column(
            children: [
              // Sin desplazamiento propio: un mapa con su scroll atrapaba la
              // rueda del ratón y el dedo sobre él. Crece a su alto natural y
              // el scroll es siempre el de la página.
              SeatMap(filas: current.filas, picks: picks, onSelect: _select),
              const SizedBox(height: 16),
              const SeatLegend(),
            ],
          )
        else
          mapa.when(
            loading: () => const LoadingBlock(
              label: 'Cargando el mapa de asientos',
              child: Center(
                child: Skeleton(width: 280, height: 260, radius: 16),
              ),
            ),
            error: (e, _) => ProblemAlert(
              error: e,
              title: 'No pudimos cargar el mapa de asientos',
              onRetry: () => ref.invalidate(mapaAsientosProvider(args)),
            ),
            data: (_) => const SizedBox.shrink(),
          ),
      ],
    );
  }
}

/// Aviso informativo (no es un error): un asiento elegido se ocupó.
class _SeatNotice extends StatelessWidget {
  const _SeatNotice({required this.message, required this.onClose});

  final String message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.warningSoft,
          borderRadius: BorderRadius.circular(RamRadius.lg),
          border: Border.all(color: t.warning.withValues(alpha: 0.3)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Icon(
                  LucideIcons.triangleAlert,
                  size: 16,
                  color: t.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(message, style: text.bodySmall),
                ),
              ),
              Semantics(
                button: true,
                label: 'Cerrar aviso',
                child: InkWell(
                  onTap: onClose,
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(LucideIcons.x, size: 16, color: t.muted),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PassengerChip extends StatelessWidget {
  const _PassengerChip({
    required this.number,
    required this.passenger,
    required this.seat,
    required this.active,
    required this.onTap,
    required this.onClear,
  });

  final int number;
  final SeatPassenger passenger;
  final String? seat;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: active ? t.goldSoft : t.surface,
        borderRadius: BorderRadius.circular(RamRadius.lg),
        border: Border.all(color: active ? t.goldText : t.lineStrong),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            selected: active,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(RamRadius.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: t.ink,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox.square(
                          dimension: 20,
                          child: Center(
                            child: Text(
                              '$number',
                              style: ramStyle(12, 14, t.onInk, weight: 600),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: Text(
                          passenger.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ramStyle(14, 20, t.ink, weight: 500),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        seat ?? 'sin asiento',
                        style: numStyle(
                          ramStyle(
                            12,
                            16,
                            seat != null ? t.goldText : t.muted,
                            weight: seat != null ? 600 : 400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (seat != null)
            Semantics(
              button: true,
              label: 'Quitar el asiento de ${passenger.label}',
              child: InkWell(
                onTap: onClear,
                child: SizedBox(
                  width: 40,
                  height: 44,
                  child: Icon(LucideIcons.x, size: 16, color: t.muted),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
