import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/day_math.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_date_field.dart';
import 'package:ram_alliance_app/features/search/domain/search_params.dart';
import 'package:ram_alliance_app/features/search/presentation/airport_picker.dart';
import 'package:ram_alliance_app/features/search/presentation/passenger_selector.dart';

/// Buscador de vuelos (`SearchBar.tsx`): tipo de viaje, origen, destino,
/// pasajeros y fechas. Valida y lleva a `/resultados?…`.
class SearchForm extends StatefulWidget {
  const SearchForm({
    this.query = const {},
    this.defaultOrigin,
    this.defaultDestination,
    this.focusSubmit = false,
    super.key,
  });

  /// Parámetros de la URL (al volver con «Modificar búsqueda»).
  final Map<String, String> query;

  /// Aeropuertos de partida cuando la URL no trae ninguno (atajos de la home).
  final String? defaultOrigin;
  final String? defaultDestination;

  /// Lleva el foco a «Buscar vuelos» al aparecer (tras elegir un atajo).
  final bool focusSubmit;

  @override
  State<SearchForm> createState() => _SearchFormState();
}

class _SearchFormState extends State<SearchForm> {
  late String _trip;
  late String _origin;
  late String _destination;
  late String _outbound;
  late String _inbound;
  late PassengerCounts _passengers;
  final _submitFocus = FocusNode();

  String? _originError;
  String? _destinationError;
  String? _dateError;

  late final String _today = todayEcuador();

  @override
  void initState() {
    super.initState();
    final q = widget.query;
    final defaultDeparture = addDaysToDate(_today, 1);
    _trip = q['trip'] == 'OW' ? 'OW' : 'RT';
    _origin = q['origin'] ?? widget.defaultOrigin ?? '';
    _destination = q['destination'] ?? widget.defaultDestination ?? '';
    _outbound = _nonEmpty(q['outbound']) ?? defaultDeparture;
    _inbound = _nonEmpty(q['inbound']) ?? addDaysToDate(defaultDeparture, 7);
    int count(String k, int d) {
      final n = int.tryParse(q[k] ?? '');
      return n == null || n == 0 ? d : n;
    }

    _passengers = PassengerCounts(
      adt: count('adt', 1),
      yth: count('yth', 0),
      chd: count('chd', 0),
      inf: count('inf', 0),
    );
    if (widget.focusSubmit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _submitFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _submitFocus.dispose();
    super.dispose();
  }

  String? _nonEmpty(String? v) => v == null || v.isEmpty ? null : v;

  void _swap() => setState(() {
    final temp = _origin;
    _origin = _destination;
    _destination = temp;
    _originError = null;
  });

  void _search() {
    final roundTrip = _trip == 'RT';
    String? originError;
    String? destinationError;
    String? dateError;
    // Ida y vuelta necesita los dos aeropuertos; solo ida puede explorar.
    if (roundTrip && _origin.isEmpty) originError = 'Elige desde dónde sales.';
    if (roundTrip && _destination.isEmpty) {
      destinationError = 'Elige a dónde viajas.';
    }
    if (_origin.isNotEmpty && _origin == _destination) {
      destinationError = 'El destino debe ser distinto de la ciudad de salida.';
    }
    if (_outbound.isEmpty || _outbound.compareTo(_today) < 0) {
      dateError = 'Elige una fecha de ida desde hoy.';
    } else if (roundTrip &&
        (_inbound.isEmpty || _inbound.compareTo(_outbound) < 0)) {
      dateError = 'La vuelta no puede ser antes de la ida.';
    }
    setState(() {
      _originError = originError;
      _destinationError = destinationError;
      _dateError = dateError;
    });
    if (originError != null || destinationError != null || dateError != null) {
      return;
    }
    final query = <String, String>{
      if (_origin.isNotEmpty) 'origin': _origin,
      if (_destination.isNotEmpty) 'destination': _destination,
      'outbound': _outbound,
      if (roundTrip && _inbound.isNotEmpty) 'inbound': _inbound,
      'trip': _trip,
      'adt': '${_passengers.adt}',
      if (_passengers.yth > 0) 'yth': '${_passengers.yth}',
      if (_passengers.chd > 0) 'chd': '${_passengers.chd}',
      if (_passengers.inf > 0) 'inf': '${_passengers.inf}',
      'cabin': 'ECONOMY',
      'sort': widget.query['sort'] ?? 'RECOMENDADO',
    };
    context.go(Uri(path: '/resultados', queryParameters: query).toString());
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final roundTrip = _trip == 'RT';

    Widget tripOption(String value, String label) {
      final selected = _trip == value;
      return Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: () => setState(() => _trip = value),
          borderRadius: BorderRadius.circular(999),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: context.minTouch),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: selected ? t.ink : t.ink.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    style: ramStyle(
                      14,
                      20,
                      selected ? t.onInk : t.ink,
                      weight: 500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final originPicker = AirportPicker(
      label: 'Origen',
      placeholder: 'Quito, Guayaquil…',
      icon: LucideIcons.planeTakeoff,
      value: _origin,
      error: _originError,
      onChanged: (v) => setState(() {
        _origin = v;
        _originError = null;
        _destinationError = null;
      }),
    );
    final destinationPicker = AirportPicker(
      label: 'Destino',
      placeholder: 'Loja, Galápagos, Bogotá…',
      icon: LucideIcons.planeLanding,
      value: _destination,
      error: _destinationError,
      onChanged: (v) => setState(() {
        _destination = v;
        _destinationError = null;
      }),
    );
    final swap = Semantics(
      button: true,
      label: 'Invertir origen y destino',
      child: Tooltip(
        message: 'Invertir origen y destino',
        child: InkWell(
          onTap: _swap,
          customBorder: const CircleBorder(),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: t.lineStrong),
            ),
            child: SizedBox.square(
              dimension: context.minTouch,
              child: Icon(LucideIcons.arrowLeftRight, size: 16, color: t.muted),
            ),
          ),
        ),
      ),
    );
    final passengerField = PassengerSelector(
      counts: _passengers,
      onChanged: (c) => setState(() => _passengers = c),
    );
    final outboundField = RamDateField(
      label: 'Ida',
      value: _outbound,
      min: _today,
      errorText: _dateError != null && !roundTrip ? _dateError : null,
      fieldKey: const ValueKey('search-outbound'),
      onChanged: (v) => setState(() {
        _outbound = v;
        if (v.isNotEmpty && _inbound.isNotEmpty && v.compareTo(_inbound) > 0) {
          _inbound = v;
        }
      }),
    );
    final inboundField = RamDateField(
      label: 'Vuelta',
      value: _inbound,
      min: _outbound.isEmpty ? _today : _outbound,
      errorText: _dateError != null && roundTrip ? _dateError : null,
      fieldKey: const ValueKey('search-inbound'),
      onChanged: (v) => setState(() => _inbound = v),
    );
    final submit = RamButton(
      key: const ValueKey('search-submit'),
      label: 'Buscar vuelos',
      icon: LucideIcons.search,
      variant: RamButtonVariant.accent,
      expand: true,
      focusNode: _submitFocus,
      onPressed: _search,
    );

