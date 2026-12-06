import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/oferta.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';
import 'package:ram_alliance_app/core/router/back_navigation.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_badge.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_stepper.dart';
import 'package:ram_alliance_app/core/widgets/skeleton.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/features/checkout/application/checkout_providers.dart';
import 'package:ram_alliance_app/features/checkout/domain/checkout_logic.dart';
import 'package:ram_alliance_app/features/checkout/presentation/billing_form.dart';
import 'package:ram_alliance_app/features/checkout/presentation/checkout_summary.dart';
import 'package:ram_alliance_app/features/checkout/presentation/conditions_form.dart';
import 'package:ram_alliance_app/features/checkout/presentation/countdown.dart';
import 'package:ram_alliance_app/features/checkout/presentation/passenger_form.dart';
import 'package:ram_alliance_app/features/checkout/presentation/payment_form.dart';
import 'package:ram_alliance_app/features/checkout/presentation/step_actions.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';

/// El checkout: pasajeros, facturación, condiciones y pago, con el resumen y la
/// cuenta atrás de la reserva (`CheckoutPage.tsx`).
class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({required this.offerId, super.key});

  final String offerId;

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage>
    with WidgetsBindingObserver {
  final _barAction = ValueNotifier<BarAction?>(null);
  final _overlay = OverlayPortalController();
  final GlobalKey _headingKey = GlobalKey();

  OfertaView? _current;
  CheckoutStep _step = CheckoutStep.pasajeros;
  Titular? _titular;
  var _expired = false;

  /// Si la barra fija debe verse, y si ya hay un cambio pendiente de aplicar.
  var _wantBar = false;
  var _barSyncQueued = false;

  /// El teclado está abierto. Se mira en la vista y no en `MediaQuery`: el
  /// `Scaffold` del shell ya descuenta el teclado del `MediaQuery` del cuerpo.
  var _keyboardOpen = false;

  late final CheckoutLeaveRegistry _leaveRegistry;
  late final Future<void> Function() _leave;

  @override
  void initState() {
    super.initState();
    // El atrás de Android sale por el mismo camino que «Volver a resultados».
    _leaveRegistry = ref.read(checkoutLeaveRegistryProvider);
    _leave = () => _backToResults(
      _current ?? ref.read(ofertaProvider(widget.offerId)).value,
    );
    _leaveRegistry.handler = _leave;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    final open = View.of(context).viewInsets.bottom > 0;
    if (open != _keyboardOpen) setState(() => _keyboardOpen = open);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_leaveRegistry.handler == _leave) _leaveRegistry.handler = null;
    super.dispose();
  }

  /// Muestra u oculta la barra solo cuando cambia lo que se quiere, no en cada
  /// fotograma (con el teclado abierto `build` corre muchas veces).
  void _syncBar() {
    if (_barSyncQueued) return;
    _barSyncQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _barSyncQueued = false;
      if (!mounted) return;
      if (_wantBar && !_overlay.isShowing) _overlay.show();
      if (!_wantBar && _overlay.isShowing) _overlay.hide();
    });
  }

  void _goTo(CheckoutStep step) {
    setState(() => _step = step);
    // El paso nuevo se anuncia con su título y la vista vuelve arriba.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _headingKey.currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: MediaQuery.disableAnimationsOf(ctx)
              ? Duration.zero
              : const Duration(milliseconds: 250),
        );
      }
    });
  }

  void _onExpire() {
    if (!mounted) return;
    setState(() => _expired = true);
    ref.invalidate(ofertaProvider(widget.offerId));
  }

  void _paymentSuccess(OrdenView orden) {
    ref.read(lastOrderProvider.notifier).save(orden);
    context.go('/confirmacion/${orden.numeroOrden}');
  }

  Future<void> _backToResults(OfertaView? oferta) async {
    final path = resultsPathFromOffer(oferta);
    if (!hasActiveHold(oferta)) {
      context.go(path);
      return;
    }
    final until = holdUntil(oferta);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Salir de la compra?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              until.isNotEmpty
                  ? 'Tu cupo sigue retenido hasta $until. ¿Salir?'
                  : 'Tu cupo sigue retenido unos minutos. ¿Salir?',
            ),
            const SizedBox(height: 8),
            Text(
              'Volverás a tu búsqueda y puedes retomar la compra desde aquí '
              'mientras dure el cupo.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Seguir comprando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (leave ?? false) {
      if (mounted) context.go(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(ofertaProvider(widget.offerId));
    final oferta = _current ?? async.value;
    final isExpired = _expired || oferta?.estado == 'VENCIDA';
    final ready = oferta != null && !isExpired;
    final resultsPath = resultsPathFromOffer(oferta);
    final desktop = MediaQuery.sizeOf(context).width >= 1024;
    final stepIndex = checkoutSteps.indexWhere((s) => s.id == _step);
    final stepInfo = checkoutSteps[stepIndex];

    // La barra fija solo existe con una oferta lista y sin pantalla ancha, y se
    // esconde con el teclado abierto: encima de él tapa el campo que se escribe.
    final needBar = ready && !desktop;
    _wantBar = needBar && !_keyboardOpen;
    if (_wantBar != _overlay.isShowing) _syncBar();

    Widget stepBody(OfertaView o) => switch (_step) {
      CheckoutStep.pasajeros => PassengerForm(
        key: const ValueKey('step-pasajeros'),
        oferta: o,
        onSuccess: (updated, first) {
          setState(() {
            _current = updated;
            if (first != null) _titular = first;
          });
          _goTo(CheckoutStep.facturacion);
        },
      ),
      CheckoutStep.facturacion => BillingForm(
        key: const ValueKey('step-facturacion'),
        oferta: o,
        titular: _titular,
        onSuccess: (updated) {
          setState(() => _current = updated);
          _goTo(CheckoutStep.condiciones);
        },
        onBack: () => _goTo(CheckoutStep.pasajeros),
      ),
      CheckoutStep.condiciones => ConditionsForm(
        key: const ValueKey('step-condiciones'),
        oferta: o,
        onSuccess: (updated) {
          setState(() => _current = updated);
          _goTo(CheckoutStep.pago);
        },
        onBack: () => _goTo(CheckoutStep.facturacion),
      ),
      CheckoutStep.pago => PaymentForm(
        key: const ValueKey('step-pago'),
        oferta: o,
        onSuccess: _paymentSuccess,
        onBack: () => _goTo(CheckoutStep.condiciones),
        onOfferUpdated: (updated) => setState(() => _current = updated),
      ),
    };

    Widget content() {
      if (async.isLoading && oferta == null) {
        return const _CheckoutSkeleton();
      }
      if (oferta == null) {
        if (async.hasError) return const SizedBox.shrink();
        return _NotFound();
      }
      if (isExpired) {
        return Center(
          child: EmptyState(
            icon: LucideIcons.clock,
            title: 'Se acabó el tiempo de tu reserva',
            description:
                'Liberamos los asientos pasados 15 minutos para que otras '
                'personas puedan reservarlos. No se hizo ningún cobro.',
            action: RamButton(
              label: 'Repetir la búsqueda',
              onPressed: () => context.go(resultsPath),
            ),
          ),
        );
      }
      final form = CheckoutBarScope(
        action: _barAction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RamStepper(
              labels: [for (final s in checkoutSteps) s.label],
              current: stepIndex,
              onStepTap: (i) => _goTo(checkoutSteps[i].id),
            ),
            const SizedBox(height: 24),
            stepBody(oferta),
          ],
        ),
      );
      final summary = CheckoutSummary(
        oferta: oferta,
        onExpire: _onExpire,
        showCountdown: desktop,
      );
      if (desktop) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: form),
            const SizedBox(width: 32),
            Expanded(child: summary),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [form, const SizedBox(height: 32), summary],
      );
    }

    final body = ColoredBox(
      color: t.paper,
      child: ContentWidth(
        child: Padding(
          padding: EdgeInsets.only(top: 32, bottom: needBar ? 140 : 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: () => _backToResults(oferta),
                    icon: Icon(LucideIcons.arrowLeft, size: 16, color: t.muted),
                    label: Text(
                      'Volver a resultados',
                      style: text.labelLarge?.copyWith(color: t.muted),
                    ),
                  ),
                  const RamBadge(label: 'Precios en dólares (USD)'),
                ],
              ),
              const SizedBox(height: 12),
              KeyedSubtree(
                key: _headingKey,
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    ready ? stepInfo.title : 'Tu compra',
                    style: text.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (async.hasError && oferta == null) ...[
                ProblemAlert(
                  error: async.error!,
                  onRetry: () => ref.invalidate(ofertaProvider(widget.offerId)),
                ),
                const SizedBox(height: 24),
              ],
              content(),
            ],
          ),
        ),
      ),
    );

    // La barra va en la capa raíz: el `Overlay` más cercano es el del shell,
    // que mide lo que la página y no la pantalla.
    return OverlayPortal(
      controller: _overlay,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: (context) => Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: _BottomBar(
          oferta: oferta,
          action: _barAction,
          onExpire: _onExpire,
        ),
      ),
      child: body,
    );
  }
}

