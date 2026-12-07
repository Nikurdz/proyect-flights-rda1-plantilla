import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/form_row.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_date_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/core/widgets/ram_suggest_field.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart';
import 'package:ram_alliance_app/core/widgets/ticket_qr.dart';
import 'package:ram_alliance_app/features/admin/application/admin_providers.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_models.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_dialogs.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_list.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_page.dart';

const _statuses = [
  'EMITIDA',
  'PAGADA',
  'PENDIENTE_PAGO',
  'FALLIDA_COMPENSADA',
  'EXPIRADA',
  'COMPLETADA',
  'REEMBOLSADA',
];

/// Todas las compras de la web y de los socios (`AdminOrdersPage.tsx`), con
/// filtros, «Cargar más» por cursor y el detalle de cada orden.
class AdminOrdersPage extends ConsumerStatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  ConsumerState<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends ConsumerState<AdminOrdersPage> {
  final _numero = TextEditingController();
  final _pnr = TextEditingController();
  var _estado = '';
  var _desde = '';
  var _hasta = '';

  @override
  void dispose() {
    _numero.dispose();
    _pnr.dispose();
    super.dispose();
  }

  void _apply() {
    final filters = <String, String>{
      if (_estado.isNotEmpty) 'estado': _estado,
      if (_numero.text.trim().isNotEmpty) 'numero': _numero.text.trim(),
      if (_pnr.text.trim().isNotEmpty) 'pnr': _pnr.text.trim(),
      if (_desde.isNotEmpty) 'desde': _desde,
      if (_hasta.isNotEmpty) 'hasta': _hasta,
    };
    ref.read(adminOrdersFiltersProvider.notifier).apply(filters);
  }

