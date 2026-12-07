import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/page_header.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_badge.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart'
    show orderStatusLabel;
import 'package:ram_alliance_app/core/widgets/ticket_qr.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';

/// «Gestiona tu viaje»: recupera una orden con su código de reserva (o número
/// de orden) y el apellido de un pasajero, sin iniciar sesión
/// (`RetrieveOrderPage.tsx`).
class RetrieveOrderPage extends ConsumerStatefulWidget {
  const RetrieveOrderPage({super.key});

  @override
  ConsumerState<RetrieveOrderPage> createState() => _RetrieveOrderPageState();
}

enum _LinkState { idle, busy, done }

class _RetrieveOrderPageState extends ConsumerState<RetrieveOrderPage> {
  final _identifier = TextEditingController();
  final _apellido = TextEditingController();
  String? _identifierError;
  String? _apellidoError;
  var _loading = false;
  OrdenView? _orden;
  Object? _error;
  _LinkState _linkState = _LinkState.idle;
  Object? _linkError;

  @override
  void dispose() {
    _identifier.dispose();
    _apellido.dispose();
    super.dispose();
  }

  Future<void> _retrieve() async {
    final identifier = _identifier.text.trim();
    final apellido = _apellido.text.trim();
    setState(() {
      _identifierError = identifier.isEmpty
          ? 'Escribe tu código de reserva o tu número de orden.'
          : null;
      _apellidoError = apellido.isEmpty
          ? 'Escribe el apellido de uno de los pasajeros.'
          : null;
    });
    if (identifier.isEmpty || apellido.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      _orden = null;
      _linkState = _LinkState.idle;
      _linkError = null;
    });
    final upper = identifier.toUpperCase();
    final isOrderNumber = upper.startsWith('ORD-');
    try {
      final data = await ref
          .read(ordersRepositoryProvider)
          .recuperar(
            numero: isOrderNumber ? upper : null,
            pnr: isOrderNumber ? null : upper,
            apellido: apellido,
          );
      ref.read(lastOrderProvider.notifier).save(data);
      if (mounted) setState(() => _orden = data);
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addToAccount(OrdenView orden) async {
    setState(() {
      _linkState = _LinkState.busy;
      _linkError = null;
    });
    try {
      await ref
          .read(ordersRepositoryProvider)
          .vincular(numero: orden.numeroOrden, apellido: _apellido.text.trim());
      if (!mounted) return;
      setState(() => _linkState = _LinkState.done);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('Viaje agregado. Lo verás en Mis viajes.'),
        ),
      );
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _linkError = error;
          _linkState = _LinkState.idle;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider).session;
    final orden = _orden;

