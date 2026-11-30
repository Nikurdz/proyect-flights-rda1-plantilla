import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_date_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_suggest_field.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/features/admin/application/admin_providers.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_models.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_validation.dart';
import 'package:ram_alliance_app/features/admin/presentation/flights/admin_flight_dialogs.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_dialogs.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_list.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_page.dart';
import 'package:ram_alliance_app/features/checkout/presentation/seat_map.dart';
import 'package:ram_alliance_app/features/search/presentation/airport_picker.dart';

enum _FlightAction { seats, edit, reschedule, status, cancel, delete }

/// Crear, editar, reprogramar, cancelar o eliminar vuelos, y ver su cabina
/// (`AdminFlightsPage.tsx`).
class AdminFlightsPage extends ConsumerStatefulWidget {
  const AdminFlightsPage({super.key});

  @override
  ConsumerState<AdminFlightsPage> createState() => _AdminFlightsPageState();
}

class _AdminFlightsPageState extends ConsumerState<AdminFlightsPage> {
  final _vuelo = TextEditingController();
  var _origen = '';
  var _destino = '';
  var _fecha = '';

  @override
  void dispose() {
    _vuelo.dispose();
    super.dispose();
  }

  void _done(String message) {
    if (mounted) showAdminToast(context, message);
  }

  void _apply() {
    ref.read(adminFlightsFiltersProvider.notifier).apply({
      if (_origen.isNotEmpty) 'origen': _origen,
      if (_destino.isNotEmpty) 'destino': _destino,
      if (_fecha.isNotEmpty) 'fecha': _fecha,
      if (_vuelo.text.trim().isNotEmpty) 'vuelo': _vuelo.text.trim(),
    });
  }

  void _clear() {
    setState(() {
      _origen = '';
      _destino = '';
      _fecha = '';
      _vuelo.clear();
    });
    ref.read(adminFlightsFiltersProvider.notifier).apply(const {});
  }

