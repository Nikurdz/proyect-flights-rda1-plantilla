import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/page_header.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_badge.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/core/widgets/skeleton.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart'
    show orderStatusLabel;
import 'package:ram_alliance_app/features/account/application/account_providers.dart';
import 'package:ram_alliance_app/features/account/presentation/add_trip_form.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';

IconData _icon(OrderStatusIcon icon) => switch (icon) {
  OrderStatusIcon.ok => LucideIcons.circleCheck,
  OrderStatusIcon.plane => LucideIcons.plane,
  OrderStatusIcon.clock => LucideIcons.clock,
  OrderStatusIcon.alert => LucideIcons.circleAlert,
};

RamBadgeVariant _variant(OrderStatusTone tone) => switch (tone) {
  OrderStatusTone.success => RamBadgeVariant.success,
  OrderStatusTone.warning => RamBadgeVariant.warning,
  OrderStatusTone.danger => RamBadgeVariant.danger,
  OrderStatusTone.outline => RamBadgeVariant.outline,
};

/// Mis viajes (`OrderHistoryPage.tsx`): las compras de la cuenta, de la más
/// reciente a la más antigua, con «Cargar más viajes» por cursor. Solo entran
/// clientes (la guarda del router); la lista depende de la sesión.
class OrderHistoryPage extends ConsumerWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historialProvider);
    return ContentWidth(
      maxWidth: 928,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: 'Mis viajes',
              description: 'Tus compras, de la más reciente a la más antigua.',
              actions: RamButton(
                label: 'Buscar vuelos',
                icon: LucideIcons.plane,
                variant: RamButtonVariant.accent,
                onPressed: () => context.go('/'),
              ),
            ),
            history.when(
              loading: () => const LoadingBlock(
                label: 'Cargando tus viajes',
                child: Column(
                  children: [
                    Skeleton(height: 144, radius: 12),
                    SizedBox(height: 16),
                    Skeleton(height: 144, radius: 12),
                    SizedBox(height: 16),
                    Skeleton(height: 144, radius: 12),
                  ],
                ),
              ),
              error: (error, _) => ProblemAlert(
                error: error,
                onRetry: () => ref.invalidate(historialProvider),
              ),
              data: (state) =>
                  state.items.isEmpty ? const _Empty() : _List(state: state),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return RamCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          EmptyState(
            icon: LucideIcons.luggage,
            title: 'Aún no tienes viajes',
            description:
                'Cuando compres vuelos con tu cuenta, aparecerán aquí.',
            action: RamButton(
              label: 'Buscar vuelos',
              variant: RamButtonVariant.accent,
              onPressed: () => context.go('/'),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.line)),
            ),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: AddTripForm(),
            ),
          ),
        ],
      ),
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.state});

  final HistorialState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final orden in state.items) ...[
          _OrderCard(orden: orden),
          const SizedBox(height: 16),
        ],
        const SizedBox(height: 8),
        const AddTripForm(),
        if (state.moreError != null) ...[
          const SizedBox(height: 16),
          ProblemAlert(
            error: state.moreError!,
            onRetry: () => ref.read(historialProvider.notifier).loadMore(),
          ),
        ],
        if (state.hasMore) ...[
          const SizedBox(height: 24),
          Center(
            child: RamButton(
              label: 'Cargar más viajes',
              variant: RamButtonVariant.secondary,
              loading: state.loadingMore,
              onPressed: () => ref.read(historialProvider.notifier).loadMore(),
            ),
          ),
        ],
      ],
    );
  }
}

class _OrderCard extends ConsumerWidget {
  const _OrderCard({required this.orden});

  final OrdenView orden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final info = orderStatusInfo(orden.estado);
    final ready = orden.estado == 'EMITIDA' || orden.estado == 'MODIFICADA';
    final passengers = orden.pasajeros.isEmpty ? 1 : orden.pasajeros.length;
    final hairline = BoxDecoration(
      border: Border(top: BorderSide(color: t.line)),
    );

    void open() {
      // La confirmación parte de esta orden (no la vuelve a pedir).
      ref.read(lastOrderProvider.notifier).save(orden);
      context.go('/confirmacion/${orden.numeroOrden}');
    }

    return Semantics(
      container: true,
      label: 'Orden ${orden.numeroOrden}',
      child: RamCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 12,
              spacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Código de reserva', style: text.bodySmall),
                    Text(
                      orden.pnr == null || orden.pnr!.isEmpty
                          ? 'Pendiente'
                          : orden.pnr!,
                      style: numStyle(
                        text.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      'Orden ${orden.numeroOrden}',
                      style: numStyle(text.bodySmall!),
                    ),
                  ],
                ),
                RamBadge(
                  label: orderStatusLabel(orden.estado),
                  variant: _variant(info.tone),
                  icon: _icon(info.icon),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DecoratedBox(
              decoration: hairline,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    for (final itin in orden.itinerarios)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _Leg(itin: itin),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(info.next, style: text.bodySmall),
                    ),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: hairline,
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 12,
                  spacing: 12,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$passengers '
                          '${passengers == 1 ? 'pasajero' : 'pasajeros'}',
                          style: text.bodySmall,
                        ),
                        MoneyText(
                          amount: orden.total.monto,
                          currency: orden.total.moneda,
                          size: MoneySize.lg,
                        ),
                      ],
                    ),
                    RamButton(
                      label: ready
                          ? 'Ver billetes y comprobante'
                          : 'Ver detalle',
                      variant: ready
                          ? RamButtonVariant.primary
                          : RamButtonVariant.secondary,
                      onPressed: open,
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

class _Leg extends StatelessWidget {
  const _Leg({required this.itin});

  final ItinerarioOrden itin;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 2,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(
              angle: -math.pi / 4,
              child: Icon(LucideIcons.plane, size: 16, color: t.goldText),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${itin.origen} a ${itin.destino}  ',
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextSpan(
                      text: 'Vuelo ${itin.numeroVuelo}',
                      style: numStyle(text.bodySmall!),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Text(formatDay(itin.salida), style: text.bodySmall),
      ],
    );
  }
}
