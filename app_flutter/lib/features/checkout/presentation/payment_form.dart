import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/monto.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/features/checkout/application/checkout_providers.dart';
import 'package:ram_alliance_app/features/checkout/domain/cards.dart';
import 'package:ram_alliance_app/features/checkout/domain/checkout_logic.dart';
import 'package:ram_alliance_app/features/checkout/presentation/card_fieldset.dart';
import 'package:ram_alliance_app/features/checkout/presentation/price_changed_dialog.dart';
import 'package:ram_alliance_app/features/checkout/presentation/step_actions.dart';

/// Paso 4: tarjeta del gateway **simulado**. Los datos de la tarjeta viven solo
/// en este formulario: no se envían, guardan ni registran; a la API solo llega
/// un token con la marca y el resultado a simular.
class PaymentForm extends ConsumerStatefulWidget {
  const PaymentForm({
    required this.oferta,
    required this.onSuccess,
    required this.onBack,
    required this.onOfferUpdated,
    this.card,
    this.attempt,
    super.key,
  });

  final OfertaView oferta;
  final ValueChanged<OrdenView> onSuccess;
  final VoidCallback onBack;
  final ValueChanged<OfertaView> onOfferUpdated;

  /// Para las pruebas: la tarjeta y el intento ya creados.
  final CardFormController? card;
  final PaymentAttempt? attempt;

  @override
  ConsumerState<PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends ConsumerState<PaymentForm> {
  late final CardFormController _card = widget.card ?? CardFormController();
  late final PaymentAttempt _attempt = widget.attempt ?? PaymentAttempt();
  var _cuotas = 1;
  var _revalidating = false;
  var _paying = false;

  /// El pago se aprobó y la página está por cambiarse por la confirmación.
  var _succeeded = false;
  Object? _paymentError;
  var _disposed = false;

  @override
  void initState() {
    super.initState();
    // Al abrir el paso se vuelve a comprobar precio y cupo, antes de pagar.
    WidgetsBinding.instance.addPostFrameCallback((_) => _revalidate());
  }

  @override
  void dispose() {
    _disposed = true;
    if (widget.card == null) _card.dispose();
    super.dispose();
  }

  Future<void> _revalidate() async {
    setState(() => _revalidating = true);
    try {
      final res = await ref
          .read(offersRepositoryProvider)
          .revalidar(widget.oferta.ofertaId);
      if (!_disposed && mounted && res.cambioDePrecio) {
        await _askPriceChange(res.precioAnterior, res.precioNuevo);
      }
    } on Object {
      // No bloquea: la compra revalida en el servidor de todos modos.
    } finally {
      if (!_disposed && mounted) setState(() => _revalidating = false);
    }
  }

  Future<void> _askPriceChange(Monto anterior, Monto nuevo) async {
    final updated = await showPriceChanged(
      context,
      ofertaId: widget.oferta.ofertaId,
      anterior: anterior,
      nuevo: nuevo,
    );
    if (!mounted) return;
    if (updated == null) {
      context.go(resultsPathFromOffer(widget.oferta));
      return;
    }
    setState(() => _paymentError = null);
    _attempt.reset();
    widget.onOfferUpdated(updated);
  }

  Future<void> _pay() async {
    if (_paying || _succeeded) return;
    _card.touchAll();
    final choice = _card.choice;
    if (choice == null) {
      setState(() {});
      return;
    }
    final key = _attempt.keyFor(
      token: choice.token,
      marca: choice.marca.code,
      cuotas: _cuotas,
    );
    setState(() {
      _paying = true;
      _paymentError = null;
    });
    try {
      final orden = await ref
          .read(offersRepositoryProvider)
          .comprar(
            widget.oferta.ofertaId,
            token: choice.token,
            marca: choice.marca.code,
            cuotas: _cuotas,
            idempotencyKey: key,
          );
      // Si la persona ya salió de la página no hay a dónde llevarla.
      if (!mounted) return;
      // De la tarjeta no se guarda nada: se borra antes de salir.
      _card.wipe();
      // Primero se suelta el indicador de carga y la navegación espera a que
      // ese fotograma termine: cambiar de ruta y reconstruir esta página en el
      // mismo fotograma descuadraba el árbol de render (visto en las pruebas
      // e2e en Windows, con una API que tarda en responder).
      _succeeded = true;
      setState(() => _paying = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSuccess(orden);
      });
      return;
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _paymentError = error);
      final problem = error is ProblemDetails ? error : null;
      // Un pago rechazado es un resultado guardado de ese intento: el
      // siguiente necesita clave nueva.
      if (problem != null &&
          (problem.status == 402 ||
              problem.code == 'ISSUANCE_FAILED_COMPENSATED')) {
        _attempt.reset();
      }
      _card.cvv.clear();
      if (problem?.code == 'PRICE_CHANGED') {
        try {
          final reval = await ref
              .read(offersRepositoryProvider)
              .revalidar(widget.oferta.ofertaId);
          if (mounted) {
            await _askPriceChange(reval.precioAnterior, reval.precioNuevo);
          }
        } on Object {
          // El aviso de arriba ya dice que el precio cambió.
        }
      }
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final medios = ref.watch(mediosPagoProvider(widget.oferta.ofertaId)).value;
    final cardMethod = medios?.where((m) => m.tipo == 'TARJETA').firstOrNull;
    final cuotasOptions = cardMethod?.cuotasPermitidas.isNotEmpty ?? false
        ? cardMethod!.cuotasPermitidas
        : const [1];
    final cuotas = cuotasOptions.contains(_cuotas)
        ? _cuotas
        : cuotasOptions.first;
    final error = _paymentError;
    final blockedBySecurity =
        error is ProblemDetails && error.code == 'PAYMENT_REJECTED_BY_FRAUD';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          ProblemAlert(error: error, title: 'No se pudo completar el pago'),
          const SizedBox(height: 24),
        ],
        if (blockedBySecurity) ...[
          DecoratedBox(
            decoration: BoxDecoration(
              color: t.warningSoft,
              borderRadius: BorderRadius.circular(RamRadius.lg),
              border: Border.all(color: t.warning.withValues(alpha: 0.4)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Si ya intentaste pagar varias veces con esta reserva, el '
                    'control de seguridad la bloquea. Empieza de nuevo con una '
                    'búsqueda nueva.',
                    style: text.bodySmall?.copyWith(color: t.warning),
                  ),
                  RamButton(
                    label: 'Nueva búsqueda',
                    icon: LucideIcons.rotateCcw,
                    onPressed: () => context.go('/'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
        RamCard(
          child: CardFieldset(
            card: _card,
            extra: RamDropdown<int>(
              label: 'Cuotas',
              value: cuotas,
              items: {
                for (final c in cuotasOptions)
                  c: c == 1 ? 'Pago en 1 cuota' : '$c cuotas',
              },
              onChanged: (v) => setState(() => _cuotas = v),
            ),
          ),
        ),
        const SizedBox(height: 16),
        StepActions(
          variant: RamButtonVariant.accent,
          submitLabel: 'Pagar y emitir mis boletos',
          icon: LucideIcons.lock,
          loading: _paying,
          loadingLabel: 'Procesando el pago…',
          disabled: _revalidating,
          reason: 'Estamos revisando que el precio siga vigente. Un momento.',
          backLabel: 'Volver a condiciones',
          backDisabled: _paying,
          onBack: widget.onBack,
          onSubmit: _pay,
        ),
      ],
    );
  }
}