class _NotFound extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: EmptyState(
      icon: LucideIcons.searchX,
      title: 'No encontramos tu reserva',
      description:
          'Puede que haya vencido o que el enlace ya no sea válido. Haz una '
          'nueva búsqueda para continuar.',
      action: RamButton(
        label: 'Buscar vuelos',
        onPressed: () => context.go('/'),
      ),
    ),
  );
}

class _CheckoutSkeleton extends StatelessWidget {
  const _CheckoutSkeleton();

  @override
  Widget build(BuildContext context) => const LoadingBlock(
    label: 'Cargando tu reserva',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Skeleton(height: 64, radius: 12),
        SizedBox(height: 16),
        Skeleton(height: 360, radius: 12),
      ],
    ),
  );
}

/// Barra fija de teléfonos y tabletas: el total, la cuenta atrás y la acción
/// principal del paso quedan siempre al alcance.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.oferta,
    required this.action,
    required this.onExpire,
  });

  final OfertaView? oferta;
  final ValueNotifier<BarAction?> action;
  final VoidCallback onExpire;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final o = oferta;
    if (o == null) return const SizedBox.shrink();
    return Material(
      color: t.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: t.line)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A0B0E14),
              blurRadius: 12,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total del grupo', style: text.bodySmall),
                          MoneyText(
                            amount: o.total?.monto,
                            currency: o.total?.moneda ?? o.moneda,
                            size: MoneySize.xl,
                          ),
                          if (o.venceEn != null) ...[
                            const SizedBox(height: 4),
                            Countdown(
                              venceEn: o.venceEn,
                              initialSeconds: o.segundosRestantes,
                              onExpire: onExpire,
                              compact: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ValueListenableBuilder<BarAction?>(
                      valueListenable: action,
                      builder: (context, a, _) => a == null
                          ? const SizedBox.shrink()
                          : RamButton(
                              label: a.label,
                              icon: a.icon,
                              variant: a.variant,
                              loading: a.loading,
                              onPressed: a.onPressed,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