    return Semantics(
      container: true,
      label: 'Buscar vuelos',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
          boxShadow: t.shadowElevated,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Builder(
            builder: (context) {
              // La tarjeta ocupa el ancho de contenido menos márgenes y
              // relleno: se decide con el ancho de pantalla, sin LayoutBuilder.
              final wide = MediaQuery.sizeOf(context).width >= 900;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      tripOption('RT', 'Ida y vuelta'),
                      tripOption('OW', 'Solo ida'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (wide) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: originPicker),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 28, 10, 0),
                          child: swap,
                        ),
                        Expanded(flex: 4, child: destinationPicker),
                        const SizedBox(width: 12),
                        Expanded(flex: 3, child: passengerField),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: outboundField),
                        if (roundTrip) ...[
                          const SizedBox(width: 12),
                          Expanded(child: inboundField),
                        ],
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 26),
                            child: submit,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    originPicker,
                    const SizedBox(height: 12),
                    Align(alignment: Alignment.centerRight, child: swap),
                    const SizedBox(height: 12),
                    destinationPicker,
                    const SizedBox(height: 14),
                    passengerField,
                    const SizedBox(height: 14),
                    // En un teléfono estrecho cada fecha pide su propia línea:
                    // lado a lado el día queda cortado.
                    if (MediaQuery.sizeOf(context).width < 420) ...[
                      outboundField,
                      if (roundTrip) ...[
                        const SizedBox(height: 14),
                        inboundField,
                      ],
                    ] else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: outboundField),
                          if (roundTrip) ...[
                            const SizedBox(width: 12),
                            Expanded(child: inboundField),
                          ],
                        ],
                      ),
                    const SizedBox(height: 18),
                    submit,
                  ],
                  const SizedBox(height: 14),
                  Text(
                    'Todos los vuelos son directos y en clase económica. Los '
                    'precios incluyen impuestos y están en dólares (USD).',
                    style: text.bodySmall,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
