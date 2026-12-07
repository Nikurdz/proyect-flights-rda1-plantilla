import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/catalog.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/day_math.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/util/uuid.dart';
import 'package:ram_alliance_app/core/widgets/brand_loader.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/page_header.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/skeleton.dart';
import 'package:ram_alliance_app/features/checkout/application/checkout_providers.dart';
import 'package:ram_alliance_app/features/checkout/data/offers_repository.dart';
import 'package:ram_alliance_app/features/fares/presentation/fare_comparison_dialog.dart';
import 'package:ram_alliance_app/features/results/presentation/date_navigator.dart';
import 'package:ram_alliance_app/features/results/presentation/empty_results.dart';
import 'package:ram_alliance_app/features/results/presentation/flight_card.dart';
import 'package:ram_alliance_app/features/results/presentation/sorting_bar.dart';
import 'package:ram_alliance_app/features/search/application/catalog_providers.dart';
import 'package:ram_alliance_app/features/search/domain/search_params.dart';

class _Chosen {
  const _Chosen(this.itinerario, this.familia);

  final Itinerario itinerario;
  final FamiliaTarifaria familia;
}

/// Resultados de la búsqueda (`ResultsPage.tsx`): vuelos del día con su precio
/// más bajo, navegación por días, orden y elección de tarifa. En ida y vuelta
/// se elige primero la ida y después la vuelta; al final se arma la oferta y
/// se pasa al checkout.
class ResultsPage extends ConsumerStatefulWidget {
  const ResultsPage({required this.query, super.key});

  /// Parámetros de la URL (`origin`, `destination`, `outbound`, …).
  final Map<String, String> query;

