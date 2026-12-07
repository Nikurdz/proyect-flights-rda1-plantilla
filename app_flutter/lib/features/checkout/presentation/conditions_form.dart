import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/features/checkout/application/checkout_providers.dart';
import 'package:ram_alliance_app/features/checkout/presentation/section_header.dart';
import 'package:ram_alliance_app/features/checkout/presentation/step_actions.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';

/// Paso 3: las tres casillas obligatorias antes de pagar
/// (`ConditionsForm.tsx`). Las versiones de los textos las da el mercado: si
/// no se pueden leer, no se inventa ninguna.
class ConditionsForm extends ConsumerStatefulWidget {
  const ConditionsForm({
    required this.oferta,
    required this.onSuccess,
    required this.onBack,
    super.key,
  });

  final OfertaView oferta;
  final ValueChanged<OfertaView> onSuccess;
  final VoidCallback onBack;

  @override
  ConsumerState<ConditionsForm> createState() => _ConditionsFormState();
}

class _ConditionsFormState extends ConsumerState<ConditionsForm> {
  var _terms = false;
  var _carriage = false;
  var _declaration = false;
  var _submitting = false;
  Object? _submitError;

  Future<void> _submit(String terminos, String transporte) async {
    setState(() {
      _submitting = true;
      _submitError = null;
    });
    try {
      final updated = await ref
          .read(offersRepositoryProvider)
          .aceptarCondiciones(
            widget.oferta.ofertaId,
            versionTerminos: terminos,
            versionCondicionesTransporte: transporte,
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
    final market = ref.watch(mercadoProvider(widget.oferta.mercado));
    final data = market.value;
    final versionTerminos = data?.textosLegales.terminos?.version;
    final versionCondiciones =
        data?.textosLegales.condicionesTransporte?.version;
    final versionsReady = versionTerminos != null && versionCondiciones != null;
    final missing = [_terms, _carriage, _declaration].where((a) => !a).length;

    // Por qué el botón está desactivado, en palabras.
    String? reason;
    if (missing == 3) {
      reason = 'Marca las 3 casillas para continuar.';
    } else if (missing > 0) {
      reason =
          '${missing == 1 ? 'Falta 1 casilla' : 'Faltan $missing casillas'} '
          'por marcar para continuar.';
    } else if (market.isLoading) {
      reason = 'Cargando las condiciones…';
    } else if (!versionsReady) {
      reason = 'No pudimos cargar las condiciones. Reintenta para continuar.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_submitError != null) ...[
          ProblemAlert(error: _submitError!),
          const SizedBox(height: 24),
        ],
        if (market.hasError && data == null) ...[
          ProblemAlert(
            error: market.error!,
            title: 'No pudimos cargar las condiciones',
            message: 'No se pudieron cargar las condiciones del viaje. Reintenta para continuar.',
            onRetry: () =>
                ref.invalidate(mercadoProvider(widget.oferta.mercado)),
          ),
          const SizedBox(height: 24),
        ],
        RamCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(
                icon: LucideIcons.shieldCheck,
                title: 'Antes de pagar',
                subtitle: 'Lee y acepta estas condiciones para continuar con tu reserva.',
              ),
              _ConditionItem(
                checked: _terms,
                onChanged: (v) => setState(() => _terms = v),
                title: 'Acepto los términos y condiciones generales',
                description: 'Declaro conocer las reglas de reserva, cambios y reembolsos de la tarifa elegida.',
                detail: versionTerminos != null
                    ? 'Versión del texto: $versionTerminos'
                    : null,
                linkLabel: 'Leer los términos de uso',
                linkPath: '/terminos',
              ),
              const SizedBox(height: 12),
              _ConditionItem(
                checked: _carriage,
                onChanged: (v) => setState(() => _carriage = v),
                title:
                    'Acepto las condiciones del contrato de transporte aéreo',
                description: 'Equipaje, presentación en el aeropuerto, documentos de viaje y deberes del pasajero.',
                detail: versionCondiciones != null
                    ? 'Versión del texto: $versionCondiciones'
                    : null,
                linkLabel: 'Leer las condiciones de transporte',
                linkPath: '/condiciones-transporte',
              ),
              const SizedBox(height: 12),
              _ConditionItem(
                checked: _declaration,
                onChanged: (v) => setState(() => _declaration = v),
                title: 'Confirmo que mis datos son verídicos',
                description: 'Los nombres y los números de documento coinciden de forma exacta con los documentos oficiales de cada viajero.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        StepActions(
          submitLabel: 'Continuar al pago',
          loadingLabel: 'Guardando…',
          loading: _submitting,
          disabled: reason != null,
          reason: reason,
          backLabel: 'Volver a facturación',
          onBack: widget.onBack,
          onSubmit: () => _submit(versionTerminos!, versionCondiciones!),
        ),
      ],
    );
  }
}

/// Una casilla obligatoria: el título es su nombre, la explicación su
/// descripción y el enlace al texto completo queda fuera de la casilla para
/// que tocarlo no la marque.
class _ConditionItem extends StatelessWidget {
  const _ConditionItem({
    required this.checked,
    required this.onChanged,
    required this.title,
    required this.description,
    this.detail,
    this.linkLabel,
    this.linkPath,
  });

  final bool checked;
  final ValueChanged<bool> onChanged;
  final String title;
  final String description;
  final String? detail;
  final String? linkLabel;
  final String? linkPath;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(RamRadius.lg),
        border: Border.all(color: checked ? t.goldText : t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: title,
              checked: checked,
              child: SizedBox.square(
                dimension: 44,
                child: Checkbox(
                  value: checked,
                  activeColor: t.goldText,
                  onChanged: (v) => onChanged(v ?? false),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => onChanged(!checked),
                      child: Text(
                        title,
                        style: text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(description, style: text.bodySmall),
                    if (detail != null) Text(detail!, style: text.labelSmall),
                    if (linkLabel != null && linkPath != null)
                      TextButton.icon(
                        onPressed: () => context.push(linkPath!),
                        icon: Icon(
                          LucideIcons.externalLink,
                          size: 14,
                          color: t.goldText,
                        ),
                        label: Text(
                          linkLabel!,
                          style: text.bodySmall?.copyWith(
                            color: t.goldText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
