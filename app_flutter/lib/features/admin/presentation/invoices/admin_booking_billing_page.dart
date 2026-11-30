import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_date_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/core/widgets/ram_suggest_field.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart';
import 'package:ram_alliance_app/features/admin/application/finance_providers.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_errors.dart';
import 'package:ram_alliance_app/features/admin/domain/finance_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/finance_models.dart';
import 'package:ram_alliance_app/features/admin/domain/reservas_logic.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_list.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_parts.dart';

/// La conciliación solo cubre al socio Booking; los datos cargados no traen el
/// id del socio.
const _partners = [Suggestion('booking', hint: 'Booking')];

/// Conciliación de las ventas de Booking con las facturas que Booking emite
/// (`AdminBookingBillingPage.tsx`). Solo lectura; no es un documento fiscal.
class AdminBookingBillingPage extends ConsumerStatefulWidget {
  const AdminBookingBillingPage({super.key});

  @override
  ConsumerState<AdminBookingBillingPage> createState() =>
      _AdminBookingBillingPageState();
}

class _AdminBookingBillingPageState
    extends ConsumerState<AdminBookingBillingPage> {
  final _partner = TextEditingController();
  late ConciliacionForm _draft;
  late ConciliacionForm _applied;
  var _pagina = 1;

  ConciliacionPagina? _lastList;
  ConciliacionResumen? _lastSummary;

  @override
  void initState() {
    super.initState();
    _draft = ConciliacionForm.currentMonth();
    _applied = _draft;
  }

  @override
  void dispose() {
    _partner.dispose();
    super.dispose();
  }

  void _apply() => setState(() {
    _draft = _draft.copyWith(partnerId: _partner.text);
    _applied = _draft;
    _pagina = 1;
  });

  void _clear() {
    _partner.clear();
    setState(() {
      _draft = ConciliacionForm.currentMonth();
      _applied = _draft;
      _pagina = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(
      adminConciliacionProvider((filters: _applied, pagina: _pagina)),
    );
    final summary = ref.watch(adminConciliacionResumenProvider(_applied));
    _lastList = list.value ?? _lastList;
    _lastSummary = summary.value ?? _lastSummary;
    final data = _lastList;
    final resumen = _lastSummary;
    final items = data?.items ?? const <ConciliacionItem>[];
    final text = Theme.of(context).textTheme;
    final active = activeConciliacionFilters(toConciliacionFilters(_applied));

    return AdminPage(
      route: '/admin/facturacion-booking',
      description:
          'Compara las ventas de Booking con las facturas que '
          'Booking emite.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminNote.text(
            'Vista de conciliación: no es un documento fiscal. Las facturas '
            'las emite Booking (IVA 15 % incluido); aquí se comparan sus '
            'importes con los nuestros. Los días se cuentan en hora de '
            'Ecuador.',
          ),
          FilterPanel(
            defaultOpen: true,
            activeCount: active,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResponsiveGrid(
                  minTileWidth: 230,
                  maxColumns: 4,
                  children: [
                    RamDateField(
                      fieldKey: const ValueKey('conc-desde'),
                      label: 'Desde (hora de Ecuador)',
                      value: _draft.desde,
                      max: _draft.hasta.isEmpty ? null : _draft.hasta,
                      onChanged: (v) =>
                          setState(() => _draft = _draft.copyWith(desde: v)),
                    ),
                    RamDateField(
                      fieldKey: const ValueKey('conc-hasta'),
                      label: 'Hasta (hora de Ecuador)',
                      value: _draft.hasta,
                      min: _draft.desde.isEmpty ? null : _draft.desde,
                      onChanged: (v) =>
                          setState(() => _draft = _draft.copyWith(hasta: v)),
                    ),
                    RamSuggestField(
                      fieldKey: const ValueKey('conc-socio'),
                      label: 'Socio',
                      hint: 'Nombre del socio',
                      helper: 'Déjalo vacío para ver todos los socios.',
                      maxLength: 60,
                      controller: _partner,
                      suggestions: _partners,
                    ),
                    RamDropdown<String>(
                      label: 'Estado',
                      value: _draft.estado,
                      items: {
                        '': 'Todos',
                        for (final s in estadosReserva)
                          s: bookingStatusLabel(s),
                      },
                      onChanged: (v) =>
                          setState(() => _draft = _draft.copyWith(estado: v)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LabeledCheckbox(
                  key: const ValueKey('conc-solo-alertas'),
                  label: 'Solo con IVA descuadrado',
                  value: _draft.soloAlertas,
                  onChanged: (v) =>
                      setState(() => _draft = _draft.copyWith(soloAlertas: v)),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    RamButton(label: 'Buscar', onPressed: _apply),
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
          if (resumen != null && resumen.truncado)
            AdminNote.text(
              'El resumen se calculó con las primeras 5000 ventas del '
              'periodo. Conviene acotar las fechas.',
              icon: LucideIcons.triangleAlert,
              tone: BadgeTone.warning,
              live: true,
            ),
          if (summary.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProblemAlert(
                error: summary.error!,
                onRetry: () => ref.invalidate(adminConciliacionResumenProvider),
              ),
            ),
          if (resumen == null && !summary.hasError)
            const ListSkeleton(label: 'Cargando totales')
          else if (resumen != null) ...[
            _Totals(resumen: resumen),
            if (resumen.dias.isNotEmpty) ...[
              const SizedBox(height: 20),
              _DailySummary(resumen: resumen),
            ],
          ],
          const SizedBox(height: 20),
          CsvExportBar(
            note:
                'El CSV usa los filtros aplicados (sin paginar, hasta 5000 '
                'ventas, las más antiguas primero).',
            filenamePrefix: 'facturacion-booking',
            errorContext: AdminContext.exportarConciliacion,
            fetch: () => ref
                .read(financeRepositoryProvider)
                .exportarConciliacionCsv(toConciliacionFilters(_applied)),
          ),
          if (list.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProblemAlert(
                error: list.error!,
                onRetry: () => ref.invalidate(adminConciliacionProvider),
              ),
            ),
          if (data == null && !list.hasError)
            const ListSkeleton(label: 'Cargando ventas')
          else if (data != null && items.isEmpty)
            const EmptyState(
              icon: LucideIcons.receipt,
              title: 'No hay ventas de Booking con estos filtros',
              description:
                  'Amplía las fechas o quita el filtro de socio o de IVA.',
            )
          else if (data != null) ...[
            AdminList<ConciliacionItem>(
              label: 'Ventas de Booking como líneas de factura',
              minTableWidth: 1400,
              columns: const [
                AdminColumn('Fecha', flex: 1.1),
                AdminColumn('PNR', flex: 0.9),
                AdminColumn('Orden del socio', flex: 1.4),
                AdminColumn('Pago', flex: 1.7),
                AdminColumn('Estado', flex: 1.3),
                AdminColumn('Base', end: true),
                AdminColumn('IVA', flex: 1.8, end: true),
                AdminColumn('IVA según Booking', flex: 1.1, end: true),
                AdminColumn('Total', end: true),
                AdminColumn('Nota de crédito', flex: 1.5),
              ],
              items: items,
              cells: (context, i) => [
                Text(i.fecha, style: numStyle(text.bodySmall!)),
                Text(i.pnr, style: numStyle(text.labelLarge!)),
                Text(i.partnerOrderId ?? '—', style: numStyle(text.bodySmall!)),
                Text(i.paymentReference, style: numStyle(text.bodySmall!)),
                _SaleStatus(estado: i.estado),
                _money(i.base, i.moneda),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _money(i.iva, i.moneda),
                    if (i.ivaAlerta) _IvaAlert(item: i),
                  ],
                ),
                _money(i.ivaSegunBooking, i.moneda),
                _money(i.total, i.moneda, strong: true),
                _CreditNote(item: i),
              ],
              card: (context, i) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(i.pnr, style: numStyle(text.titleMedium!)),
                      const SizedBox(width: 8),
                      _SaleStatus(estado: i.estado),
                      const Spacer(),
                      Text(i.fecha, style: numStyle(text.bodySmall!)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Orden ${i.partnerOrderId ?? '—'}',
                    style: numStyle(text.bodySmall!),
                  ),
                  Text(
                    'Pago ${i.paymentReference}',
                    style: numStyle(text.bodySmall!),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 20,
                    runSpacing: 8,
                    children: [
                      LabeledValue(
                        label: 'Base',
                        value: _money(i.base, i.moneda),
                      ),
                      LabeledValue(
                        label: 'IVA',
                        value: _money(i.iva, i.moneda),
                      ),
                      LabeledValue(
                        label: 'IVA según Booking',
                        value: _money(i.ivaSegunBooking, i.moneda),
                      ),
                      LabeledValue(
                        label: 'Total',
                        value: _money(i.total, i.moneda, strong: true),
                      ),
                    ],
                  ),
                  if (i.ivaAlerta) _IvaAlert(item: i),
                  if (i.notaCredito != null) ...[
                    const SizedBox(height: 8),
                    _CreditNote(item: i),
                  ],
                ],
              ),
            ),
            PaginationBar(
              label: 'Paginación de ventas',
              summary:
                  '${data.total} venta(s) · página ${data.pagina} de '
                  '${data.totalPaginas}',
              canPrevious: _pagina > 1 && !list.isLoading,
              canNext: _pagina < data.totalPaginas && !list.isLoading,
              onPrevious: () => setState(() => _pagina = _pagina - 1),
              onNext: () => setState(() => _pagina = _pagina + 1),
            ),
          ],
        ],
      ),
    );
  }
}

Widget _money(String? amount, String currency, {bool strong = false}) =>
    amount == null
    ? const Text('—')
    : MoneyText(
        amount: amount,
        currency: currency,
        size: strong ? MoneySize.md : MoneySize.sm,
      );

class _SaleStatus extends StatelessWidget {
  const _SaleStatus({required this.estado});

  final String estado;

  @override
  Widget build(BuildContext context) => StatusBadge(
    label: bookingStatusLabel(estado),
    tone: estado == 'CANCELLED' ? BadgeTone.danger : BadgeTone.success,
  );
}

/// «IVA no cuadra»: nuestro IVA, el esperado y el que calcularía Booking.
class _IvaAlert extends StatelessWidget {
  const _IvaAlert({required this.item});

  final ConciliacionItem item;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.warningSoft,
            borderRadius: BorderRadius.circular(RamRadius.lg),
            border: Border.all(color: t.warning),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.triangleAlert, size: 12, color: t.warning),
                    const SizedBox(width: 4),
                    Text(
                      'IVA no cuadra',
                      style: ramStyle(12, 16, t.warning, weight: 700),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  ivaAlertaDetalle(item),
                  style: text.bodySmall?.copyWith(color: t.warning),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreditNote extends StatelessWidget {
  const _CreditNote({required this.item});

  final ConciliacionItem item;

  @override
  Widget build(BuildContext context) {
    final nc = item.notaCredito;
    if (nc == null) return const Text('—');
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          nc.numero,
          style: numStyle(text.labelLarge!).copyWith(color: t.danger),
        ),
        Text('Reembolso ${nc.reembolso}', style: text.bodySmall),
        Text('Penalidad ${nc.penalidad}', style: text.bodySmall),
      ],
    );
  }
}

