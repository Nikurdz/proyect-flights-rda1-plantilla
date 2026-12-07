import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/files/save_file.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_date_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/core/widgets/ram_suggest_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart';
import 'package:ram_alliance_app/features/admin/application/admin_providers.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_errors.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_models.dart';
import 'package:ram_alliance_app/features/admin/domain/reservas_logic.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_dialogs.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_list.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_page.dart';

/// Nacionalidades frecuentes (ISO 3166-1 alfa-2); el campo acepta cualquier
/// código de 2 letras.
const _nationalities = [
  Suggestion('EC', hint: 'Ecuador'),
  Suggestion('CO', hint: 'Colombia'),
  Suggestion('PE', hint: 'Perú'),
  Suggestion('US', hint: 'Estados Unidos'),
  Suggestion('ES', hint: 'España'),
  Suggestion('AR', hint: 'Argentina'),
  Suggestion('CL', hint: 'Chile'),
  Suggestion('BR', hint: 'Brasil'),
  Suggestion('PA', hint: 'Panamá'),
  Suggestion('MX', hint: 'México'),
  Suggestion('VE', hint: 'Venezuela'),
];

BadgeTone _statusTone(String status) => switch (status) {
  'CONFIRMED' => BadgeTone.success,
  'CANCELLED' => BadgeTone.danger,
  _ => BadgeTone.neutral,
};

/// Mostrador (`AdminReservationsPage.tsx`): reservas de todos los canales con
/// búsqueda por localizador, orden del socio, pago o documento; check-in y
/// cancelación por el viajero, y exportación a CSV.
class AdminReservationsPage extends ConsumerStatefulWidget {
  const AdminReservationsPage({super.key});

  @override
  ConsumerState<AdminReservationsPage> createState() =>
      _AdminReservationsPageState();
}

class _AdminReservationsPageState extends ConsumerState<AdminReservationsPage> {
  final _pnr = TextEditingController();
  final _partner = TextEditingController();
  final _payment = TextEditingController();
  final _documento = TextEditingController();
  final _nacionalidad = TextEditingController(text: 'EC');
  var _canal = '';
  var _tipoDocumento = 'NATIONAL_ID';
  var _estado = '';
  var _desde = '';
  var _hasta = '';
  var _exporting = false;
  Object? _exportError;

  @override
  void dispose() {
    _pnr.dispose();
    _partner.dispose();
    _payment.dispose();
    _documento.dispose();
    _nacionalidad.dispose();
    super.dispose();
  }

  ReservasSearchForm get _form => ReservasSearchForm(
    pnr: _pnr.text,
    partnerOrderId: _partner.text,
    paymentReference: _payment.text,
    canal: _canal,
    documento: _documento.text,
    tipoDocumento: _tipoDocumento,
    nacionalidad: _nacionalidad.text,
    estado: _estado,
    desde: _desde,
    hasta: _hasta,
  );

  void _apply() {
    ref.read(adminReservasPageProvider.notifier).go(1);
    ref
        .read(adminReservasFiltersProvider.notifier)
        .apply(toReservasFilters(_form));
  }

  void _clear() {
    setState(() {
      _canal = '';
      _tipoDocumento = 'NATIONAL_ID';
      _estado = '';
      _desde = '';
      _hasta = '';
      _pnr.clear();
      _partner.clear();
      _payment.clear();
      _documento.clear();
      _nacionalidad.text = 'EC';
    });
    ref.read(adminReservasPageProvider.notifier).go(1);
    ref.read(adminReservasFiltersProvider.notifier).apply(const {});
  }

