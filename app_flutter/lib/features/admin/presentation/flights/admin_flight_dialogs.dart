import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_datetime_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/core/widgets/ram_suggest_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/features/admin/application/admin_providers.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_errors.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_models.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_validation.dart';
import 'package:ram_alliance_app/features/admin/domain/flight_estimates.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_dialogs.dart';
import 'package:ram_alliance_app/features/search/presentation/airport_picker.dart';

/// Aerolíneas del seed: respaldo cuando todavía no hay vuelos de esa aerolínea
/// cargados. Código de 2 caracteres -> nombre.
const seedCarriers = <String, String>{
  'LA': 'LATAM Airlines',
  'AV': 'Avianca',
  'CM': 'Copa Airlines',
  'G3': 'Gol Linhas Aéreas',
  'AR': 'Aerolíneas Argentinas',
  'UX': 'Air Europa',
};

final _iata = RegExp(r'^[A-Z]{3}$');

/// Refresca lo que cambia al tocar un vuelo.
void refreshFlights(WidgetRef ref) {
  ref
    ..invalidate(adminFlightsProvider)
    ..invalidate(adminAsientosVueloProvider)
    ..invalidate(adminDashboardProvider);
}

/// «Sugerido: … · Usar»: solo rellena al pulsar «Usar», nunca por su cuenta.
class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({
    required this.text,
    required this.onUse,
    required this.semanticsLabel,
  });

  final String text;
  final VoidCallback onUse;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.ink.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: t.line),
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              left: 12,
              top: 2,
              bottom: 2,
              right: 2,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(text, style: ramStyle(RamType.small, 20, t.ink)),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: semanticsLabel,
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onUse,
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: 40,
                        minWidth: 48,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: t.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: t.lineStrong),
                      ),
                      child: Text(
                        'Usar',
                        style: ramStyle(RamType.small, 20, t.ink, weight: 600),
                      ),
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