  void _clear() {
    setState(() {
      _estado = '';
      _desde = '';
      _hasta = '';
      _numero.clear();
      _pnr.clear();
    });
    ref.read(adminOrdersFiltersProvider.notifier).apply(const {});
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(adminOrdersFiltersProvider);
    final orders = ref.watch(adminOrdersProvider);
    final state = orders.value;
    final items = state?.items ?? const <AdminOrden>[];
    return AdminPage(
      route: '/admin/ordenes',
      description:
          'Todas las compras de la web y de los socios. Abre una orden para ver '
          'pasajeros, billetes y su historial.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilterPanel(
            activeCount: filters.length,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FormRow(
                  breakpoint: 560,
                  children: [
                    RamDropdown<String>(
                      label: 'Estado',
                      value: _estado,
                      items: {
                        '': 'Todos',
                        for (final s in _statuses) s: orderStatusLabel(s),
                      },
                      onChanged: (v) => setState(() => _estado = v),
                    ),
                    RamSuggestField(
                      fieldKey: const ValueKey('orders-numero'),
                      label: 'N.º de orden',
                      hint: 'Ej. ORD-2026-0001',
                      controller: _numero,
                      suggestions: [
                        for (final o in items)
                          Suggestion(o.orden.numeroOrden, hint: o.orden.pnr),
                      ],
                    ),
                    RamSuggestField(
                      fieldKey: const ValueKey('orders-pnr'),
                      label: 'Código de reserva',
                      hint: 'Ej. ABC123',
                      maxLength: 6,
                      controller: _pnr,
                      suggestions: [
                        for (final o in items)
                          if (o.orden.pnr != null && o.orden.pnr!.isNotEmpty)
                            Suggestion(o.orden.pnr!, hint: o.orden.numeroOrden),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FormRow(
                  breakpoint: 560,
                  children: [
                    RamDateField(
                      label: 'Desde (hora de Ecuador)',
                      value: _desde,
                      max: _hasta.isEmpty ? null : _hasta,
                      onChanged: (v) => setState(() => _desde = v),
                    ),
                    RamDateField(
                      label: 'Hasta (hora de Ecuador)',
                      value: _hasta,
                      min: _desde.isEmpty ? null : _desde,
                      onChanged: (v) => setState(() => _hasta = v),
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
          if (orders.hasError && state == null)
            ProblemAlert(
              error: orders.error!,
              onRetry: () => ref.invalidate(adminOrdersProvider),
            )
          else if (state == null)
            const ListSkeleton(label: 'Cargando órdenes')
          else if (items.isEmpty)
            const _Empty()
          else ...[
            AdminList<AdminOrden>(
              label: 'Órdenes de compra',
              minTableWidth: 720,
              columns: const [
                AdminColumn('Orden', flex: 2),
                AdminColumn('Reserva'),
                AdminColumn('Estado', flex: 2),
                AdminColumn('Comprador'),
                AdminColumn('Fecha (hora de Ecuador)', flex: 2),
                AdminColumn('Total', end: true),
              ],
              items: items,
              cells: (context, o) => [
                _OrderLink(order: o),
                Text(o.orden.pnr ?? '—', style: numStyle(const TextStyle())),
                StatusBadge.order(o.orden.estado),
                Text(_buyer(o)),
                Text(formatAdminDateTime(o.orden.creadaEn)),
                MoneyText(
                  amount: o.orden.total.monto,
                  currency: o.orden.total.moneda,
                ),
              ],
              card: (context, o) => _OrderCard(order: o),
            ),
            if (state.moreError != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: ProblemAlert(
                  error: state.moreError!,
                  onRetry: () =>
                      ref.read(adminOrdersProvider.notifier).loadMore(),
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
                        ref.read(adminOrdersProvider.notifier).loadMore(),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

String _buyer(AdminOrden o) =>
    o.comprador == 'cliente' ? 'Cliente' : 'Invitado';

void _openOrder(BuildContext context, AdminOrden order) =>
    showAdminDialog<void>(context, (_) => OrderDetailDialog(order: order));

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => const EmptyState(
    icon: LucideIcons.receipt,
    title: 'No hay órdenes con estos filtros',
    description: 'Prueba con otro estado o amplía el rango de fechas.',
  );
}

class _OrderLink extends StatelessWidget {
  const _OrderLink({required this.order});

  final AdminOrden order;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => _openOrder(context, order),
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 44),
      alignment: Alignment.centerLeft,
    ),
    child: Text(
      order.orden.numeroOrden,
      style: numStyle(ramStyle(RamType.small, 20, context.ram.ink, weight: 600))
          .copyWith(decoration: TextDecoration.underline),
    ),
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final AdminOrden order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final o = order.orden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _OrderLink(order: order)),
            StatusBadge.order(o.estado),
          ],
        ),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            LabeledValue.text('Reserva', o.pnr ?? '—', mono: true),
            LabeledValue.text('Comprador', _buyer(order)),
            LabeledValue(
              label: 'Total',
              value: MoneyText(amount: o.total.monto, currency: o.total.moneda),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(formatAdminDateTime(o.creadaEn), style: text.bodySmall),
      ],
    );
  }
}

/// El detalle de una orden: contacto, pago, itinerario, pasajeros con su QR y
/// asientos, e historial.
class OrderDetailDialog extends StatelessWidget {
  const OrderDetailDialog({required this.order, super.key});

  final AdminOrden order;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final o = order.orden;
    final pago = order.pago;
    final compact = context.screenSize == ScreenSize.compact;
    return AdminDialogFrame(
      title: 'Orden ${o.numeroOrden}',
      maxWidth: 720,
      actions: [
        RamButton(
          label: 'Cerrar',
          variant: RamButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 32,
            runSpacing: 12,
            children: [
              LabeledValue(
                label: 'Estado',
                value: Text(orderStatusLabel(o.estado)),
              ),
              LabeledValue.text('Código de reserva', o.pnr ?? '—', mono: true),
              LabeledValue(
                label: 'Contacto',
                value: Text(
                  [
                    o.contacto?.correo,
                    o.contacto?.telefono,
                  ].whereType<String>().join('\n'),
                ),
              ),
              LabeledValue(
                label: 'Pago',
                value: Text(
                  pago == null
                      ? '—'
                      : '${pago.marca} •••• ${pago.ultimos4 ?? '----'} · '
                            '${pago.cuotas} cuota(s)',
                ),
              ),
            ],
          ),
          DetailSection(
            title: 'Itinerario',
            child: Column(
              children: [
                for (final itin in o.itinerarios)
                  DetailRow(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      runSpacing: 2,
                      children: [
                        Text(
                          '${itin.numeroVuelo} · ${itin.origen} → ${itin.destino}',
                          style: text.labelLarge,
                        ),
                        Text(
                          '${formatAdminDateTime(itin.salida)} · '
                          '${fareFamilyLabel(itin.familia)}',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          DetailSection(
            title: 'Pasajeros',
            child: Column(
              children: [
                for (final p in o.pasajeros)
                  DetailRow(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${p.nombres} ${p.apellidos} '
                                '(${passengerTypeLabel(p.tipo)})',
                                style: text.labelLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Billete: ${p.eTicket ?? 'sin billete'}',
                                style: numStyle(text.bodySmall!),
                              ),
                              if (p.asientos.isNotEmpty)
                                Text(
                                  'Asiento${p.asientos.length > 1 ? 's' : ''}: '
                                  '${p.asientos.map((a) => '${a.numeroVuelo} · ${a.asiento}').join('   ')}',
                                  style: numStyle(text.bodySmall!),
                                ),
                            ],
                          ),
                        ),
                        if (p.qr != null && p.qr!.isNotEmpty && !compact)
                          TicketQr(
                            code: p.qr!,
                            size: 88,
                            passengerName: '${p.nombres} ${p.apellidos}',
                          ),
                      ],
                    ),
                  ),
                if (compact)
                  for (final p in o.pasajeros)
                    if (p.qr != null && p.qr!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Center(
                          child: TicketQr(
                            code: p.qr!,
                            size: 120,
                            passengerName: '${p.nombres} ${p.apellidos}',
                          ),
                        ),
                      ),
              ],
            ),
          ),
          DetailSection(
            title: 'Historial',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final h in order.historial)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text.rich(
                      TextSpan(
                        style: text.bodySmall,
                        children: [
                          TextSpan(text: '${formatAdminDateTime(h.en)} · '),
                          TextSpan(
                            text: orderStatusLabel(h.estado),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          if (h.motivo != null && h.motivo!.isNotEmpty)
                            TextSpan(text: ' · ${h.motivo}'),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
