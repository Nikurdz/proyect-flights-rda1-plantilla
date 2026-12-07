import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/orden.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/format/labels.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/boarding_pass.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_badge.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/core/widgets/skeleton.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart'
    show orderStatusLabel;
import 'package:ram_alliance_app/core/widgets/ticket_qr.dart';
import 'package:ram_alliance_app/features/orders/application/orders_providers.dart';
import 'package:ram_alliance_app/features/orders/domain/order_pdf.dart';
import 'package:ram_alliance_app/features/orders/presentation/print_service.dart';

RamBadgeVariant _statusVariant(String estado) => estado == 'EMITIDA'
    ? RamBadgeVariant.success
    : estado == 'FALLIDA_COMPENSADA'
    ? RamBadgeVariant.danger
    : RamBadgeVariant.warning;

/// Comprobante de la compra (`ConfirmationPage.tsx`): itinerario como pases de
/// abordar, pasajeros con su billete y QR, y la opción de imprimir en PDF.
class ConfirmationPage extends ConsumerStatefulWidget {
  const ConfirmationPage({required this.orderNumber, super.key});

  final String orderNumber;

  @override
  ConsumerState<ConfirmationPage> createState() => _ConfirmationPageState();
}

class _ConfirmationPageState extends ConsumerState<ConfirmationPage> {
  var _printing = false;