  Future<void> _run(_FlightAction action, AdminVuelo flight) async {
    switch (action) {
      case _FlightAction.seats:
        await showAdminDialog<void>(
          context,
          (_) => FlightSeatsDialog(flight: flight),
        );
      case _FlightAction.edit:
        await showAdminDialog<void>(
          context,
          (_) => EditFlightDialog(flight: flight, onDone: _done),
        );
      case _FlightAction.reschedule:
        await showAdminDialog<void>(
          context,
          (_) => RescheduleFlightDialog(flight: flight, onDone: _done),
        );
      case _FlightAction.status:
        await showAdminDialog<void>(
          context,
          (_) => FlightStatusDialog(flight: flight, onDone: _done),
        );
      case _FlightAction.cancel:
        await confirmCancelFlight(context, ref, flight, _done);
      case _FlightAction.delete:
        await confirmDeleteFlight(context, ref, flight, _done);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(adminFlightsFiltersProvider);
    final flights = ref.watch(adminFlightsProvider);
    final state = flights.value;
    final items = state?.items ?? const <AdminVuelo>[];
    final t = context.ram;
    final text = Theme.of(context).textTheme;

    return AdminPage(
      route: '/admin/vuelos',
      description:
          'Crea, edita, reprograma, cancela o elimina vuelos. Las horas se '
          'muestran y se ingresan en hora de Ecuador.',
      actions: RamButton(
        label: 'Nuevo vuelo',
        icon: LucideIcons.plus,
        variant: RamButtonVariant.accent,
        onPressed: () => showAdminDialog<void>(
          context,
          (_) => CreateFlightDialog(onDone: _done),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilterPanel(
            defaultOpen: true,
            activeCount: filters.length,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FormRow(
                  breakpoint: 560,
                  children: [
                    AirportPicker(
                      label: 'Origen',
                      placeholder: 'Ej. BOG',
                      value: _origen,
                      icon: LucideIcons.planeTakeoff,
                      onChanged: (v) => setState(() => _origen = v),
                    ),
                    AirportPicker(
                      label: 'Destino',
                      placeholder: 'Ej. SCL',
                      value: _destino,
                      icon: LucideIcons.planeLanding,
                      onChanged: (v) => setState(() => _destino = v),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FormRow(
                  breakpoint: 560,
                  children: [
                    RamDateField(
                      label: 'Fecha de salida',
                      value: _fecha,
                      onChanged: (v) => setState(() => _fecha = v),
                    ),
                    RamSuggestField(
                      fieldKey: const ValueKey('flights-vuelo'),
                      label: 'N.º de vuelo',
                      hint: 'Ej. LA800',
                      maxLength: 6,
                      controller: _vuelo,
                      textCapitalization: TextCapitalization.characters,
                      suggestions: uniqueSuggestions([
                        for (final f in items) f.codigoVuelo,
                      ]),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    RamButton(label: 'Filtrar', onPressed: _apply),
                    RamButton(
                      label: 'Limpiar',
                      variant: RamButtonVariant.secondary,
                      onPressed: _clear,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (flights.hasError && state == null)
            ProblemAlert(
              error: flights.error!,
              onRetry: () => ref.invalidate(adminFlightsProvider),
            )
          else if (state == null)
            const ListSkeleton(label: 'Cargando vuelos')
          else if (items.isEmpty)
            const EmptyState(
              icon: LucideIcons.plane,
              title: 'No hay vuelos con estos filtros',
              description: 'Cambia los filtros o crea un vuelo nuevo.',
            )
          else ...[
            AdminList<AdminVuelo>(
              label: 'Vuelos programados',
              minTableWidth: 960,
              columns: const [
                AdminColumn('Vuelo'),
                AdminColumn('Ruta'),
                AdminColumn('Salida (hora de Ecuador)', flex: 2),
                AdminColumn('Aerolínea', flex: 1.4),
                AdminColumn('Tarifa base', end: true),
                AdminColumn('Libres', end: true),
                AdminColumn('Asientos reservados', end: true),
                AdminColumn('Acciones', end: true),
              ],
              items: items,
              cells: (context, f) => [
                _FlightLink(
                  flight: f,
                  onOpen: () => _run(_FlightAction.seats, f),
                ),
                Text('${f.origen} → ${f.destino}', style: text.labelLarge),
                _Departure(flight: f),
                Text(f.aerolinea, style: text.bodySmall),
                MoneyText(amount: f.precioBaseUsd.toStringAsFixed(2)),
                _Free(flight: f),
                Text(
                  '${f.asientosReservados}',
                  style: numStyle(text.labelLarge!),
                ),
                _FlightMenu(flight: f, onSelected: (a) => _run(a, f)),
              ],
              card: (context, f) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _FlightLink(
                        flight: f,
                        onOpen: () => _run(_FlightAction.seats, f),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${f.origen} → ${f.destino}',
                          style: text.labelLarge,
                        ),
                      ),
                      _FlightMenu(flight: f, onSelected: (a) => _run(a, f)),
                    ],
                  ),
                  _Departure(flight: f),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      LabeledValue.text('Aerolínea', f.aerolinea),
                      LabeledValue(
                        label: 'Tarifa base',
                        value: MoneyText(
                          amount: f.precioBaseUsd.toStringAsFixed(2),
                        ),
                      ),
                      LabeledValue(
                        label: 'Libres',
                        value: _Free(flight: f),
                      ),
                      LabeledValue.text(
                        'Reservados',
                        '${f.asientosReservados}',
                        mono: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (state.moreError != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: ProblemAlert(
                  error: state.moreError!,
                  onRetry: () =>
                      ref.read(adminFlightsProvider.notifier).loadMore(),
                ),
              ),
            if (state.hasMore)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Center(
                  child: RamButton(
                    label: 'Cargar más',
                    variant: RamButtonVariant.secondary,
                    loading: state.loadingMore,
                    onPressed: () =>
                        ref.read(adminFlightsProvider.notifier).loadMore(),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Usa el código del vuelo para ver su mapa de asientos y cuáles '
                'están reservados.',
                style: text.bodySmall?.copyWith(color: t.muted),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FlightLink extends StatelessWidget {
  const _FlightLink({required this.flight, required this.onOpen});

  final AdminVuelo flight;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Ver asientos del vuelo ${flight.codigoVuelo}',
    excludeSemantics: true,
    child: TextButton(
      onPressed: onOpen,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(44, 44),
        alignment: Alignment.centerLeft,
      ),
      child: Text(
        flight.codigoVuelo,
        style: numStyle(
          ramStyle(RamType.small, 20, context.ram.ink, weight: 600),
        ).copyWith(decoration: TextDecoration.underline),
      ),
    ),
  );
}

class _Departure extends StatelessWidget {
  const _Departure({required this.flight});

  final AdminVuelo flight;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final estado = flight.estado;
    final show = estado != null && estado != 'SCHEDULED';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          formatAdminDateTime(flight.salida),
          style: numStyle(text.bodySmall!),
        ),
        if (show)
          Text(
            '${flightStatusLabels[estado] ?? estado}'
            '${flight.salidaEstimada != null ? ' · est. ${formatAdminDateTime(flight.salidaEstimada!)}' : ''}'
            '${flight.puertaSalida != null ? ' · puerta ${flight.puertaSalida}' : ''}',
            key: ValueKey('estado-${flight.vueloId}'),
            style: text.labelLarge,
          ),
      ],
    );
  }
}

class _Free extends StatelessWidget {
  const _Free({required this.flight});

  final AdminVuelo flight;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final low =
        flight.asientosDisponibles <=
        (flight.capacidadTotal * 0.1 > 5 ? flight.capacidadTotal * 0.1 : 5);
    return Semantics(
      label:
          '${low ? 'Pocos asientos libres: ' : ''}${flight.asientosDisponibles} '
          'de ${flight.capacidadTotal}',
      excludeSemantics: true,
      child: Text(
        '${flight.asientosDisponibles} / ${flight.capacidadTotal}',
        style: numStyle(
          ramStyle(RamType.small, 20, low ? t.danger : t.ink, weight: 600),
        ),
      ),
    );
  }
}

class _FlightMenu extends StatelessWidget {
  const _FlightMenu({required this.flight, required this.onSelected});

  final AdminVuelo flight;
  final ValueChanged<_FlightAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    PopupMenuItem<_FlightAction> item(
      _FlightAction a,
      String label, {
      bool danger = false,
    }) => PopupMenuItem(
      value: a,
      child: Text(
        label,
        style: ramStyle(RamType.small, 20, danger ? t.danger : t.ink),
      ),
    );
    return PopupMenuButton<_FlightAction>(
      tooltip: 'Acciones del vuelo ${flight.codigoVuelo}',
      icon: const Icon(LucideIcons.ellipsis),
      color: t.surface,
      onSelected: onSelected,
      itemBuilder: (_) => [
        item(_FlightAction.seats, 'Ver asientos'),
        item(_FlightAction.edit, 'Editar'),
        item(_FlightAction.reschedule, 'Reprogramar'),
        item(_FlightAction.status, 'Cambiar estado'),
        const PopupMenuDivider(),
        item(_FlightAction.cancel, 'Cancelar vuelo', danger: true),
        item(_FlightAction.delete, 'Eliminar', danger: true),
      ],
    );
  }
}

/// La cabina de un vuelo con sus asientos reservados; solo lectura.
class FlightSeatsDialog extends ConsumerWidget {
  const FlightSeatsDialog({required this.flight, super.key});

  final AdminVuelo flight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminAsientosVueloProvider(flight.vueloId));
    final data = async.value;
    final text = Theme.of(context).textTheme;
    final wide = context.screenSize != ScreenSize.compact;

    Widget body;
    if (async.hasError && data == null) {
      body = ProblemAlert(
        error: async.error!,
        onRetry: () =>
            ref.invalidate(adminAsientosVueloProvider(flight.vueloId)),
      );
    } else if (data == null) {
      body = const ListSkeleton(label: 'Cargando asientos');
    } else {
      final taken = {
        for (final r in data.reservados) r.asiento: 'reserva ${r.pnr}',
      };
      final map = ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 416),
        child: SingleChildScrollView(
          child: SeatMap(
            filas: data.filas,
            picks: const {},
            onSelect: (_) {},
            takenInfo: taken,
          ),
        ),
      );
      final reserved = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Reservados', style: text.titleSmall),
          const SizedBox(height: 8),
          if (data.reservados.isEmpty)
            Text('Ningún asiento reservado todavía.', style: text.bodySmall)
          else
            Table(
              columnWidths: const {
                0: FlexColumnWidth(0.8),
                1: FlexColumnWidth(1.2),
                2: FlexColumnWidth(2),
              },
              children: [
                TableRow(
                  children: [
                    for (final h in const ['Asiento', 'Reserva', 'Orden'])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(h, style: text.labelMedium),
                      ),
                  ],
                ),
                for (final r in data.reservados)
                  TableRow(
                    children: [
                      for (final (i, cell) in <String>[
                        r.asiento,
                        if (r.pnr.isEmpty) '—' else r.pnr,
                        r.numeroOrden ?? '—',
                      ].indexed)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            cell,
                            style: numStyle(
                              i == 0 ? text.labelLarge! : text.bodySmall!,
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
        ],
      );
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              style: text.bodySmall,
              children: [
                TextSpan(text: 'Salida ${formatAdminDateTime(data.salida)} · '),
                TextSpan(
                  text: '${data.reservados.length}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(
                  text:
                      ' asiento(s) reservados de ${data.capacidadTotal}. Quien '
                      'no eligió asiento no aparece aquí.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 340, child: map),
                const SizedBox(width: 20),
                Expanded(child: reserved),
              ],
            )
          else ...[
            map,
            const SizedBox(height: 16),
            reserved,
          ],
          const SizedBox(height: 16),
          const SeatLegend(),
        ],
      );
    }

    return AdminDialogFrame(
      title:
          'Asientos del vuelo ${flight.codigoVuelo} · ${flight.origen} → '
          '${flight.destino}',
      maxWidth: 820,
      actions: [
        RamButton(
          label: 'Cerrar',
          variant: RamButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: body,
    );
  }
}