    return ColoredBox(
      color: t.paper,
      child: ContentWidth(
        maxWidth: 768,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeader(
                title: 'Gestiona tu viaje',
                description:
                    'Escribe tu código de reserva (6 caracteres) o tu número de '
                    'orden, y el apellido de uno de los pasajeros.',
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(RamRadius.xl),
                  border: Border.all(color: t.line),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FormRow(
                        children: [
                          RamTextField(
                            label: 'Código de reserva o número de orden',
                            controller: _identifier,
                            hint: 'ABC123 u ORD-7K3M9PQ2XA',
                            errorText: _identifierError,
                            fieldKey: const ValueKey('retrieve-identifier'),
                            textCapitalization: TextCapitalization.characters,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) {
                              if (_identifierError != null) {
                                setState(() => _identifierError = null);
                              }
                            },
                          ),
                          RamTextField(
                            label: 'Apellido del pasajero',
                            controller: _apellido,
                            hint: 'Pérez',
                            autofillHints: const [AutofillHints.familyName],
                            errorText: _apellidoError,
                            fieldKey: const ValueKey('retrieve-apellido'),
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _retrieve(),
                            onChanged: (_) {
                              if (_apellidoError != null) {
                                setState(() => _apellidoError = null);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 24,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          RamButton(
                            label: 'Buscar reserva',
                            icon: LucideIcons.search,
                            loading: _loading,
                            onPressed: _retrieve,
                          ),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text('¿Necesitas ayuda? ', style: text.bodySmall),
                              InkWell(
                                onTap: () => context.go('/ayuda'),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Text(
                                    'Mira cómo recuperar tu reserva',
                                    style: text.bodySmall?.copyWith(
                                      color: t.goldText,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Semantics(
                liveRegion: true,
                label: _loading
                    ? 'Buscando tu reserva…'
                    : orden != null
                    ? 'Reserva encontrada: orden ${orden.numeroOrden}, estado '
                          '${orderStatusLabel(orden.estado)}.'
                    : '',
                child: const SizedBox.shrink(),
              ),
              if (_error != null) ...[
                ProblemAlert(error: _error!),
                const SizedBox(height: 24),
              ],
              if (orden != null)
                _OrderResult(
                  orden: orden,
                  isCustomer: session?.isCustomer ?? false,
                  linkState: _linkState,
                  linkError: _linkError,
                  onAddToAccount: () => _addToAccount(orden),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderResult extends StatelessWidget {
  const _OrderResult({
    required this.orden,
    required this.isCustomer,
    required this.linkState,
    required this.linkError,
    required this.onAddToAccount,
  });

  final OrdenView orden;
  final bool isCustomer;
  final _LinkState linkState;
  final Object? linkError;
  final VoidCallback onAddToAccount;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final info = orderStatusInfo(orden.estado);
    final variant = switch (info.tone) {
      OrderStatusTone.success => RamBadgeVariant.success,
      OrderStatusTone.warning => RamBadgeVariant.warning,
      OrderStatusTone.danger => RamBadgeVariant.danger,
      OrderStatusTone.outline => RamBadgeVariant.outline,
    };
    final icon = switch (info.icon) {
      OrderStatusIcon.ok => LucideIcons.circleCheck,
      OrderStatusIcon.plane => LucideIcons.plane,
      OrderStatusIcon.clock => LucideIcons.clock,
      OrderStatusIcon.alert => LucideIcons.circleAlert,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(RamRadius.xl),
        border: Border.all(color: t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Código de reserva', style: text.bodySmall),
                    SelectableText(
                      orden.pnr ?? 'No asignado',
                      style: numStyle(text.headlineMedium!),
                    ),
                    Text(
                      'Orden ${orden.numeroOrden}',
                      style: numStyle(text.bodySmall!),
                    ),
                  ],
                ),
                RamBadge(
                  label: orderStatusLabel(orden.estado),
                  variant: variant,
                  icon: icon,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(info.next, style: text.bodySmall),
            const SizedBox(height: 16),
            Divider(color: t.line, height: 1),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text('Itinerario', style: text.titleLarge),
            ),
            const SizedBox(height: 12),
            for (final it in orden.itinerarios)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ItineraryRow(it: it),
              ),
            const SizedBox(height: 4),
            Semantics(
              header: true,
              child: Text('Pasajeros y billetes', style: text.titleLarge),
            ),
            const SizedBox(height: 12),
            for (final pax in orden.pasajeros)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _PassengerRow(pax: pax),
              ),
            if (isCustomer) ...[
              const SizedBox(height: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: t.paper,
                  borderRadius: BorderRadius.circular(RamRadius.xl),
                  border: Border.all(color: t.line),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: linkState == _LinkState.done
                      ? Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Agregado a tu cuenta. Lo verás en ',
                              style: text.bodySmall?.copyWith(
                                color: t.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            InkWell(
                              onTap: () => context.go('/mis-ordenes'),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Text(
                                  'Mis viajes',
                                  style: text.bodySmall?.copyWith(
                                    color: t.success,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                            Text(
                              '.',
                              style: text.bodySmall?.copyWith(color: t.success),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                Text(
                                  '¿Es tu viaje? Guárdalo en tu cuenta.',
                                  style: text.bodySmall,
                                ),
                                RamButton(
                                  label: 'Agregar a mis viajes',
                                  variant: RamButtonVariant.secondary,
                                  loading: linkState == _LinkState.busy,
                                  onPressed: onAddToAccount,
                                ),
                              ],
                            ),
                            if (linkError != null) ...[
                              const SizedBox(height: 12),
                              ProblemAlert(error: linkError!),
                            ],
                          ],
                        ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Divider(color: t.line, height: 1),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total pagado', style: text.bodySmall),
                    MoneyText(
                      amount: orden.total.monto,
                      currency: orden.total.moneda,
                      size: MoneySize.xl,
                    ),
                  ],
                ),
                RamButton(
                  label: 'Ver e imprimir comprobante',
                  icon: LucideIcons.printer,
                  onPressed: () =>
                      context.go('/confirmacion/${orden.numeroOrden}'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ItineraryRow extends StatelessWidget {
  const _ItineraryRow({required this.it});

  final ItinerarioOrden it;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final operador = it.operador?.nombre ?? '';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.paper,
        borderRadius: BorderRadius.circular(RamRadius.xl),
        border: Border.all(color: t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 16,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.chrome,
                    borderRadius: BorderRadius.circular(RamRadius.lg),
                  ),
                  child: const SizedBox.square(
                    dimension: 36,
                    child: Icon(
                      LucideIcons.plane,
                      size: 16,
                      color: Color(0xFFFFFFFF),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${it.origen} a ${it.destino} ',
                              style: text.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(
                              text: 'Vuelo ${it.numeroVuelo}',
                              style: numStyle(text.bodySmall!),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${operador.isNotEmpty ? 'Operado por $operador · ' : ''}'
                        'Tarifa ${fareFamilyLabel(it.familia)}',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Sale: ${formatDateTime(it.salida)}',
                  style: numStyle(text.bodySmall!),
                ),
                Text(
                  'Llega: ${formatDateTime(it.llegada)}',
                  style: numStyle(text.bodySmall!),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PassengerRow extends StatelessWidget {
  const _PassengerRow({required this.pax});

  final PasajeroOrden pax;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final name = '${pax.nombres} ${pax.apellidos}';
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(RamRadius.xl),
        border: Border.all(color: t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.user, size: 16, color: t.muted),
                const SizedBox(width: 8),
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: name,
                          style: text.bodySmall?.copyWith(
                            color: t.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                          text: ' (${passengerTypeLabel(pax.tipo)})',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (pax.eTicket != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.ink.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.ticket, size: 14, color: t.goldText),
                          const SizedBox(width: 6),
                          Text(
                            'Billete ${pax.eTicket}',
                            style: numStyle(
                              text.bodySmall!.copyWith(color: t.ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (pax.qr != null) ...[
                    const SizedBox(width: 12),
                    TicketQr(code: pax.qr!, size: 72, passengerName: name),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}