class _Warning extends StatelessWidget {
  const _Warning(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                LucideIcons.triangleAlert,
                size: 16,
                color: t.warning,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Alta de un vuelo, con sugerencias de aerolínea, duración y tarifa a partir
/// de los vuelos ya cargados de la ruta y de la distancia.
class CreateFlightDialog extends ConsumerStatefulWidget {
  const CreateFlightDialog({required this.onDone, super.key});

  final ValueChanged<String> onDone;

  @override
  ConsumerState<CreateFlightDialog> createState() => _CreateFlightDialogState();
}

class _CreateFlightDialogState extends ConsumerState<CreateFlightDialog> {
  final _code = TextEditingController();
  final _airline = TextEditingController();
  final _duration = TextEditingController();
  final _price = TextEditingController();
  final _capacity = TextEditingController(text: '180');
  var _origin = '';
  var _destination = '';
  var _salida = '';
  var _submitted = false;
  var _busy = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_code, _airline, _duration, _price, _capacity]) {
      c.addListener(_changed);
    }
  }

  @override
  void dispose() {
    for (final c in [_code, _airline, _duration, _price, _capacity]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {});

  NewFlightDraft get _draft => NewFlightDraft(
    codigoVuelo: _code.text,
    aerolinea: _airline.text,
    origen: _origin,
    destino: _destination,
    salida: _salida,
    duracionMinutos: _duration.text,
    precioBaseUsd: _price.text,
    capacidad: _capacity.text,
  );

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (validateNewFlight(_draft).isNotEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final vuelo = await ref.read(adminRepositoryProvider).crearVuelo(_draft);
      refreshFlights(ref);
      widget.onDone('Vuelo ${vuelo.codigoVuelo} creado.');
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final errors = _submitted ? validateNewFlight(_draft) : <String, String>{};
    final origin = _origin.trim().toUpperCase();
    final destination = _destination.trim().toUpperCase();
    final routeReady =
        _iata.hasMatch(origin) &&
        _iata.hasMatch(destination) &&
        origin != destination;

    // De los vuelos cargados salen las aerolíneas conocidas y los de la misma
    // ruta.
    final all = ref.watch(adminVuelosDeRutaProvider('')).value ?? const [];
    final routeList = routeReady
        ? (ref.watch(adminVuelosDeRutaProvider('$origin-$destination')).value ??
              const <AdminVuelo>[])
        : const <AdminVuelo>[];
    final carriers = <String, String>{
      ...seedCarriers,
      for (final f in all)
        if (f.codigoVuelo.length >= 2)
          f.codigoVuelo.substring(0, 2).toUpperCase(): f.aerolinea,
    };
    final airlineNames = carriers.values.toSet();
    final typed = normalizeText(_airline.text);
    final code = _code.text.trim().toUpperCase();
    final prefix = code.length >= 2 ? code.substring(0, 2) : '';
    final owner = prefix.length == 2 ? carriers[prefix] : null;
    final known = airlineNames.any((n) => normalizeText(n) == typed);
    String? airlineWarning;
    if (owner != null && typed.length >= 2 && normalizeText(owner) != typed) {
      airlineWarning =
          'El código $prefix ya pertenece a $owner; se conservará ese nombre.';
    } else if (owner == null && typed.length >= 2 && !known) {
      airlineWarning = 'No existe; se creará una nueva.';
    }

    final route = [
      for (final f in routeList)
        RouteFlight(
          origen: f.origen,
          destino: f.destino,
          duracionMinutos: f.duracionMinutos,
          precioBaseUsd: f.precioBaseUsd,
        ),
    ];
    final durationHint = routeReady
        ? suggestDuration(origin, destination, route)
        : null;
    final priceHint = routeReady
        ? suggestPrice(origin, destination, route)
        : null;

    return AdminDialogFrame(
      title: 'Nuevo vuelo',
      description: 'La hora de salida se ingresa en hora de Ecuador (UTC-5).',
      maxWidth: 680,
      actions: [
        RamButton(
          label: 'Cancelar',
          variant: RamButtonVariant.secondary,
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
        ),
        RamButton(label: 'Crear vuelo', loading: _busy, onPressed: _submit),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            ProblemAlert(
              error: _error!,
              message: adminErrorMessage(_error, AdminContext.crearVuelo),
            ),
            const SizedBox(height: 16),
          ],
          FormRow(
            breakpoint: 520,
            children: [
              RamTextField(
                fieldKey: const ValueKey('flight-code'),
                label: 'Código de vuelo',
                hint: 'LA900',
                maxLength: 6,
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                errorText: errors['codigoVuelo'],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RamSuggestField(
                    fieldKey: const ValueKey('flight-airline'),
                    label: 'Aerolínea',
                    hint: 'LATAM Airlines',
                    controller: _airline,
                    suggestions: [for (final n in airlineNames) Suggestion(n)],
                    errorText: errors['aerolinea'],
                  ),
                  if (airlineWarning != null && errors['aerolinea'] == null)
                    _Warning(airlineWarning),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          FormRow(
            breakpoint: 520,
            children: [
              AirportPicker(
                label: 'Origen',
                placeholder: 'Ciudad o código, ej. UIO',
                value: _origin,
                icon: LucideIcons.planeTakeoff,
                error: errors['origen'],
                onChanged: (v) => setState(() => _origin = v),
              ),
              AirportPicker(
                label: 'Destino',
                placeholder: 'Ciudad o código, ej. GYE',
                value: _destination,
                icon: LucideIcons.planeLanding,
                error: errors['destino'],
                onChanged: (v) => setState(() => _destination = v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          RamDateTimeField(
            keyName: 'flight-salida',
            label: 'Salida (hora de Ecuador)',
            helper: 'Fecha como DD/MM/AAAA y hora de 24 horas, HH:MM.',
            errorText: errors['salida'],
            onChanged: (v) => setState(() => _salida = v),
          ),
          const SizedBox(height: 16),
          FormRow(
            breakpoint: 520,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RamTextField(
                    fieldKey: const ValueKey('flight-duration'),
                    label: 'Duración (minutos)',
                    controller: _duration,
                    keyboardType: TextInputType.number,
                    errorText: errors['duracionMinutos'],
                  ),
                  if (durationHint != null && _duration.text.isEmpty)
                    _SuggestionChip(
                      text:
                          'Sugerido: ${formatDuration(durationHint.minutes)} '
                          '(${durationHint.source == SuggestionSource.ruta ? 'según vuelos de esta ruta' : 'según la distancia'})',
                      semanticsLabel:
                          'Usar la duración sugerida de ${durationHint.minutes} minutos',
                      onUse: () => _duration.text = '${durationHint.minutes}',
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RamTextField(
                    fieldKey: const ValueKey('flight-price'),
                    label: 'Tarifa base (USD)',
                    hint: '120.00',
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    errorText: errors['precioBaseUsd'],
                  ),
                  if (priceHint != null && _price.text.isEmpty)
                    _SuggestionChip(
                      text:
                          'Sugerido: ${priceHint.amount.toStringAsFixed(2)} USD'
                          '${priceHint.hasRange ? ' (rango ${priceHint.min!.toStringAsFixed(0)}–${priceHint.max!.toStringAsFixed(0)})' : ' (según la distancia)'}',
                      semanticsLabel:
                          'Usar la tarifa sugerida de ${priceHint.amount.toStringAsFixed(2)} dólares',
                      onUse: () =>
                          _price.text = priceHint.amount.toStringAsFixed(2),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          RamTextField(
            fieldKey: const ValueKey('flight-capacity'),
            label: 'Capacidad',
            helper: 'De 1 a 400; por defecto 180.',
            controller: _capacity,
            keyboardType: TextInputType.number,
            errorText: errors['capacidad'],
          ),
        ],
      ),
    );
  }
}

/// Edita aerolínea, tarifa, duración y capacidad de un vuelo.
class EditFlightDialog extends ConsumerStatefulWidget {
  const EditFlightDialog({
    required this.flight,
    required this.onDone,
    super.key,
  });

  final AdminVuelo flight;
  final ValueChanged<String> onDone;

  @override
  ConsumerState<EditFlightDialog> createState() => _EditFlightDialogState();
}

class _EditFlightDialogState extends ConsumerState<EditFlightDialog> {
  late final _airline = TextEditingController(text: widget.flight.aerolinea);
  late final _price = TextEditingController(
    text: widget.flight.precioBaseUsd.toStringAsFixed(2),
  );
  late final _duration = TextEditingController(
    text: '${widget.flight.duracionMinutos}',
  );
  late final _capacity = TextEditingController(
    text: '${widget.flight.capacidadTotal}',
  );
  var _submitted = false;
  var _busy = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_airline, _price, _duration, _capacity]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_airline, _price, _duration, _capacity]) {
      c.dispose();
    }
    super.dispose();
  }

  EditFlightDraft get _draft => EditFlightDraft(
    aerolinea: _airline.text,
    precioBaseUsd: _price.text,
    duracionMinutos: _duration.text,
    capacidadTotal: _capacity.text,
  );

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (validateEditFlight(_draft).isNotEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(adminRepositoryProvider)
          .editarVuelo(widget.flight.vueloId, _draft);
      refreshFlights(ref);
      widget.onDone('Vuelo ${widget.flight.codigoVuelo} actualizado.');
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final errors = _submitted ? validateEditFlight(_draft) : <String, String>{};
    final f = widget.flight;
    return AdminDialogFrame(
      title: 'Editar vuelo ${f.codigoVuelo}',
      description:
          '${f.origen} → ${f.destino} · ${f.asientosReservados} asiento(s) '
          'reservado(s)',
      maxWidth: 640,
      actions: [
        RamButton(
          label: 'Cancelar',
          variant: RamButtonVariant.secondary,
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
        ),
        RamButton(label: 'Guardar cambios', loading: _busy, onPressed: _submit),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            ProblemAlert(
              error: _error!,
              message: adminErrorMessage(_error, AdminContext.editarVuelo),
            ),
            const SizedBox(height: 16),
          ],
          FormRow(
            breakpoint: 520,
            children: [
              RamTextField(
                fieldKey: const ValueKey('edit-airline'),
                label: 'Aerolínea',
                controller: _airline,
                errorText: errors['aerolinea'],
              ),
              RamTextField(
                fieldKey: const ValueKey('edit-price'),
                label: 'Tarifa base (USD)',
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                errorText: errors['precioBaseUsd'],
              ),
            ],
          ),
          const SizedBox(height: 16),
          FormRow(
            breakpoint: 520,
            children: [
              RamTextField(
                fieldKey: const ValueKey('edit-duration'),
                label: 'Duración (minutos)',
                controller: _duration,
                keyboardType: TextInputType.number,
                errorText: errors['duracionMinutos'],
              ),
              RamTextField(
                fieldKey: const ValueKey('edit-capacity'),
                label: 'Capacidad total',
                helper: 'No puede ser menor que los asientos vendidos.',
                controller: _capacity,
                keyboardType: TextInputType.number,
                errorText: errors['capacidadTotal'],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Reprograma la salida; antes de guardar pide confirmar el cambio.
class RescheduleFlightDialog extends ConsumerStatefulWidget {
  const RescheduleFlightDialog({
    required this.flight,
    required this.onDone,
    super.key,
  });

  final AdminVuelo flight;
  final ValueChanged<String> onDone;

  @override
  ConsumerState<RescheduleFlightDialog> createState() =>
      _RescheduleFlightDialogState();
}

class _RescheduleFlightDialogState
    extends ConsumerState<RescheduleFlightDialog> {
  final _reason = TextEditingController();
  late String _salida = isoToEcuadorLocal(widget.flight.salida);
  var _submitted = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    setState(() => _submitted = true);
    final errors = validateReschedule(
      nuevaSalida: _salida,
      motivo: _reason.text,
    );
    if (errors.isNotEmpty) return;
    final f = widget.flight;
    late final AccionVuelo result;
    final done = await showAdminConfirm(
      context,
      title: '¿Reprogramar el vuelo ${f.codigoVuelo}?',
      confirmLabel: 'Reprogramar vuelo',
      errorContext: AdminContext.reprogramarVuelo,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'La salida pasará de ${formatAdminDateTime(f.salida)} a '
            '${formatAdminDateTime(ecuadorLocalToIso(_salida))} (hora de '
            'Ecuador).',
          ),
          const SizedBox(height: 8),
          Text(
            '${f.asientosReservados > 0 ? 'Hay ${f.asientosReservados} asiento(s) reservado(s) en este vuelo: sus reservas confirmadas se moverán a la nueva hora.' : 'Las reservas confirmadas de este vuelo, si las hay, se moverán a la nueva hora.'} '
            'Avisaremos a los clientes y socios afectados.',
          ),
        ],
      ),
      onConfirm: () async {
        result = await ref
            .read(adminRepositoryProvider)
            .reprogramarVuelo(
              f.vueloId,
              nuevaSalida: _salida,
              motivo: _reason.text,
            );
      },
    );
    if (!done) return;
    refreshFlights(ref);
    widget.onDone(
      'Vuelo ${f.codigoVuelo} reprogramado. Reservas actualizadas: '
      '${result.reservasAfectadas}.',
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.flight;
    final errors = _submitted
        ? validateReschedule(nuevaSalida: _salida, motivo: _reason.text)
        : <String, String>{};
    return AdminDialogFrame(
      title: 'Reprogramar vuelo ${f.codigoVuelo}',
      description:
          'Salida actual: ${formatAdminDateTime(f.salida)} (hora de Ecuador). '
          'Antes de guardar te pediremos confirmar el cambio.',
      maxWidth: 560,
      actions: [
        RamButton(
          label: 'Cancelar',
          variant: RamButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        RamButton(label: 'Continuar', onPressed: _continue),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RamDateTimeField(
            keyName: 'reschedule-salida',
            label: 'Nueva salida (hora de Ecuador)',
            initialValue: _salida,
            errorText: errors['nuevaSalida'],
            onChanged: (v) => setState(() => _salida = v),
          ),
          const SizedBox(height: 16),
          RamTextField(
            label: 'Motivo (opcional)',
            maxLength: 300,
            controller: _reason,
            errorText: errors['motivo'],
          ),
        ],
      ),
    );
  }
}

/// Estado operativo de un vuelo (retraso, puerta, embarque…). El servidor valida
/// la transición.
class FlightStatusDialog extends ConsumerStatefulWidget {
  const FlightStatusDialog({
    required this.flight,
    required this.onDone,
    super.key,
  });

  final AdminVuelo flight;
  final ValueChanged<String> onDone;

  @override
  ConsumerState<FlightStatusDialog> createState() => _FlightStatusDialogState();
}

class _FlightStatusDialogState extends ConsumerState<FlightStatusDialog> {
  final _gate = TextEditingController();
  final _reason = TextEditingController();
  var _status = '';
  late String _estimated = isoToEcuadorLocal(widget.flight.salida);
  var _submitted = false;
  var _busy = false;
  Object? _error;

  @override
  void dispose() {
    _gate.dispose();
    _reason.dispose();
    super.dispose();
  }

  Map<String, String> get _errors => validateFlightStatus(
    status: _status,
    estimatedDepartureAt: _estimated,
    departureGate: _gate.text,
    reason: _reason.text,
  );

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_errors.isNotEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final f = widget.flight;
    try {
      final r = await ref
          .read(adminRepositoryProvider)
          .cambiarEstadoVuelo(
            f.vueloId,
            status: _status,
            estimatedDepartureAt: _estimated,
            departureGate: _gate.text,
            reason: _reason.text,
          );
      refreshFlights(ref);
      widget.onDone(
        'Vuelo ${f.codigoVuelo}: '
        '${flightStatusLabels[r.previousStatus] ?? r.previousStatus} → '
        '${flightStatusLabels[_status]}. Reservas afectadas: '
        '${r.affectedBookings}. El nuevo estado ya es visible para los '
        'clientes y socios.',
      );
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.flight;
    final errors = _submitted ? _errors : <String, String>{};
    final delayed = _status == 'DELAYED';
    return AdminDialogFrame(
      title: 'Estado del vuelo ${f.codigoVuelo}',
      description:
          '${f.origen} → ${f.destino} · salida programada '
          '${formatAdminDateTime(f.salida)}. Las horas se ingresan en hora de '
          'Ecuador.',
      maxWidth: 680,
      actions: [
        RamButton(
          label: 'Cancelar',
          variant: RamButtonVariant.secondary,
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
        ),
        RamButton(label: 'Guardar estado', loading: _busy, onPressed: _submit),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            ProblemAlert(
              error: _error!,
              message: adminErrorMessage(_error, AdminContext.estadoVuelo),
            ),
            const SizedBox(height: 16),
          ],
          RamDropdown<String>(
            label: 'Estado',
            value: _status,
            errorText: errors['status'],
            items: {
              '': 'Elige un estado',
              for (final s in flightStatuses) s: flightStatusLabels[s]!,
            },
            onChanged: (v) => setState(() => _status = v),
          ),
          const SizedBox(height: 16),
          RamDateTimeField(
            keyName: 'status-estimated',
            label: delayed
                ? 'Salida estimada (hora de Ecuador) · obligatoria'
                : 'Salida estimada (hora de Ecuador)',
            initialValue: _estimated,
            errorText: errors['estimatedDepartureAt'],
            onChanged: (v) => setState(() => _estimated = v),
          ),
          const SizedBox(height: 16),
          FormRow(
            breakpoint: 520,
            children: [
              RamTextField(
                label: 'Puerta de embarque',
                hint: 'B12',
                maxLength: 10,
                controller: _gate,
                errorText: errors['departureGate'],
              ),
              RamTextField(
                label: 'Motivo (opcional)',
                maxLength: 300,
                controller: _reason,
                errorText: errors['reason'],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// El cuerpo de la confirmación de cancelar un vuelo: el aviso y el motivo. El
/// controlador vive en su estado para soltarse solo cuando la hoja ya salió.
class _CancelFlightBody extends StatefulWidget {
  const _CancelFlightBody({required this.onReason});

  final ValueChanged<String> onReason;

  @override
  State<_CancelFlightBody> createState() => _CancelFlightBodyState();
}

class _CancelFlightBodyState extends State<_CancelFlightBody> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'El vuelo se cierra a la venta y sus reservas confirmadas se cancelan '
        'y reembolsan. Los clientes reciben aviso.',
      ),
      const SizedBox(height: 12),
      RamTextField(
        label: 'Motivo (opcional)',
        maxLength: 300,
        controller: _reason,
        onChanged: widget.onReason,
      ),
    ],
  );
}

/// Pide el motivo y cancela el vuelo: se cierra a la venta y sus reservas se
/// reembolsan.
Future<void> confirmCancelFlight(
  BuildContext context,
  WidgetRef ref,
  AdminVuelo flight,
  ValueChanged<String> onDone,
) async {
  var reason = '';
  late final AccionVuelo result;
  final done = await showAdminConfirm(
    context,
    title: 'Cancelar vuelo ${flight.codigoVuelo}',
    confirmLabel: 'Cancelar vuelo',
    destructive: true,
    errorContext: AdminContext.cancelarVuelo,
    body: _CancelFlightBody(onReason: (v) => reason = v),
    onConfirm: () async {
      result = await ref
          .read(adminRepositoryProvider)
          .cancelarVuelo(flight.vueloId, motivo: reason);
    },
  );
  if (!done) return;
  refreshFlights(ref);
  onDone(
    'Vuelo ${flight.codigoVuelo} cancelado. Reservas afectadas: '
    '${result.reservasAfectadas}.',
  );
}

/// Elimina un vuelo que nunca tuvo reservas. Si las tiene (409
/// `FLIGHT_IN_USE`) ofrece cancelarlo en su lugar.
Future<void> confirmDeleteFlight(
  BuildContext context,
  WidgetRef ref,
  AdminVuelo flight,
  ValueChanged<String> onDone,
) async {
  // Sin `dispose`: la hoja aún se anima al salir y sigue escuchándolo.
  final inUse = ValueNotifier<bool>(false);
  var switchToCancel = false;
  {
    final done = await showAdminConfirm(
      context,
      title: 'Eliminar vuelo ${flight.codigoVuelo}',
      confirmLabel: 'Eliminar vuelo',
      destructive: true,
      errorContext: AdminContext.eliminarVuelo,
      body: ValueListenableBuilder<bool>(
        valueListenable: inUse,
        builder: (ctx, value, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Se borra el vuelo y su cabina del sistema. Solo es posible si '
              'nunca tuvo reservas ni retenciones; si las tiene, usa '
              '«Cancelar vuelo».',
            ),
            if (value) ...[
              const SizedBox(height: 12),
              RamButton(
                label: 'Cancelar vuelo en su lugar',
                variant: RamButtonVariant.secondary,
                onPressed: () {
                  switchToCancel = true;
                  Navigator.of(ctx).pop(false);
                },
              ),
            ],
          ],
        ),
      ),
      onConfirm: () async {
        try {
          await ref.read(adminRepositoryProvider).eliminarVuelo(flight.vueloId);
        } on ProblemDetails catch (error) {
          if (error.code == 'FLIGHT_IN_USE') inUse.value = true;
          rethrow;
        }
      },
    );
    if (done) {
      refreshFlights(ref);
      onDone('Vuelo ${flight.codigoVuelo} eliminado.');
    }
  }
  if (switchToCancel && context.mounted) {
    await confirmCancelFlight(context, ref, flight, onDone);
  }
}
