import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_badge.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/core/widgets/ram_date_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/features/checkout/application/checkout_providers.dart';
import 'package:ram_alliance_app/features/checkout/domain/checkout_logic.dart';
import 'package:ram_alliance_app/features/checkout/domain/passenger_draft.dart';
import 'package:ram_alliance_app/features/checkout/domain/passenger_rules.dart';
import 'package:ram_alliance_app/features/checkout/domain/passenger_validation.dart';
import 'package:ram_alliance_app/features/checkout/domain/seats.dart';
import 'package:ram_alliance_app/features/checkout/presentation/seat_selector.dart';
import 'package:ram_alliance_app/features/checkout/presentation/section_header.dart';
import 'package:ram_alliance_app/features/checkout/presentation/step_actions.dart';
import 'package:ram_alliance_app/features/search/application/catalog_providers.dart';

const _genders = {'M': 'Masculino', 'F': 'Femenino', 'X': 'Otro'};
const _documentTypes = {
  'NATIONAL_ID': 'Cédula de identidad',
  'PASSPORT': 'Pasaporte',
};

/// Paso 1: datos de cada pasajero, asientos opcionales y contacto.
/// Valida con las reglas de edad, cédula y documento antes de enviar.
class PassengerForm extends ConsumerStatefulWidget {
  const PassengerForm({
    required this.oferta,
    required this.onSuccess,
    super.key,
  });

  final OfertaView oferta;

  /// Recibe la oferta guardada y el primer pasajero, para que el paso
  /// siguiente reutilice sus datos.
  final void Function(OfertaView updated, Titular? titular) onSuccess;

  @override
  ConsumerState<PassengerForm> createState() => _PassengerFormState();
}

class _PaxControllers {
  final nombres = TextEditingController();
  final apellidos = TextEditingController();
  final docNumero = TextEditingController();
  final socio = TextEditingController();

  void dispose() {
    nombres.dispose();
    apellidos.dispose();
    docNumero.dispose();
    socio.dispose();
  }
}

class _PassengerFormState extends ConsumerState<PassengerForm> {
  late List<PassengerDraft> _pax;
  late List<_PaxControllers> _controllers;
  late List<GlobalKey> _cardKeys;
  final _correo = TextEditingController();
  final _telefono = TextEditingController();
  final GlobalKey _contactKey = GlobalKey();
  late SeatSelections _seats;

  var _submitted = false;
  var _submitting = false;
  Object? _submitError;
  var _profileApplied = false;

  @override
  void initState() {
    super.initState();
    final c = widget.oferta.pasajeros;
    _pax = defaultPassengers(
      adultos: c.adultos,
      jovenes: c.jovenes,
      ninos: c.ninos,
      infantes: c.infantes,
    );
    _controllers = [for (final _ in _pax) _PaxControllers()];
    _cardKeys = [for (final _ in _pax) GlobalKey()];
    _seats = selectionsFromRegistered(widget.oferta.pasajerosRegistrados);
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    _correo.dispose();
    _telefono.dispose();
    super.dispose();
  }

  void _update(int i, PassengerDraft Function(PassengerDraft) change) =>
      setState(() => _pax[i] = change(_pax[i]));

  /// Un cliente con sesión casi siempre es el primer viajero: se le ofrecen su
  /// nombre y su correo, sin pisar lo que ya escribió.
  void _applyProfile(PerfilBasico profile) {
    if (_profileApplied) return;
    _profileApplied = true;
    final first = _controllers.first;
    if (first.nombres.text.isEmpty) {
      first.nombres.text = profile.nombres;
      _pax[0] = _pax[0].copyWith(nombres: profile.nombres);
    }
    if (first.apellidos.text.isEmpty) {
      first.apellidos.text = profile.apellidos;
      _pax[0] = _pax[0].copyWith(apellidos: profile.apellidos);
    }
    if (first.socio.text.isEmpty && profile.numeroSocio.isNotEmpty) {
      first.socio.text = profile.numeroSocio;
      _pax[0] = _pax[0].copyWith(numeroSocio: profile.numeroSocio);
    }
    if (_correo.text.isEmpty) _correo.text = profile.correo;
  }

  PassengerRulesContext _rules(Map<String, String> countryOf) {
    final legs = widget.oferta.trayectos;
    return PassengerRulesContext(
      firstFlightDay: flightDay(legs.first.salida),
      lastFlightDay: flightDay(legs.last.salida),
      international: isInternationalTrip([
        for (final l in legs) (origen: l.origen, destino: l.destino),
      ], countryOf),
      today: todayEcuador(),
    );
  }

