import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart';
import 'package:ram_alliance_app/features/admin/application/finance_providers.dart';
import 'package:ram_alliance_app/features/admin/domain/finance_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/finance_models.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_dialogs.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_list.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_page.dart';

/// Facturas de vuelos y de experiencias (`AdminInvoicesPage.tsx`): las 50 más
/// recientes con el total de las emitidas y el detalle con sus líneas.
class AdminInvoicesPage extends ConsumerStatefulWidget {
  const AdminInvoicesPage({super.key});

  @override
  ConsumerState<AdminInvoicesPage> createState() => _AdminInvoicesPageState();
}

class _AdminInvoicesPageState extends ConsumerState<AdminInvoicesPage> {
  var _estado = '';
  var _origen = '';

  /// La última lista cargada: se sigue mostrando mientras llega la del nuevo
  /// filtro (como `keepPreviousData` de React Query).
  FacturasPagina? _last;

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(
      adminFacturasProvider((estado: _estado, origen: _origen)),
    );
    _last = query.value ?? _last;
    final data = _last;
    final facturas = data?.items ?? const <Factura>[];
    final text = Theme.of(context).textTheme;
    final t = context.ram;

    final filters = [
      RamDropdown<String>(
        label: 'Estado',
        value: _estado,
        items: const {'': 'Todos', 'EMITIDA': 'Emitida', 'ANULADA': 'Anulada'},
        onChanged: (v) => setState(() => _estado = v),
      ),
      RamDropdown<String>(
        label: 'Origen',
        value: _origen,
        items: const {
          '': 'Todos',
          'ORDEN': 'Vuelo (orden)',
          'EXPERIENCIA': 'Experiencia',
        },
        onChanged: (v) => setState(() => _origen = v),
      ),
    ];
    final total = Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.chrome,
          borderRadius: BorderRadius.circular(RamRadius.xl),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total emitido',
                style: text.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 2),
              if (data == null)
                Text('—', style: ramStyle(20, 26, t.gold, weight: 700))
              else
                MoneyText(
                  amount: data.totalEmitido.monto,
                  currency: data.totalEmitido.moneda,
                  size: MoneySize.xl,
                  color: t.gold,
                ),
            ],
          ),
        ),
      ),
    );

    return AdminPage(
      route: '/admin/facturacion',
      description:
          'Facturas de vuelos y de experiencias, las más recientes '
          'primero.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(RamRadius.xl),
              border: Border.all(color: t.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, c) => c.maxWidth < 640
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          filters[0],
                          const SizedBox(height: 16),
                          filters[1],
                          const SizedBox(height: 16),
                          total,
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(child: filters[0]),
                          const SizedBox(width: 16),
                          Expanded(child: filters[1]),
                          const SizedBox(width: 16),
                          total,
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (query.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProblemAlert(
                error: query.error!,
                onRetry: () => ref.invalidate(adminFacturasProvider),
              ),
            ),
          if (data == null && !query.hasError)
            const ListSkeleton(label: 'Cargando facturas')
          else if (data != null && facturas.isEmpty)
            const EmptyState(
              icon: LucideIcons.receipt,
              title: 'No hay facturas con estos filtros',
              description: 'Cambia el estado o el origen.',
            )
          else if (data != null)
            AdminList<Factura>(
              label: 'Facturas',
              minTableWidth: 820,
              columns: const [
                AdminColumn('Factura', flex: 1.5),
                AdminColumn('Emitida (hora de Ecuador)', flex: 1.6),
                AdminColumn('Origen'),
                AdminColumn('Estado'),
                AdminColumn('Subtotal', end: true),
                AdminColumn('IVA', end: true),
                AdminColumn('Total', end: true),
              ],
              items: facturas,
              cells: (context, f) => [
                _InvoiceLink(factura: f),
                Text(
                  formatAdminDateTime(f.emitidaEn),
                  style: numStyle(text.bodySmall!),
                ),
                Text(origenFacturaLabel(f.origen), style: text.labelLarge),
                _InvoiceStatus(factura: f),
                MoneyText(
                  amount: f.subtotal.monto,
                  currency: f.subtotal.moneda,
                  size: MoneySize.sm,
                ),
                MoneyText(
                  amount: f.iva.monto,
                  currency: f.iva.moneda,
                  size: MoneySize.sm,
                ),
                MoneyText(amount: f.total.monto, currency: f.total.moneda),
              ],
              card: (context, f) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: _InvoiceLink(factura: f)),
                      _InvoiceStatus(factura: f),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${origenFacturaLabel(f.origen)} · '
                    '${formatAdminDateTime(f.emitidaEn)}',
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    children: [
                      LabeledValue(
                        label: 'Subtotal',
                        value: MoneyText(
                          amount: f.subtotal.monto,
                          currency: f.subtotal.moneda,
                          size: MoneySize.sm,
                        ),
                      ),
                      LabeledValue(
                        label: 'IVA',
                        value: MoneyText(
                          amount: f.iva.monto,
                          currency: f.iva.moneda,
                          size: MoneySize.sm,
                        ),
                      ),
                      LabeledValue(
                        label: 'Total',
                        value: MoneyText(
                          amount: f.total.monto,
                          currency: f.total.moneda,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Text(
            'Se muestran las $facturasLimite más recientes. El total emitido '
            'suma solo las facturas emitidas de esta lista.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _InvoiceStatus extends StatelessWidget {
  const _InvoiceStatus({required this.factura});

  final Factura factura;

  @override
  Widget build(BuildContext context) => StatusBadge(
    label: estadoFacturaLabel(factura.estado),
    tone: factura.emitida ? BadgeTone.success : BadgeTone.danger,
  );
}

/// El número de la factura, que abre su detalle.
class _InvoiceLink extends StatelessWidget {
  const _InvoiceLink({required this.factura});

  final Factura factura;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'Ver el detalle de la factura ${factura.numeroFactura}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(RamRadius.lg),
        onTap: () => showAdminDialog<void>(
          context,
          (_) => InvoiceDetailDialog(numero: factura.numeroFactura),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              factura.numeroFactura,
              style: numStyle(text.labelLarge!)
                  .copyWith(decoration: TextDecoration.underline),
            ),
          ),
        ),
      ),
    );
  }
}

