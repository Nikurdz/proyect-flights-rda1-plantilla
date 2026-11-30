import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/features/checkout/application/checkout_providers.dart';
import 'package:ram_alliance_app/features/checkout/domain/checkout_logic.dart';
import 'package:ram_alliance_app/features/checkout/presentation/section_header.dart';
import 'package:ram_alliance_app/features/checkout/presentation/step_actions.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';

const _fallbackTypes = [
  IdentificacionFiscal(tipo: 'CEDULA', etiqueta: 'Cédula de identidad'),
  IdentificacionFiscal(tipo: 'RUC', etiqueta: 'RUC'),
  IdentificacionFiscal(tipo: 'PASAPORTE', etiqueta: 'Pasaporte'),
];

/// Paso 2: a nombre de quién va la factura (`BillingForm.tsx`).
class BillingForm extends ConsumerStatefulWidget {
  const BillingForm({
    required this.oferta,
    required this.onSuccess,
    required this.onBack,
    this.titular,
    super.key,
  });

  final OfertaView oferta;

  /// El primer pasajero, si se conoce: un toque copia su nombre y documento.
  final Titular? titular;
  final ValueChanged<OfertaView> onSuccess;
  final VoidCallback onBack;

  @override
  ConsumerState<BillingForm> createState() => _BillingFormState();
}

class _BillingFormState extends ConsumerState<BillingForm> {
  final _numero = TextEditingController();
  final _razon = TextEditingController();
  final _direccion = TextEditingController();
  String? _tipo;
  var _submitted = false;
  var _submitting = false;
  Object? _submitError;

  @override
  void dispose() {
    _numero.dispose();
    _razon.dispose();
    _direccion.dispose();
    super.dispose();
  }

  Map<String, String> _errors(String tipo) {
    final e = <String, String>{};
    if (tipo.isEmpty) e['tipo'] = 'Elige el tipo de documento.';
    if (_numero.text.trim().length < 3) {
      e['numero'] = 'Escribe tu cédula, RUC o pasaporte.';
    }
    if (_razon.text.trim().length < 3) {
      e['razon'] = 'Escribe el nombre o la razón social completa.';
    }
    if (_direccion.text.trim().length < 5) {
      e['direccion'] = 'Escribe la dirección de la factura.';
    }
    return e;
  }

  Titular? get _source {
    if (widget.titular != null) return widget.titular;
    // Sin lo escrito en el paso anterior (p. ej. tras recargar) se conoce el
    // nombre guardado.
    final first = widget.oferta.pasajerosRegistrados.firstOrNull;
    return first == null
        ? null
        : Titular(nombres: first.nombres, apellidos: first.apellidos);
  }

  void _fillFromFirst(List<IdentificacionFiscal> options) {
    final source = _source;
    if (source == null) return;
    setState(() {
      _razon.text = '${source.nombres} ${source.apellidos}'.trim();
      final number = source.documentoNumero;
      if (number != null && number.isNotEmpty) {
        final wanted = source.documentoTipo == 'PASSPORT'
            ? 'PASAPORTE'
            : 'CEDULA';
        if (options.any((o) => o.tipo == wanted)) _tipo = wanted;
        _numero.text = number;
      }
    });
  }

  Future<void> _submit(String tipo, String pais) async {
    setState(() {
      _submitted = true;
      _submitError = null;
    });
    if (_errors(tipo).isNotEmpty) return;
    setState(() => _submitting = true);
    try {
      final updated = await ref
          .read(offersRepositoryProvider)
          .registrarFacturacion(
            widget.oferta.ofertaId,
            tipoIdentificacion: tipo,
            numeroIdentificacion: _numero.text.trim(),
            razonSocial: _razon.text.trim(),
            direccion: _direccion.text.trim(),
            pais: pais,
          );
      widget.onSuccess(updated);
    } on Object catch (error) {
      if (mounted) setState(() => _submitError = error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mercado = ref.watch(mercadoProvider(widget.oferta.mercado)).value;
    final options =
        mercado != null && mercado.identificacionesFiscales.isNotEmpty
        ? mercado.identificacionesFiscales
        : _fallbackTypes;
    // La plataforma vende en un mercado: la factura se emite en su país.
    final pais = (mercado?.pais ?? 'EC').toUpperCase();
    final tipo = _tipo != null && options.any((o) => o.tipo == _tipo)
        ? _tipo!
        : options.first.tipo;
    final errors = _submitted ? _errors(tipo) : const <String, String>{};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_submitError != null) ...[
          ProblemAlert(error: _submitError!),
          const SizedBox(height: 24),
        ],
        RamCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                icon: LucideIcons.building2,
                title: 'A nombre de quién va la factura',
                subtitle:
                    'Te enviaremos la factura electrónica con estos datos.',
                trailing: _source == null
                    ? null
                    : RamButton(
                        label: 'Usar datos del pasajero 1',
                        icon: LucideIcons.userRoundCheck,
                        variant: RamButtonVariant.secondary,
                        onPressed: () => _fillFromFirst(options),
                      ),
              ),
              FormRow(
                children: [
                  RamDropdown<String>(
                    label: 'Tipo de documento',
                    value: tipo,
                    items: {
                      for (final o in options)
                        o.tipo: o.etiqueta.isEmpty ? o.tipo : o.etiqueta,
                    },
                    errorText: errors['tipo'],
                    onChanged: (v) => setState(() => _tipo = v),
                  ),
                  RamTextField(
                    label: 'Cédula, RUC o pasaporte',
                    controller: _numero,
                    hint: '1790012345001',
                    errorText: errors['numero'],
                    fieldKey: const ValueKey('bill-numero'),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              RamTextField(
                label: 'Nombre o razón social',
                controller: _razon,
                hint: 'Juan Pérez o Corporación Ejemplo S.A.',
                autofillHints: const [AutofillHints.name],
                errorText: errors['razon'],
                fieldKey: const ValueKey('bill-razon'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              FormRow(
                flexes: const [2, 1],
                children: [
                  RamTextField(
                    label: 'Dirección',
                    controller: _direccion,
                    hint: 'Av. Amazonas N23-45 y Wilson',
                    autofillHints: const [AutofillHints.fullStreetAddress],
                    errorText: errors['direccion'],
                    fieldKey: const ValueKey('bill-direccion'),
                    onChanged: (_) => setState(() {}),
                  ),
                  RamDropdown<String>(
                    label: 'País',
                    value: pais,
                    items: {pais: countryName(pais)},
                    onChanged: (_) {},
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        StepActions(
          submitLabel: 'Continuar a condiciones',
          loadingLabel: 'Guardando…',
          loading: _submitting,
          backLabel: 'Volver a pasajeros',
          onBack: widget.onBack,
          onSubmit: () => _submit(tipo, pais),
        ),
      ],
    );
  }
}