  @override
  ConsumerState<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends ConsumerState<ResultsPage> {
  var _activeLeg = 0;
  _Chosen? _selectedOutbound;
  var _creating = false;
  Object? _offerError;
  var _soldOutNotice = false;

  String? _outboundKey;
  String? _searchKey;

  late SearchParams _params = SearchParams.fromQuery(widget.query);

  @override
  void didUpdateWidget(ResultsPage old) {
    super.didUpdateWidget(old);
    _params = SearchParams.fromQuery(widget.query);
  }

  /// Lo que se elige solo vale para esta ruta, este día y este grupo; cualquier
  /// cambio de la búsqueda limpia el error de un intento anterior.
  void _syncKeys() {
    final outboundKey = _params.outboundKey;
    if (_outboundKey != outboundKey) {
      _outboundKey = outboundKey;
      _activeLeg = 0;
      _selectedOutbound = null;
    }
    final searchKey = '$outboundKey|${_params.inbound}';
    if (_searchKey != searchKey) {
      _searchKey = searchKey;
      _offerError = null;
      _soldOutNotice = false;
    }
  }

  void _go(Map<String, String> changes) {
    final next = {...widget.query, ...changes};
    context.go(Uri(path: '/resultados', queryParameters: next).toString());
  }

  Future<void> _selectFlight(Itinerario itinerario, bool isRoundTrip) async {
    final familia = await showFareComparison(
      context,
      itinerario: itinerario,
      passengers: _params.passengers,
    );
    if (familia == null || !mounted) return;
    if (isRoundTrip && _activeLeg == 0) {
      setState(() {
        _selectedOutbound = _Chosen(itinerario, familia);
        _activeLeg = 1;
      });
    } else {
      await _finalize([
        if (_selectedOutbound != null)
          SeleccionTrayecto(
            itinerarioId: _selectedOutbound!.itinerario.itinerarioId,
            familia: _selectedOutbound!.familia.codigo,
          ),
        SeleccionTrayecto(
          itinerarioId: itinerario.itinerarioId,
          familia: familia.codigo,
        ),
      ]);
    }
  }

  Future<void> _finalize(List<SeleccionTrayecto> selecciones) async {
    setState(() {
      _creating = true;
      _offerError = null;
    });
    // Crear la oferta puede tardar unos segundos (el servidor despierta): un
    // cargador a pantalla completa, porque la lista queda fuera de vista.
    final loader = showBrandLoader(context);
    try {
      // Comprar necesita sesión: la de un cliente o, si no hay, una de invitado.
      await ensureSession(ref);
      final oferta = await ref
          .read(offersRepositoryProvider)
          .armar(
            selecciones: selecciones,
            passengers: _params.passengers,
            idempotencyKey: generateUuid(),
          );
      loader.close();
      if (mounted) context.go('/checkout/${oferta.ofertaId}');
    } on Object catch (error) {
      loader.close();
      if (!mounted) return;
      if (error is ProblemDetails &&
          error.status == 409 &&
          error.code == 'SEAT_TAKEN') {
        // Alguien tomó el último asiento mientras se veía la lista.
        setState(() {
          _soldOutNotice = true;
          _selectedOutbound = null;
          _activeLeg = 0;
        });
        ref.invalidate(disponibilidadProvider(_params));
      } else {
        setState(() => _offerError = error);
      }
      setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncKeys();
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final params = _params;
    final async = ref.watch(disponibilidadProvider(params));
    final data = async.value;
    final trayectos = data?.trayectos ?? const <TrayectoDisponible>[];
    final isRoundTrip = params.isRoundTrip && trayectos.length > 1;
    final current = trayectos.isEmpty
        ? null
        : trayectos[_activeLeg < trayectos.length ? _activeLeg : 0];

    // Solo cuenta el tramo en pantalla: la API marca toda la búsqueda cuando
    // CUALQUIER tramo está vacío, y eso ocultaría los vuelos de ida que sí hay.
    final all = current?.itinerarios ?? const <Itinerario>[];
    final bookable = all.where((i) => !i.agotado).toList();
    final hasNoFlights = current != null && all.isEmpty;
    final allSoldOut = current != null && bookable.isEmpty && all.isNotEmpty;
    final bestIndex = lowestTotalIndex([
      for (final i in bookable) i.precioDesde?.monto,
    ]);
    final bestId = bestIndex >= 0 ? bookable[bestIndex].itinerarioId : null;
    final fastestIndex = uniqueMinIndex([
      for (final i in bookable) i.duracionMinutos,
    ]);
    final fastestId = fastestIndex >= 0
        ? bookable[fastestIndex].itinerarioId
        : null;
    final recommendedIndex = onlyFlaggedIndex([
      for (final i in bookable) i.distintivos.contains('RECOMENDADO'),
    ]);
    final recommendedId = recommendedIndex >= 0
        ? bookable[recommendedIndex].itinerarioId
        : null;

    final minValid = todayEcuador();
    final activeDate = _activeLeg == 0
        ? (params.outbound ?? current?.fecha ?? minValid)
        : (params.inbound ??
              current?.fecha ??
              addDaysToDate(params.outbound ?? minValid, 7));
    final minLegDate = _activeLeg == 0
        ? minValid
        : (params.outbound ?? minValid);
    final first = all.isEmpty ? null : all.first;
    final routeTitle =
        '${first?.origen.ciudad ?? current?.origen ?? params.origin ?? 'Tu origen'}'
        ' a '
        '${first?.destino.ciudad ?? current?.destino ?? params.destination ?? 'tu destino'}';
    final legName = params.isRoundTrip && _activeLeg == 1
        ? 'Vuelo de vuelta'
        : 'Vuelo de ida';

    void navigateDate(String newDate) {
      if (_activeLeg == 0) {
        final changes = {'outbound': newDate};
        final inbound = widget.query['inbound'];
        if (params.isRoundTrip &&
            inbound != null &&
            inbound.compareTo(newDate) < 0) {
          changes['inbound'] = addDaysToDate(newDate, 7);
        }
        _go(changes);
      } else {
        _go({'inbound': newDate});
      }
    }

    void modifySearch() =>
        context.go(Uri(path: '/', queryParameters: widget.query).toString());

    Widget legTab(
      int index,
      String label, {
      required bool enabled,
      bool done = false,
    }) {
      final active = _activeLeg == index;
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          enabled: enabled,
          child: InkWell(
            onTap: enabled ? () => setState(() => _activeLeg = index) : null,
            borderRadius: BorderRadius.circular(RamRadius.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: active ? t.ink : Colors.transparent,
                  borderRadius: BorderRadius.circular(RamRadius.lg),
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.plane,
                        size: 16,
                        color: active
                            ? t.onInk
                            : enabled
                            ? t.ink
                            : t.muted,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          label,
                          style: ramStyle(
                            14,
                            20,
                            active
                                ? t.onInk
                                : enabled
                                ? t.ink
                                : t.muted,
                            weight: 500,
                          ),
                        ),
                      ),
                      if (done) ...[
                        const SizedBox(width: 6),
                        Icon(
                          LucideIcons.circleCheck,
                          size: 16,
                          color: active ? t.onInk : t.success,
                          semanticLabel: 'Elegido',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final loading = async.isLoading || _creating;

    return ColoredBox(
      color: t.paper,
      child: ContentWidth(
        maxWidth: 1024,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                title: routeTitle,
                description:
                    '$legName · ${formatDay('${activeDate}T12:00:00Z')} · '
                    '${describePassengers(params.passengers)}. '
                    'Precios en dólares (USD).',
                actions: RamButton(
                  label: 'Modificar búsqueda',
                  icon: LucideIcons.calendarSearch,
                  variant: RamButtonVariant.secondary,
                  onPressed: modifySearch,
                ),
              ),
              if (isRoundTrip)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(RamRadius.xl),
                      border: Border.all(color: t.line),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Row(
                        children: [
                          legTab(
                            0,
                            '1. Vuelo de ida',
                            enabled: true,
                            done: _selectedOutbound != null,
                          ),
                          legTab(
                            1,
                            '2. Vuelo de vuelta',
                            enabled: _selectedOutbound != null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (_activeLeg == 1 && _selectedOutbound != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.successSoft,
                      borderRadius: BorderRadius.circular(RamRadius.xl),
                      border: Border.all(
                        color: t.success.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.circleCheck,
                            size: 20,
                            color: t.success,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Vuelo de ida elegido: ',
                                    style: text.labelLarge,
                                  ),
                                  TextSpan(
                                    text:
                                        '${_selectedOutbound!.itinerario.origen.ciudad} a '
                                        '${_selectedOutbound!.itinerario.destino.ciudad} '
                                        '(${_selectedOutbound!.itinerario.numeroVuelo}), tarifa '
                                        '${_selectedOutbound!.familia.displayName}',
                                    style: text.bodySmall?.copyWith(
                                      color: t.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => setState(() => _activeLeg = 0),
                            child: Text(
                              'Cambiar ida',
                              style: text.labelLarge?.copyWith(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              DateNavigator(
                currentDate: activeDate,
                minDate: minLegDate,
                lowestPrice: bookable.isEmpty
                    ? null
                    : bookable.first.precioDesde,
                alternatives:
                    current?.fechasAlternativas ?? const <FechaAlternativa>[],
                onSelectDate: navigateDate,
                label: params.isRoundTrip
                    ? (_activeLeg == 0
                          ? 'Cambia el día del vuelo de ida'
                          : 'Cambia el día del vuelo de vuelta')
                    : 'Cambia el día de tu vuelo',
              ),
              if (async.hasError)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: ProblemAlert(
                    error: async.error!,
                    onRetry: () =>
                        ref.invalidate(disponibilidadProvider(params)),
                  ),
                ),
              if (_soldOutNotice)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Semantics(
                    liveRegion: true,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: t.warningSoft,
                        borderRadius: BorderRadius.circular(RamRadius.xl),
                        border: Border.all(
                          color: t.warning.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              LucideIcons.triangleAlert,
                              size: 16,
                              color: t.warning,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Ese vuelo se quedó sin asientos. ',
                                      style: text.labelLarge,
                                    ),
                                    TextSpan(
                                      text: 'Elige otro vuelo o cambia las fechas.',
                                      style: text.bodySmall?.copyWith(
                                        color: t.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  setState(() => _soldOutNotice = false),
                              child: Text(
                                'Cerrar',
                                style: text.labelLarge?.copyWith(
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (_offerError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: ProblemAlert(error: _offerError!),
                ),
              if (loading)
                _LoadingList(creating: _creating)
              else if (async.hasError)
                const SizedBox.shrink()
              else if (hasNoFlights || allSoldOut)
                EmptyResults(
                  originLabel: current.origen ?? params.origin,
                  destinationLabel: current.destino ?? params.destination,
                  date: activeDate,
                  alternatives: current.fechasAlternativas,
                  canGoPrevious:
                      addDaysToDate(activeDate, -1).compareTo(minLegDate) >= 0,
                  onPreviousDay: () =>
                      navigateDate(addDaysToDate(activeDate, -1)),
                  onNextDay: () => navigateDate(addDaysToDate(activeDate, 1)),
                  onPickDate: navigateDate,
                  onModifySearch: modifySearch,
                )
              else if (current != null) ...[
                SortingBar(
                  current: params.sort,
                  total: bookable.length,
                  onChanged: (sort) => _go({'sort': sort.code}),
                ),
                for (final itinerario in all)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: FlightCard(
                      itinerario: itinerario,
                      passengerCount: params.passengers.seatsNeeded,
                      group: params.passengers,
                      bestValue: itinerario.itinerarioId == bestId,
                      fastest: itinerario.itinerarioId == fastestId,
                      recommended: itinerario.itinerarioId == recommendedId,
                      onSelect: () => _selectFlight(itinerario, isRoundTrip),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList({required this.creating});

  final bool creating;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final label = creating
        ? 'Preparando tu reserva. Estamos apartando tus asientos.'
        : 'Buscando vuelos…';
    return LoadingBlock(
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.line),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Skeleton(width: 72, height: 48),
                          Skeleton(width: 80, height: 16),
                          Skeleton(width: 72, height: 48),
                        ],
                      ),
                      SizedBox(height: 16),
                      Skeleton(width: 220, height: 16),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