/// Las tarjetas de totales del periodo.
class _Totals extends StatelessWidget {
  const _Totals({required this.resumen});

  final ConciliacionResumen resumen;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final tot = resumen.total;
    final m = resumen.moneda;
    Widget money(String v, {Color? color}) =>
        MoneyText(amount: v, currency: m, size: MoneySize.lg, color: color);
    return Semantics(
      container: true,
      label: 'Totales del periodo',
      child: ResponsiveGrid(
        minTileWidth: 170,
        spacing: 12,
        children: [
          KpiTile(label: 'Ventas', value: Text('${tot.ventas}')),
          KpiTile(label: 'Base', value: money(tot.base)),
          KpiTile(label: 'IVA', value: money(tot.iva)),
          KpiTile(label: 'Total cobrado', value: money(tot.total)),
          KpiTile(label: 'Reembolsos', value: money(tot.reembolsos)),
          KpiTile(label: 'Penalidades', value: money(tot.penalidades)),
          KpiTile(
            label: 'Equipaje + cambios de fecha',
            value: money(equipajeYCambios(tot)),
          ),
          KpiTile(
            label: 'Neto',
            background: t.chrome,
            labelColor: Colors.white.withValues(alpha: 0.75),
            value: money(tot.neto, color: t.gold),
          ),
          KpiTile(
            label: 'Alertas de IVA',
            background: tot.alertasIva > 0 ? t.warningSoft : null,
            color: tot.alertasIva > 0 ? t.warning : null,
            value: Text('${tot.alertasIva}'),
            note: tot.alertasIva > 0 ? 'Revisa las ventas marcadas' : null,
          ),
        ],
      ),
    );
  }
}