  Map<String, String> _validate(PassengerRulesContext rules) =>
      validatePassengerForm(
        rules,
        _pax,
        correo: _correo.text,
        telefono: _telefono.text,
      );

  Future<void> _submit(PassengerRulesContext rules) async {
    final errors = _validate(rules);
    setState(() {
      _submitted = true;
      _submitError = null;
    });
    if (errors.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (var i = 0; i < _pax.length; i++) {
          if (errors.keys.any((k) => k.startsWith('pasajeros.$i.'))) {
            _reveal(_cardKeys[i]);
            return;
          }
        }
        _reveal(_contactKey);
      });
      return;
    }
    setState(() => _submitting = true);
    try {
      final updated = await ref
          .read(offersRepositoryProvider)
          .registrarPasajeros(
            widget.oferta.ofertaId,
            pasajeros: _pax,
            asientos: {
              for (final p in _pax) p.id: ?toAsientosPayload(_seats, p.id),
            },
            correo: _correo.text.trim(),
            telefono: cleanPhone(_telefono.text),
          );
      final first = _pax.first;
      widget.onSuccess(
        updated,
        Titular(
          nombres: first.nombres,
          apellidos: first.apellidos,
          documentoTipo: first.docTipo,
          documentoNumero: first.docNumero,
        ),
      );
    } on Object catch (error) {
      if (mounted) setState(() => _submitError = error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _reveal(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 200),
        alignment: 0.05,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final countries = ref.watch(localidadesPorCodigoProvider);
    ref.listen(perfilBasicoProvider, (_, next) {
      final profile = next.value;
      if (profile != null) setState(() => _applyProfile(profile));
    });
    final initial = ref.read(perfilBasicoProvider).value;
    if (initial != null && !_profileApplied) _applyProfile(initial);

    final rules = _rules({
      for (final e in countries.entries) e.key: e.value.pais,
    });
    final errors = _submitted ? _validate(rules) : const <String, String>{};
    final adults = _pax.where((p) => p.tipo == PassengerType.adult).toList();
    final seatPassengers = <SeatPassenger>[];
    var order = 0;
    for (var i = 0; i < _pax.length; i++) {
      if (_pax[i].tipo == PassengerType.infant) continue;
      order++;
      final typed = '${_pax[i].nombres} ${_pax[i].apellidos}'.trim();
      seatPassengers.add(
        SeatPassenger(
          id: _pax[i].id,
          label: typed.isEmpty ? 'Pasajero $order' : typed,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_submitError != null) ...[
          ProblemAlert(error: _submitError!),
          const SizedBox(height: 24),
        ],
        for (var i = 0; i < _pax.length; i++) ...[
          KeyedSubtree(
            key: _cardKeys[i],
            child: _PassengerCard(
              index: i,
              draft: _pax[i],
              controllers: _controllers[i],
              rules: rules,
              adults: adults,
              errors: errors,
              onChange: (change) => _update(i, change),
            ),
          ),
          const SizedBox(height: 24),
        ],
        SeatSelector(
          oferta: widget.oferta,
          passengers: seatPassengers,
          value: _seats,
          onChanged: (next) => setState(() => _seats = next),
        ),
        const SizedBox(height: 24),
        KeyedSubtree(
          key: _contactKey,
          child: RamCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(
                  icon: LucideIcons.mail,
                  title: 'Datos de contacto',
                  subtitle: 'Aquí enviaremos tus boletos y el itinerario.',
                ),
                FormRow(
                  children: [
                    RamTextField(
                      label: 'Correo electrónico',
                      controller: _correo,
                      hint: 'nombre@correo.com',
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      prefixIcon: const Icon(LucideIcons.mail, size: 16),
                      errorText: errors[contactEmailKey],
                      fieldKey: const ValueKey('contacto-correo'),
                      onChanged: (_) => setState(() {}),
                    ),
                    RamTextField(
                      label: 'Teléfono',
                      controller: _telefono,
                      hint: '+593 99 123 4567',
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      helper: 'Con el código de tu país, por ejemplo +593.',
                      prefixIcon: const Icon(LucideIcons.phone, size: 16),
                      errorText: errors[contactPhoneKey],
                      fieldKey: const ValueKey('contacto-telefono'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        StepActions(
          submitLabel: 'Continuar a facturación',
          loadingLabel: 'Guardando datos…',
          loading: _submitting,
          onSubmit: () => _submit(rules),
        ),
      ],
    );
  }
}

class _PassengerCard extends StatelessWidget {
  const _PassengerCard({
    required this.index,
    required this.draft,
    required this.controllers,
    required this.rules,
    required this.adults,
    required this.errors,
    required this.onChange,
  });

  final int index;
  final PassengerDraft draft;
  final _PaxControllers controllers;
  final PassengerRulesContext rules;
  final List<PassengerDraft> adults;
  final Map<String, String> errors;
  final void Function(PassengerDraft Function(PassengerDraft)) onChange;

  String? _err(String field) => errors[passengerKey(index, field)];

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final isInfant = draft.tipo == PassengerType.infant;
    final range = birthRangeFor(draft.tipo, rules);
    final first = index == 0;

    return RamCard(
      child: Semantics(
        container: true,
        label: passengerTitle(index + 1, draft.tipo.code),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(
              icon: isInfant ? LucideIcons.baby : LucideIcons.userRound,
              title: passengerTitle(index + 1, draft.tipo.code),
              trailing: isInfant
                  ? const RamBadge(
                      label: 'Viaja en brazos',
                      variant: RamBadgeVariant.secondary,
                    )
                  : null,
            ),
            if (isInfant) ...[
              RamDropdown<String>(
                label: 'Adulto que lo lleva en brazos',
                value: draft.asociadoA ?? '',
                items: {
                  for (var a = 0; a < adults.length; a++)
                    adults[a].id: passengerTitle(a + 1, 'ADULT'),
                },
                errorText: _err('asociadoA'),
                onChanged: (v) => onChange((p) => p.copyWith(asociadoA: v)),
              ),
              const SizedBox(height: 16),
            ],
            FormRow(
              children: [
                RamTextField(
                  label: 'Nombres',
                  controller: controllers.nombres,
                  hint: 'Juan Carlos',
                  helper: 'Tal como aparecen en el documento.',
                  autofillHints: first ? const [AutofillHints.givenName] : null,
                  textCapitalization: TextCapitalization.words,
                  errorText: _err('nombres'),
                  fieldKey: ValueKey('pax-$index-nombres'),
                  onChanged: (v) => onChange((p) => p.copyWith(nombres: v)),
                ),
                RamTextField(
                  label: 'Apellidos',
                  controller: controllers.apellidos,
                  hint: 'Pérez Gómez',
                  helper: 'Tal como aparecen en el documento.',
                  autofillHints: first
                      ? const [AutofillHints.familyName]
                      : null,
                  textCapitalization: TextCapitalization.words,
                  errorText: _err('apellidos'),
                  fieldKey: ValueKey('pax-$index-apellidos'),
                  onChanged: (v) => onChange((p) => p.copyWith(apellidos: v)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FormRow(
              children: [
                RamDateField(
                  label: 'Fecha de nacimiento',
                  value: draft.fechaNacimiento,
                  min: range.min,
                  max: range.max,
                  helper: '${ageRangeMessage(draft.tipo)}.',
                  errorText: _err('fechaNacimiento'),
                  fieldKey: ValueKey('pax-$index-nacimiento'),
                  onChanged: (v) =>
                      onChange((p) => p.copyWith(fechaNacimiento: v)),
                ),
                RamDropdown<String>(
                  label: 'Género',
                  value: draft.genero,
                  items: _genders,
                  onChanged: (v) => onChange((p) => p.copyWith(genero: v)),
                ),
                RamDropdown<String>(
                  label: 'Nacionalidad',
                  value: draft.nacionalidad,
                  items: passengerCountries,
                  errorText: _err('nacionalidad'),
                  onChanged: (v) =>
                      onChange((p) => p.copyWith(nacionalidad: v)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Divider(color: t.line, height: 1),
            const SizedBox(height: 20),
            FormRow(
              children: [
                RamDropdown<String>(
                  label: 'Tipo de documento',
                  value: draft.docTipo,
                  items: _documentTypes,
                  onChanged: (v) => onChange((p) => p.copyWith(docTipo: v)),
                ),
                RamTextField(
                  label: 'Número de documento',
                  controller: controllers.docNumero,
                  hint: '1712345678',
                  errorText: _err('documento.numero'),
                  fieldKey: ValueKey('pax-$index-docnumero'),
                  inputFormatters: [LengthLimitingTextInputFormatter(30)],
                  onChanged: (v) => onChange((p) => p.copyWith(docNumero: v)),
                ),
                RamDateField(
                  label: rules.international
                      ? 'Vence el'
                      : 'Vence el (opcional)',
                  value: draft.docVencimiento,
                  min: minDocumentExpiry(rules),
                  max: '2100-12-31',
                  errorText: _err('documento.vencimiento'),
                  fieldKey: ValueKey('pax-$index-docvence'),
                  onChanged: (v) =>
                      onChange((p) => p.copyWith(docVencimiento: v)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