  Future<void> _copyPnr(String pnr) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await Clipboard.setData(ClipboardData(text: pnr));
      messenger?.showSnackBar(const SnackBar(content: Text('Código copiado')));
    } on Object {
      messenger?.showSnackBar(
        const SnackBar(
          content: Text(
            'No pudimos copiar el código. Selecciónalo y cópialo a mano.',
          ),
        ),
      );
    }
  }

  Future<void> _print(OrdenView orden) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final printer = ref.read(pdfPrinterProvider);
    final base = ref.read(publicWebBaseProvider);
    setState(() => _printing = true);
    try {
      final bytes = await buildOrderPdf(orden, publicBase: base);
      await printer(bytes, orderPdfName(orden));
    } on Object {
      messenger?.showSnackBar(
        const SnackBar(
          content: Text(
            'No pudimos preparar el comprobante. Intenta de nuevo.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider).session;
    final last = ref.watch(lastOrderProvider);
    final known = last?.numeroOrden == widget.orderNumber ? last : null;

    // Con la orden a mano (la compra o un viaje recuperado) no se pide nada;
    // si no, se pide con la sesión.
    final fetched = known == null && session != null
        ? ref.watch(ordenPropiaProvider(widget.orderNumber))
        : null;
    final orden = known ?? fetched?.value;
    if (known == null && orden != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(lastOrderProvider.notifier).save(orden);
      });
    }
    final loading = fetched?.isLoading ?? false;
    final error = fetched?.hasError ?? false ? fetched!.error : null;
    final confirmed = orden?.estado == 'EMITIDA';
    final isGuest = session?.isCustomer != true;

    return ColoredBox(
      color: t.paper,
      child: ContentWidth(
        maxWidth: 896,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (orden != null) ...[
                Column(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: confirmed ? t.successSoft : t.goldSoft,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(
                        dimension: 56,
                        child: Icon(
                          confirmed
                              ? LucideIcons.circleCheck
                              : LucideIcons.info,
                          size: 32,
                          color: confirmed ? t.success : t.goldText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      header: true,
                      child: Text(
                        confirmed
                            ? 'Tu reserva está confirmada'
                            : 'Detalle de tu reserva',
                        textAlign: TextAlign.center,
                        style: context.screenSize == ScreenSize.compact
                            ? text.headlineSmall?.copyWith(fontSize: 25)
                            : text.headlineMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Text(
                        'Guarda tu código de reserva. Con él y tu apellido '
                        'puedes recuperar este comprobante cuando quieras.',
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(color: t.muted),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (orden.pnr != null)
                          RamButton(
                            label: 'Copiar código de reserva',
                            icon: LucideIcons.copy,
                            variant: RamButtonVariant.secondary,
                            onPressed: () => _copyPnr(orden.pnr!),
                          ),
                        RamButton(
                          label: 'Imprimir comprobante',
                          icon: LucideIcons.printer,
                          variant: RamButtonVariant.secondary,
                          loading: _printing,
                          onPressed: () => _print(orden),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
              if (error != null && orden == null) ...[
                ProblemAlert(error: error),
                const SizedBox(height: 12),
                _RecoverHint(),
              ],
              if (orden == null && error == null && session == null)
                EmptyState(
                  icon: LucideIcons.ticket,
                  title: 'No pudimos mostrar esta reserva',
                  description:
                      'Para verla, ingresa tu código de reserva y tu apellido.',
                  action: RamButton(
                    label: 'Gestionar viaje',
                    onPressed: () => context.go('/recuperar-orden'),
                  ),
                ),
              if (loading && orden == null)
                const LoadingBlock(
                  label: 'Cargando tu reserva',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Skeleton(width: 220, height: 40),
                      SizedBox(height: 16),
                      Skeleton(height: 176, radius: 16),
                      SizedBox(height: 16),
                      Skeleton(height: 176, radius: 16),
                    ],
                  ),
                )
              else if (orden != null)
                _OrderBody(orden: orden, isGuest: isGuest),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => context.go('/'),
                  child: Text(
                    'Volver al inicio',
                    style: text.labelLarge?.copyWith(color: t.muted),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecoverHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Si compraste sin cuenta, recupera tu viaje con tu código de reserva en ',
          style: text.bodySmall,
        ),
        InkWell(
          onTap: () => context.go('/recuperar-orden'),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Gestionar viaje',
              style: text.bodySmall?.copyWith(
                color: t.goldText,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
        Text('.', style: text.bodySmall),
      ],
    );
  }
}

class _OrderBody extends StatelessWidget {
  const _OrderBody({required this.orden, required this.isGuest});

  final OrdenView orden;
  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final first = orden.pasajeros.firstOrNull;
    final registerQuery = <String, String>{
      'next': '/mis-ordenes',
      if (orden.contacto?.correo != null) 'correo': orden.contacto!.correo!,
      if (first != null) 'nombres': first.nombres,
      if (first != null) 'apellidos': first.apellidos,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('Tu itinerario', style: text.titleLarge),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < orden.itinerarios.length; i++) ...[
          _LegPass(
            leg: orden.itinerarios[i],
            index: i,
            count: orden.itinerarios.length,
            pnr: orden.pnr,
            estado: orden.estado,
          ),
          const SizedBox(height: 16),
        ],
        const SizedBox(height: 16),
        RamCard(
          child: LayoutBuilder(
            builder: (context, c) {
              final cells = [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Número de orden', style: text.bodySmall),
                    Text(orden.numeroOrden, style: numStyle(text.titleMedium!)),
                    Text(
                      'Compra del ${formatDateTime(orden.creadaEn)}',
                      style: text.bodySmall,
                    ),
                  ],
                ),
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
                if (orden.contacto?.correo != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Boletos enviados a', style: text.bodySmall),
                      Text(
                        orden.contacto!.correo!,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
              ];
              if (c.maxWidth < 560) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < cells.length; i++) ...[
                      if (i > 0) const SizedBox(height: 16),
                      cells[i],
                    ],
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final c in cells) Expanded(child: c)],
              );
            },
          ),
        ),
        const SizedBox(height: 32),
        Row(
          children: [
            Icon(LucideIcons.ticket, size: 20, color: t.goldText),
            const SizedBox(width: 8),
            Semantics(
              header: true,
              child: Text('Pasajeros y boletos', style: text.titleLarge),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) {
            final columns = c.maxWidth >= 640 ? 2 : 1;
            const gap = 12.0;
            final width = (c.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final p in orden.pasajeros)
                  SizedBox(
                    width: width,
                    child: _PassengerTicket(pax: p),
                  ),
              ],
            );
          },
        ),
        if (isGuest) ...[
          const SizedBox(height: 32),
          DecoratedBox(
            decoration: BoxDecoration(
              color: t.goldSoft,
              borderRadius: BorderRadius.circular(RamRadius.xl),
              border: Border.all(color: t.goldText.withValues(alpha: 0.4)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(LucideIcons.userPlus, size: 24, color: t.goldText),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  'Guarda este viaje en una cuenta',
                                  style: text.titleMedium,
                                ),
                              ),
                              Text(
                                'Con una cuenta gratuita ves todos tus viajes '
                                'en un solo lugar y compras más rápido. Ya '
                                'completamos tus datos.',
                                style: text.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  RamButton(
                    label: 'Crear cuenta',
                    onPressed: () => context.go(
                      Uri(
                        path: '/registro',
                        queryParameters: registerQuery,
                      ).toString(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 32),
        Divider(color: t.line, height: 1),
        const SizedBox(height: 20),
        Row(
          children: [
            Icon(LucideIcons.mail, size: 16, color: t.goldText),
            const SizedBox(width: 8),
            Semantics(
              header: true,
              child: Text('Antes de viajar', style: text.labelLarge),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Lleva tu documento de viaje original y vigente. Llega al '
              'aeropuerto con 2 horas de anticipación en vuelos regionales y 3 '
              'horas en intercontinentales. Para ver esta reserva otra vez usa '
              'tu código (${orden.pnr ?? '-'}) y tu apellido en ',
              style: text.bodySmall,
            ),
            InkWell(
              onTap: () => context.go('/recuperar-orden'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Gestionar viaje',
                  style: text.bodySmall?.copyWith(
                    color: t.goldText,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
            Text('.', style: text.bodySmall),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Compra de prueba: no se cobró nada y estos boletos no sirven para volar.',
          style: text.bodySmall,
        ),
      ],
    );
  }
}

class _LegPass extends StatelessWidget {
  const _LegPass({
    required this.leg,
    required this.index,
    required this.count,
    required this.pnr,
    required this.estado,
  });

  final ItinerarioOrden leg;
  final int index;
  final int count;
  final String? pnr;
  final String estado;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final minutes = DateTime.parse(leg.llegada)
        .difference(DateTime.parse(leg.salida))
        .inMinutes;
    final direction = count > 1 ? (index == 0 ? 'Ida' : 'Vuelta') : null;
    return BoardingPass(
      semanticLabel:
          '${direction != null ? '$direction: ' : ''}vuelo ${leg.numeroVuelo} '
          'de ${leg.origen} a ${leg.destino}',
      origin: BoardingPassEndpoint(
        code: leg.origen,
        time: formatTime(leg.salida),
        date: formatWeekdayDate(leg.salida),
      ),
      destination: BoardingPassEndpoint(
        code: leg.destino,
        time: formatTime(leg.llegada),
        date: formatWeekdayDate(leg.llegada),
      ),
      duration: formatDuration(minutes),
      details: Text.rich(
        TextSpan(
          children: [
            if (direction != null)
              TextSpan(
                text: '$direction. ',
                style: TextStyle(color: t.ink, fontWeight: FontWeight.w600),
              ),
            TextSpan(
              text:
                  'Vuelo ${leg.numeroVuelo}, directo, tarifa '
                  '${fareFamilyLabel(leg.familia)}. Horas de Ecuador.',
            ),
          ],
        ),
      ),
      stub: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Código de reserva', style: text.bodySmall),
          SelectableText(
            pnr ?? '—',
            style: numStyle(
              ramStyle(
                RamType.display,
                44,
                t.ink,
                weight: 600,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          RamBadge(
            label: orderStatusLabel(estado),
            variant: _statusVariant(estado),
          ),
        ],
      ),
    );
  }
}

class _PassengerTicket extends StatelessWidget {
  const _PassengerTicket({required this.pax});

  final PasajeroOrden pax;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final name = '${pax.nombres} ${pax.apellidos}';
    return RamCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              RamBadge(label: passengerTypeLabel(pax.tipo)),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: t.line, height: 1),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Boleto electrónico', style: text.bodySmall),
              Flexible(
                child: SelectableText(
                  pax.eTicket ?? 'Pendiente',
                  textAlign: TextAlign.end,
                  style: numStyle(text.labelLarge!.copyWith(color: t.ink)),
                ),
              ),
            ],
          ),
          if (pax.asientos.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  pax.asientos.length > 1 ? 'Asientos' : 'Asiento',
                  style: text.bodySmall,
                ),
                Flexible(
                  child: Text(
                    pax.asientos
                        .map((a) => '${a.numeroVuelo} ${a.asiento}')
                        .join(', '),
                    textAlign: TextAlign.end,
                    style: numStyle(
                      text.bodySmall!.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (pax.qr != null) ...[
            const SizedBox(height: 12),
            Divider(color: t.line, height: 1),
            const SizedBox(height: 12),
            Center(
              child: TicketQr(code: pax.qr!, passengerName: name),
            ),
          ],
        ],
      ),
    );
  }
}