/// El resumen por día de Ecuador.
class _DailySummary extends StatelessWidget {
  const _DailySummary({required this.resumen});

  final ConciliacionResumen resumen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final m = resumen.moneda;
    final t = context.ram;
    Widget alerts(int n) => Text(
      '$n',
      style: n > 0
          ? text.labelLarge?.copyWith(color: t.warning)
          : text.bodyMedium,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Semantics(
            header: true,
            child: Text('Resumen por día de Ecuador', style: text.titleSmall),
          ),
        ),
        AdminList<ConciliacionDia>(
          label: 'Resumen por día de Ecuador',
          minTableWidth: 860,
          columns: const [
            AdminColumn('Día'),
            AdminColumn('Ventas', flex: 0.7, end: true),
            AdminColumn('Base', end: true),
            AdminColumn('IVA', end: true),
            AdminColumn('Total', end: true),
            AdminColumn('Cancelaciones', end: true),
            AdminColumn('Reembolsos', end: true),
            AdminColumn('Neto', end: true),
            AdminColumn('Alertas', flex: 0.7, end: true),
          ],
          items: resumen.dias,
          cells: (context, d) => [
            Text(d.fecha, style: numStyle(text.labelLarge!)),
            Text('${d.totales.ventas}', style: numStyle(text.bodyMedium!)),
            _money(d.totales.base, m),
            _money(d.totales.iva, m),
            _money(d.totales.total, m),
            Text(
              '${d.totales.cancelaciones}',
              style: numStyle(text.bodyMedium!),
            ),
            _money(d.totales.reembolsos, m),
            _money(d.totales.neto, m, strong: true),
            alerts(d.totales.alertasIva),
          ],
          card: (context, d) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(d.fecha, style: numStyle(text.titleSmall!)),
                  const Spacer(),
                  Text('${d.totales.ventas} venta(s)', style: text.bodySmall),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 20,
                runSpacing: 8,
                children: [
                  LabeledValue(label: 'Base', value: _money(d.totales.base, m)),
                  LabeledValue(label: 'IVA', value: _money(d.totales.iva, m)),
                  LabeledValue(
                    label: 'Total',
                    value: _money(d.totales.total, m),
                  ),
                  LabeledValue.text(
                    'Cancelaciones',
                    '${d.totales.cancelaciones}',
                  ),
                  LabeledValue(
                    label: 'Reembolsos',
                    value: _money(d.totales.reembolsos, m),
                  ),
                  LabeledValue(
                    label: 'Neto',
                    value: _money(d.totales.neto, m, strong: true),
                  ),
                  LabeledValue(
                    label: 'Alertas',
                    value: alerts(d.totales.alertasIva),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