  Future<void> _export() async {
    setState(() {
      _exporting = true;
      _exportError = null;
    });
    try {
      final filters = ref.read(adminReservasFiltersProvider);
      final csv = await ref
          .read(adminRepositoryProvider)
          .exportarReservasCsv(filters);
      final now = DateTime.now().toUtc().toIso8601String().substring(0, 10);
      final saved = await ref
          .read(fileSaverProvider)
          .saveText(filename: 'reservas-$now.csv', content: csv);
      if (!mounted) return;
      showAdminToast(
        context,
        saved.shared
            ? 'Listo para compartir ${saved.name}.'
            : saved.location != null
            ? 'Guardado en ${saved.location}.'
            : 'Descargado ${saved.name}.',
      );
    } on Object catch (error) {
      if (mounted) setState(() => _exportError = error);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(adminReservasFiltersProvider);
    final reservas = ref.watch(adminReservasProvider);
    final data = reservas.value;
    final items = data?.items ?? const <AdminReserva>[];
    final shared = sharedTravellers(items);
    final text = Theme.of(context).textTheme;
    final t = context.ram;

    return AdminPage(
      route: '/admin/reservas',
      description:
          'Reservas de todos los canales. Busca por localizador, orden del '
          'socio, referencia de pago o documento del pasajero; haz check-in o '
          'cancela por el viajero. Las horas se muestran en hora de Ecuador.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilterPanel(
            defaultOpen: true,
            activeCount: filters.length,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResponsiveGrid(
                  minTileWidth: 230,
                  maxColumns: 4,
                  children: [
                    RamSuggestField(
                      fieldKey: const ValueKey('res-pnr'),
                      label: 'Localizador (PNR)',
                      hint: 'Ej. ABC123',
                      maxLength: 6,
                      controller: _pnr,
                      suggestions: [
                        for (final r in items)
                          Suggestion(r.pnr, hint: r.socio?.partnerOrderId),
                      ],
                    ),
                    RamSuggestField(
                      label: 'Orden del socio',
                      hint: 'Número de orden del socio',
                      controller: _partner,
                      suggestions: uniqueSuggestions([
                        for (final r in items) r.socio?.partnerOrderId,
                      ]),
                    ),
                    RamSuggestField(
                      label: 'Referencia de pago',
                      hint: 'Referencia del pago',
                      controller: _payment,
                      suggestions: uniqueSuggestions([
                        for (final r in items) r.paymentReference,
                      ]),
                    ),
                    RamDropdown<String>(
                      label: 'Canal',
                      value: _canal,
                      items: const {
                        '': 'Todos',
                        'SOCIO': 'Socio (Booking)',
                        'DIRECTO': 'Directo (web)',
                      },
                      onChanged: (v) => setState(() => _canal = v),
                    ),
                    RamDropdown<String>(
                      label: 'Tipo de documento',
                      value: _tipoDocumento,
                      items: documentTypeLabels,
                      onChanged: (v) => setState(() => _tipoDocumento = v),
                    ),
                    RamTextField(
                      fieldKey: const ValueKey('res-documento'),
                      label: 'Documento del pasajero',
                      controller: _documento,
                    ),
                    RamSuggestField(
                      label: 'Nacionalidad',
                      hint: 'Ej. EC',
                      maxLength: 2,
                      controller: _nacionalidad,
                      textCapitalization: TextCapitalization.characters,
                      suggestions: _nationalities,
                    ),
                    RamDropdown<String>(
                      label: 'Estado',
                      value: _estado,
                      items: {
                        '': 'Todos',
                        for (final s in estadosReserva)
                          s: bookingStatusLabel(s),
                      },
                      onChanged: (v) => setState(() => _estado = v),
                    ),
                    RamDateField(
                      label: 'Creadas desde (día UTC)',
                      value: _desde,
                      max: _hasta.isEmpty ? null : _hasta,
                      onChanged: (v) => setState(() => _desde = v),
                    ),
                    RamDateField(
                      label: 'Creadas hasta (día UTC)',
                      value: _hasta,
                      min: _desde.isEmpty ? null : _desde,
                      onChanged: (v) => setState(() => _hasta = v),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Estas fechas se cuentan en UTC, 5 horas por delante de '
                  'Ecuador: una reserva hecha después de las 19:00 en Ecuador '
                  'cuenta como del día siguiente.',
                  style: text.bodySmall,
                ),
                const SizedBox(height: 16),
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
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Text(
                    'El CSV usa los filtros aplicados (sin paginar, hasta 5000 '
                    'reservas) y no incluye datos de pasajeros.',
                    style: text.bodySmall,
                  ),
                ),
                RamButton(
                  label: 'Exportar CSV',
                  icon: LucideIcons.download,
                  variant: RamButtonVariant.secondary,
                  loading: _exporting,
                  onPressed: _export,
                ),
              ],
            ),
          ),
          if (_exportError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProblemAlert(
                error: _exportError!,
                message: adminErrorMessage(
                  _exportError,
                  AdminContext.exportarReservas,
                ),
              ),
            ),
          if (reservas.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProblemAlert(
                error: reservas.error!,
                onRetry: () => ref.invalidate(adminReservasProvider),
              ),
            ),
          if (shared.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.goldSoft,
                  borderRadius: BorderRadius.circular(RamRadius.xl),
                  border: Border.all(color: t.line),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final s in shared)
                          Text.rich(
                            TextSpan(
                              style: text.bodySmall?.copyWith(color: t.ink),
                              children: [
                                const TextSpan(
                                  text: 'Mismo pasajero: ',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text:
                                      '${s.nombre} (${documentTypeLabel(s.tipoDocumento)} '
                                      '${maskDocument(s.documento)}) tiene '
                                      '${s.bookingIds.length} reservas '
                                      '(${s.pnrs.join(', ')}) con un único '
                                      'identificador de pasajero ${s.travellerId}.',
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (data == null && !reservas.hasError)
            const ListSkeleton(label: 'Cargando reservas')
          else if (data != null && items.isEmpty)
            const EmptyState(
              icon: LucideIcons.ticket,
              title: 'No hay reservas con estos filtros',
              description: 'Quita algún filtro o revisa el localizador.',
            )
          else if (data != null) ...[
            AdminList<AdminReserva>(
              label: 'Reservas de todos los canales',
              minTableWidth: 1100,
              columns: const [
                AdminColumn('Reserva', flex: 1.4),
                AdminColumn('Canal / orden del socio', flex: 1.4),
                AdminColumn('Importes / pago', flex: 1.6),
                AdminColumn('Vuelos', flex: 1.6),
                AdminColumn('Pasajeros, asientos', flex: 2),
                AdminColumn('Check-in', flex: 1.2),
                AdminColumn('Acciones', end: true),
              ],
              items: items,
              cells: (context, b) => [
                _ReservaCell(b),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(canalLabel(b.canal), style: text.labelLarge),
                    Text(
                      b.socio?.partnerOrderId ?? '—',
                      style: numStyle(text.bodySmall!),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ImportesCompactos(booking: b),
                    Text(b.paymentReference, style: numStyle(text.bodySmall!)),
                  ],
                ),
                _VuelosCell(b),
                _PassengerList(booking: b, sharedIds: sharedIdsOf(b, shared)),
                _CheckInBadge(booking: b),
                RamButton(
                  label: 'Detalle',
                  variant: RamButtonVariant.secondary,
                  onPressed: () => _open(context, b),
                ),
              ],
              card: (context, b) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ReservaCell(b),
                  const SizedBox(height: 10),
                  _ImportesCompactos(booking: b),
                  const SizedBox(height: 10),
                  _VuelosCell(b),
                  const SizedBox(height: 10),
                  _PassengerList(booking: b, sharedIds: sharedIdsOf(b, shared)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _CheckInBadge(booking: b),
                      const Spacer(),
                      RamButton(
                        label: 'Detalle',
                        variant: RamButtonVariant.secondary,
                        onPressed: () => _open(context, b),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Semantics(
                container: true,
                label: 'Paginación de reservas',
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Text(
                      '${data.total} reserva(s) · página ${data.pagina} de '
                      '${data.totalPaginas}',
                      style: text.bodySmall,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RamButton(
                          label: 'Anterior',
                          variant: RamButtonVariant.secondary,
                          onPressed: data.pagina <= 1 || reservas.isLoading
                              ? null
                              : () => ref
                                    .read(adminReservasPageProvider.notifier)
                                    .go(data.pagina - 1),
                        ),
                        const SizedBox(width: 8),
                        RamButton(
                          label: 'Siguiente',
                          variant: RamButtonVariant.secondary,
                          onPressed:
                              data.pagina >= data.totalPaginas ||
                                  reservas.isLoading
                              ? null
                              : () => ref
                                    .read(adminReservasPageProvider.notifier)
                                    .go(data.pagina + 1),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _open(BuildContext context, AdminReserva b) => showAdminDialog<void>(
    context,
    (_) => ReservationDetailDialog(bookingId: b.bookingId, pnr: b.pnr),
  );
}

class _ReservaCell extends StatelessWidget {
  const _ReservaCell(this.b);

  final AdminReserva b;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(b.pnr, style: numStyle(text.titleMedium!)),
        const SizedBox(height: 4),
        StatusBadge(
          label: bookingStatusLabel(b.status),
          tone: _statusTone(b.status),
        ),
        const SizedBox(height: 4),
        Text(formatAdminDateTime(b.creadaEn), style: numStyle(text.bodySmall!)),
      ],
    );
  }
}

class _VuelosCell extends StatelessWidget {
  const _VuelosCell(this.b);

  final AdminReserva b;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final v in b.vuelos)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: v.codigoVuelo,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' ${v.origen} → ${v.destino}'),
                    ],
                  ),
                  style: text.bodySmall?.copyWith(color: context.ram.ink),
                ),
                Text(
                  formatAdminDateTime(v.salida),
                  style: numStyle(text.bodySmall!),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CheckInBadge extends StatelessWidget {
  const _CheckInBadge({required this.booking});

  final AdminReserva booking;

  @override
  Widget build(BuildContext context) {
    final state = checkInState(booking);
    return StatusBadge(
      label: checkInLabels[state]!,
      tone: switch (state) {
        CheckInState.completo => BadgeTone.success,
        CheckInState.parcial => BadgeTone.warning,
        CheckInState.pendiente => BadgeTone.neutral,
      },
    );
  }
}

/// Desglose compacto para la lista: base + impuestos = total, y lo que devolvió
/// una cancelación.
class _ImportesCompactos extends StatelessWidget {
  const _ImportesCompactos({required this.booking});

  final AdminReserva booking;

  @override
  Widget build(BuildContext context) {
    final i = importesOf(booking);
    final text = Theme.of(context).textTheme;
    final t = context.ram;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MoneyText(amount: i.total, currency: i.moneda),
        if (i.base != null || i.impuestos != null)
          Text(
            'Base ${i.base ?? '—'} · Imp. ${i.impuestos ?? '—'}',
            style: text.bodySmall,
          ),
        if (isCancelled(booking) &&
            (i.reembolso != null || i.penalidad != null))
          Text(
            'Reemb. ${i.reembolso ?? '—'} · Pen. ${i.penalidad ?? '—'}',
            style: text.bodySmall?.copyWith(color: t.danger),
          ),
      ],
    );
  }
}

class _PassengerList extends StatelessWidget {
  const _PassengerList({required this.booking, required this.sharedIds});

  final AdminReserva booking;
  final Set<String> sharedIds;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final codes = flightCodesOf(booking);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final p in booking.pasajeros)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(p.nombre, style: text.labelLarge),
                    Text(
                      '${documentTypeLabel(p.tipoDocumento)} '
                      '${maskDocument(p.documento)}',
                      style: numStyle(text.bodySmall!),
                    ),
                    if (sharedIds.contains(p.travellerId))
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: t.goldSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.users,
                                size: 12,
                                color: t.goldText,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Mismo pasajero',
                                style: ramStyle(
                                  12,
                                  16,
                                  t.goldText,
                                  weight: 600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                Text(
                  '${seatsText(p, codes)} · '
                  '${p.checkIn ? 'check-in hecho' : 'sin check-in'}',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// El detalle de una reserva con las acciones de mostrador.
class ReservationDetailDialog extends ConsumerStatefulWidget {
  const ReservationDetailDialog({
    required this.bookingId,
    required this.pnr,
    super.key,
  });

  final String bookingId;
  final String pnr;

  @override
  ConsumerState<ReservationDetailDialog> createState() =>
      _ReservationDetailDialogState();
}

class _ReservationDetailDialogState
    extends ConsumerState<ReservationDetailDialog> {
  var _checkingIn = false;
  var _quoting = false;
  Object? _checkInError;
  Object? _quoteError;
  CotizacionCancelacion? _quote;

  bool get _busy => _checkingIn || _quoting;

  void _refresh() {
    ref
      ..invalidate(adminReservaProvider(widget.bookingId))
      ..invalidate(adminReservasProvider)
      ..invalidate(adminOrdersProvider);
  }

  Future<void> _checkIn() async {
    setState(() {
      _checkingIn = true;
      _checkInError = null;
      _quoteError = null;
      _quote = null;
    });
    try {
      final r = await ref
          .read(adminRepositoryProvider)
          .checkIn(widget.bookingId);
      _refresh();
      if (mounted) {
        showAdminToast(context, 'Check-in hecho: ${r.pasajeros} pasajero(s).');
      }
    } on Object catch (error) {
      if (mounted) setState(() => _checkInError = error);
    } finally {
      if (mounted) setState(() => _checkingIn = false);
    }
  }

  Future<void> _quoteCancellation() async {
    setState(() {
      _quoting = true;
      _checkInError = null;
      _quoteError = null;
      _quote = null;
    });
    try {
      final q = await ref
          .read(adminRepositoryProvider)
          .cotizarCancelacion(widget.bookingId);
      if (mounted) setState(() => _quote = q);
    } on Object catch (error) {
      if (mounted) setState(() => _quoteError = error);
    } finally {
      if (mounted) setState(() => _quoting = false);
    }
  }

  Future<void> _cancel(AdminReserva booking) async {
    final quote = _quote;
    if (quote == null) return;
    late final CancelacionResultado result;
    final done = await showAdminConfirm(
      context,
      title: 'Cancelar la reserva ${booking.pnr}',
      confirmLabel: 'Sí, cancelar reserva',
      destructive: true,
      errorContext: AdminContext.cancelarReserva,
      body: Text(
        'Se reembolsa ${quote.refundAmount} ${quote.currency} y se cobra una '
        'penalidad de ${quote.penaltyAmount} ${quote.currency}.',
      ),
      onConfirm: () async {
        result = await ref
            .read(adminRepositoryProvider)
            .cancelarReserva(widget.bookingId, quoteId: quote.quoteId);
      },
    );
    if (!done || !mounted) return;
    _refresh();
    setState(() => _quote = null);
    showAdminToast(
      context,
      'Reserva cancelada. Reembolso ${result.refundAmount} ${result.currency}; '
      'penalidad ${result.penaltyAmount} ${result.currency}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(adminReservaProvider(widget.bookingId));
    final b = detail.value;
    final text = Theme.of(context).textTheme;
    final t = context.ram;
    final quote = _quote;

    Widget body;
    if (detail.hasError && b == null) {
      body = ProblemAlert(
        error: detail.error!,
        onRetry: () => ref.invalidate(adminReservaProvider(widget.bookingId)),
      );
    } else if (b == null) {
      body = const ListSkeleton(label: 'Cargando la reserva');
    } else {
      final i = importesOf(b);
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
                  label: bookingStatusLabel(b.status),
                  tone: _statusTone(b.status),
                ),
              ),
              LabeledValue.text('Canal', canalLabel(b.canal)),
              LabeledValue(
                label: 'Check-in',
                value: _CheckInBadge(booking: b),
              ),
              LabeledValue.text(
                'Orden del socio',
                b.socio?.partnerOrderId ?? '—',
                mono: true,
              ),
              LabeledValue.text(
                'Referencia de pago',
                '${b.paymentReference}'
                    '${b.paymentProvider != null ? ' · ${b.paymentProvider}' : ''}',
                mono: true,
              ),
              LabeledValue(
                label: 'Monto cobrado',
                value: MoneyText(
                  amount: b.total.total,
                  currency: b.total.currency,
                ),
              ),
            ],
          ),
          DetailSection(
            title: 'Importes (${i.moneda})',
            child: Semantics(
              container: true,
              label: 'Desglose de importes',
              child: DetailRow(
                child: Wrap(
                  spacing: 32,
                  runSpacing: 8,
                  children: [
                    _Amount('Base', i.base, i.moneda),
                    _Amount('Impuestos', i.impuestos, i.moneda),
                    _Amount('Total cobrado', i.total, i.moneda, strong: true),
                    if (isCancelled(b)) ...[
                      _Amount('Reembolso', i.reembolso, i.moneda),
                      _Amount('Penalidad', i.penalidad, i.moneda),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (i.base == null)
            Text(
              'Sin desglose de base e impuestos para esta reserva: solo se '
              'conoce el total cobrado.',
              style: text.bodySmall,
            ),
          if (b.canal == 'SOCIO')
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.goldSoft,
                  borderRadius: BorderRadius.circular(RamRadius.lg),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Esta reserva se ve en Booking en unos segundos: los '
                    'cambios llegan por el feed de eventos del socio.',
                    style: text.bodySmall?.copyWith(color: t.ink),
                  ),
                ),
              ),
            ),
          DetailSection(
            title: 'Vuelos',
            child: Column(
              children: [
                for (final v in b.vuelos)
                  DetailRow(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      runSpacing: 2,
                      children: [
                        Text(
                          '${v.codigoVuelo} · ${v.origen} → ${v.destino}',
                          style: text.labelLarge,
                        ),
                        Text(
                          '${formatAdminDateTime(v.salida)} · ${v.estado}',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          DetailSection(
            title: 'Pasajeros (${b.billetes} billete(s))',
            child: _PassengerList(booking: b, sharedIds: const {}),
          ),
          DetailSection(
            title: 'Historial',
            child: b.cambios.isEmpty
                ? Text(
                    'Sin cambios registrados desde la emisión.',
                    style: text.bodySmall,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final c in b.cambios)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '${formatAdminDateTime(c.en)} · ${c.descripcion}',
                            style: text.bodySmall,
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 20),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.line)),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Semantics(
                liveRegion: true,
                container: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Acciones de mostrador', style: text.titleSmall),
                    const SizedBox(height: 12),
                    if (_checkInError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ProblemAlert(
                          error: _checkInError!,
                          message: adminErrorMessage(
                            _checkInError,
                            AdminContext.checkinReserva,
                          ),
                        ),
                      ),
                    if (_quoteError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ProblemAlert(
                          error: _quoteError!,
                          message: adminErrorMessage(
                            _quoteError,
                            AdminContext.cotizarReserva,
                          ),
                        ),
                      ),
                    if (quote != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Semantics(
                          container: true,
                          label: 'Cotización de cancelación',
                          child: DetailRow(
                            child: Wrap(
                              spacing: 32,
                              runSpacing: 8,
                              children: [
                                LabeledValue(
                                  label: 'Reembolso',
                                  value: MoneyText(
                                    amount: quote.refundAmount,
                                    currency: quote.currency,
                                  ),
                                ),
                                LabeledValue(
                                  label: 'Penalidad',
                                  value: MoneyText(
                                    amount: quote.penaltyAmount,
                                    currency: quote.currency,
                                  ),
                                ),
                                LabeledValue.text(
                                  'Tarifa',
                                  quote.isRefundable
                                      ? 'Reembolsable'
                                      : 'No reembolsable (solo impuestos)',
                                ),
                                LabeledValue.text(
                                  'Vence',
                                  formatAdminDateTime(quote.expiresAt),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        RamButton(
                          label: 'Hacer check-in',
                          loading: _checkingIn,
                          onPressed: _busy || isCancelled(b) ? null : _checkIn,
                        ),
                        RamButton(
                          label: 'Cotizar cancelación',
                          variant: RamButtonVariant.secondary,
                          loading: _quoting,
                          onPressed: _busy || isCancelled(b)
                              ? null
                              : _quoteCancellation,
                        ),
                        RamButton(
                          label: 'Cancelar reserva',
                          variant: RamButtonVariant.danger,
                          onPressed: _busy || isCancelled(b) || quote == null
                              ? null
                              : () => _cancel(b),
                        ),
                      ],
                    ),
                    if (quote == null && !isCancelled(b))
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Para cancelar, primero cotiza: se confirma con el '
                          'reembolso y la penalidad a la vista.',
                          style: text.bodySmall,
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
      title: 'Reserva ${b?.pnr ?? widget.pnr}',
      maxWidth: 760,
      child: body,
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount(this.label, this.value, this.currency, {this.strong = false});

  final String label;
  final String? value;
  final String currency;
  final bool strong;

  @override
  Widget build(BuildContext context) => LabeledValue(
    label: label,
    value: value == null
        ? const Text('—')
        : MoneyText(
            amount: value,
            currency: currency,
            size: strong ? MoneySize.lg : MoneySize.md,
          ),
  );
}