/// El detalle de una factura: estado, origen, referencia, líneas y totales.
class InvoiceDetailDialog extends ConsumerWidget {
  const InvoiceDetailDialog({required this.numero, super.key});

  final String numero;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(adminFacturaProvider(numero));
    final f = detail.value;
    final text = Theme.of(context).textTheme;
    final t = context.ram;

    Widget body;
    if (detail.hasError && f == null) {
      body = ProblemAlert(
        error: detail.error!,
        onRetry: () => ref.invalidate(adminFacturaProvider(numero)),
      );
    } else if (f == null) {
      body = const ListSkeleton(label: 'Cargando la factura');
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 32,
            runSpacing: 12,
            children: [
              LabeledValue(
                label: 'Estado',
                value: StatusBadge(
                  label: estadoFacturaLabel(f.estado),
                  tone: f.emitida ? BadgeTone.success : BadgeTone.danger,
                ),
              ),
              LabeledValue.text('Origen', origenFacturaLabel(f.origen)),
              LabeledValue.text(
                'Emitida (Ecuador)',
                formatAdminDateTime(f.emitidaEn),
              ),
              LabeledValue(
                label: 'Referencia',
                value: SelectableText(
                  f.referencia,
                  style: numStyle(text.bodySmall!),
                ),
              ),
            ],
          ),
          DetailSection(
            title: 'Líneas',
            child: f.detalles.isEmpty
                ? Text(
                    'Esta factura no tiene líneas registradas.',
                    style: text.bodySmall,
                  )
                : AdminList<FacturaDetalle>(
                    label: 'Líneas de la factura ${f.numeroFactura}',
                    minTableWidth: 560,
                    columns: const [
                      AdminColumn('#', flex: 0.4),
                      AdminColumn('Concepto', flex: 2.4),
                      AdminColumn('Cant.', flex: 0.6, end: true),
                      AdminColumn('P. unitario', end: true),
                      AdminColumn('IVA', end: true),
                      AdminColumn('Total', end: true),
                    ],
                    items: f.detalles,
                    cells: (context, d) => [
                      Text('${d.linea}', style: numStyle(text.bodySmall!)),
                      _LineConcept(d),
                      Text('${d.cantidad}', style: numStyle(text.bodyMedium!)),
                      MoneyText(
                        amount: d.precioUnitario.monto,
                        currency: d.precioUnitario.moneda,
                        size: MoneySize.sm,
                      ),
                      MoneyText(
                        amount: d.iva.monto,
                        currency: d.iva.moneda,
                        size: MoneySize.sm,
                      ),
                      MoneyText(
                        amount: d.total.monto,
                        currency: d.total.moneda,
                        size: MoneySize.sm,
                      ),
                    ],
                    card: (context, d) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _LineConcept(d),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 20,
                          runSpacing: 8,
                          children: [
                            LabeledValue.text('Cant.', '${d.cantidad}'),
                            LabeledValue(
                              label: 'P. unitario',
                              value: MoneyText(
                                amount: d.precioUnitario.monto,
                                currency: d.precioUnitario.moneda,
                                size: MoneySize.sm,
                              ),
                            ),
                            LabeledValue(
                              label: 'IVA',
                              value: MoneyText(
                                amount: d.iva.monto,
                                currency: d.iva.moneda,
                                size: MoneySize.sm,
                              ),
                            ),
                            LabeledValue(
                              label: 'Total',
                              value: MoneyText(
                                amount: d.total.monto,
                                currency: d.total.moneda,
                                size: MoneySize.sm,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Semantics(
                container: true,
                label: 'Totales de la factura',
                child: Column(
                  children: [
                    _TotalRow('Subtotal', f.subtotal),
                    _TotalRow('IVA', f.iva),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: t.line)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: _TotalRow('Total', f.total, strong: true),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return AdminDialogFrame(
      title: 'Factura $numero',
      maxWidth: 760,
      child: body,
    );
  }
}

class _LineConcept extends StatelessWidget {
  const _LineConcept(this.d);

  final FacturaDetalle d;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(d.concepto, style: text.labelLarge),
        Text(tipoLineaLabel(d.tipo), style: text.bodySmall),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow(this.label, this.monto, {this.strong = false});

  final String label;
  final Monto monto;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: strong ? text.labelLarge : text.bodyMedium),
          MoneyText(
            amount: monto.monto,
            currency: monto.moneda,
            size: strong ? MoneySize.lg : MoneySize.md,
          ),
        ],
      ),
    );
  }
}
