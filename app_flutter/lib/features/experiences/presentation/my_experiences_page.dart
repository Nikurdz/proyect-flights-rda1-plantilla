import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/experiencia.dart';
import 'package:ram_alliance_app/core/api/problem_details.dart';
import 'package:ram_alliance_app/core/auth/session_controller.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/util/uuid.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_badge.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/core/widgets/skeleton.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/features/experiences/application/experiencias_providers.dart';
import 'package:ram_alliance_app/features/experiences/domain/experiencias_rules.dart';
import 'package:ram_alliance_app/features/experiences/presentation/experience_detail_page.dart'
    show badgeVariant;

/// «Mis experiencias» (`MyExperiencesPage.tsx`): las reservas de la sesión
/// (cliente o el invitado de esta sesión), con cancelación.
///
/// Guarda explícita: sin ninguna sesión no se pide nada a la API; la página
/// invita a iniciar sesión (igual que React; no redirige).
class MyExperiencesPage extends ConsumerWidget {
  const MyExperiencesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider).session;

    final Widget body;
    if (session == null) {
      body = EmptyState(
        icon: LucideIcons.compass,
        title: 'Inicia sesión para ver tus experiencias',
        description:
            'Si reservaste como invitado, solo las ves mientras dure '
            'esa sesión.',
        action: RamButton(
          label: 'Iniciar sesión',
          onPressed: () => context.go('/login?next=%2Fmis-experiencias'),
        ),
      );
    } else {
      final async = ref.watch(misReservasProvider);
      body = async.when(
        loading: () => const LoadingBlock(
          label: 'Cargando',
          child: Column(
            children: [
              Skeleton(height: 144, radius: 12),
              SizedBox(height: 16),
              Skeleton(height: 144, radius: 12),
            ],
          ),
        ),
        error: (error, _) => ProblemAlert(
          error: error,
          onRetry: () => ref.invalidate(misReservasProvider),
        ),
        data: (reservas) => reservas.isEmpty
            ? EmptyState(
                icon: LucideIcons.compass,
                title: 'Aún no tienes experiencias',
                description: 'Cuando reserves una actividad, aparecerá aquí.',
                action: RamButton(
                  label: 'Explorar experiencias',
                  onPressed: () => context.go('/experiencias'),
                ),
              )
            : Column(
                children: [
                  for (final r in reservas) ...[
                    _ReservaCard(reserva: r),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
      );
    }

    return ContentWidth(
      maxWidth: 928,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 16,
              spacing: 16,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 576),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Mis experiencias',
                          style: text.headlineMedium?.copyWith(fontSize: 31),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tus reservas de tours y actividades, de la más '
                        'reciente a la más antigua.',
                        style: text.bodyMedium?.copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
                RamButton(
                  label: 'Explorar experiencias',
                  variant: RamButtonVariant.accent,
                  onPressed: () => context.go('/experiencias'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            body,
          ],
        ),
      ),
    );
  }
}

class _ReservaCard extends ConsumerWidget {
  const _ReservaCard({required this.reserva});

  final ReservaExterna reserva;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => _CancelDialog(reserva: reserva),
    );
    if (done != true || !context.mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          'Reserva cancelada. Cancelamos «${reserva.experiencia.nombre}». El '
          'reembolso va a tu medio de pago.',
        ),
      ),
    );
    ref.invalidate(misReservasProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final r = reserva;
    final estado = estadoReserva(r.estado);
    final hairline = BoxDecoration(
      border: Border(top: BorderSide(color: t.line)),
    );

    Widget item(String label, Widget value) => SizedBox(
      width: 168,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.bodySmall),
          const SizedBox(height: 4),
          value,
        ],
      ),
    );

    return RamCard(
      padding: const EdgeInsets.all(24),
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
                  Semantics(
                    header: true,
                    child: Text(r.experiencia.nombre, style: text.titleLarge),
                  ),
                  Text(
                    'Ofrece ${r.experiencia.proveedor}',
                    style: text.bodySmall,
                  ),
                ],
              ),
              RamBadge(
                label: estado.label,
                variant: badgeVariant(estadoReservaTono(r.estado)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DecoratedBox(
            decoration: hairline,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                children: [
                  item(
                    'Cuándo',
                    Text(
                      '${formatDay('${r.fecha}T12:00:00Z')}'
                      '${r.hora != null && r.hora!.isNotEmpty ? ', ${r.hora}' : ''}',
                      style: text.bodyMedium,
                    ),
                  ),
                  item(
                    'Personas',
                    Text('${r.cantidad}', style: text.bodyMedium),
                  ),
                  item(
                    'Total',
                    MoneyText(amount: r.total.monto, currency: r.total.moneda),
                  ),
                  if (r.referenciaProveedor != null &&
                      r.referenciaProveedor!.isNotEmpty)
                    item(
                      'Código del proveedor',
                      SelectableText(
                        r.referenciaProveedor!,
                        style: text.bodyMedium,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (r.estado == 'FALLIDA_COMPENSADA') ...[
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.dangerSoft,
                borderRadius: BorderRadius.circular(RamRadius.lg),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  'No se pudo confirmar con el proveedor y no se te cobró.'
                  '${r.motivo != null && r.motivo!.isNotEmpty ? ' Motivo: ${r.motivo}' : ''}',
                  style: text.bodySmall?.copyWith(color: t.danger),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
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
                        'Reservada el ${formatDateTime(r.creadaEn)}',
                        style: text.bodySmall,
                      ),
                      if (r.factura != null && r.factura!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.receipt, size: 16, color: t.ink),
                              const SizedBox(width: 6),
                              Text(
                                'Factura ${r.factura}',
                                style: text.bodySmall?.copyWith(
                                  color: t.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (puedeCancelarReserva(
                    r.estado,
                    cancelacionGratis: r.cancelacionGratis,
                  ))
                    Semantics(
                      label: 'Cancelar la reserva de ${r.experiencia.nombre}',
                      excludeSemantics: true,
                      child: RamButton(
                        label: 'Cancelar reserva',
                        variant: RamButtonVariant.secondary,
                        onPressed: () => _cancel(context, ref),
                      ),
                    ),
                  if (sinCancelacionGratis(
                    r.estado,
                    cancelacionGratis: r.cancelacionGratis,
                  ))
                    Text(
                      textoSinCancelacionGratis,
                      style: text.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Confirma y hace la cancelación. Una `Idempotency-Key` por intento; un
/// resultado guardado (409…) pide una clave nueva para el siguiente.
class _CancelDialog extends ConsumerStatefulWidget {
  const _CancelDialog({required this.reserva});

  final ReservaExterna reserva;

  @override
  ConsumerState<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends ConsumerState<_CancelDialog> {
  final _motivo = TextEditingController();
  String _key = generateUuid();
  var _busy = false;
  Object? _error;

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(experienciasRepositoryProvider)
          .cancelar(
            widget.reserva.id,
            motivo: _motivo.text.trim(),
            idempotencyKey: _key,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _busy = false;
        if (error is ProblemDetails && error.status != 503) {
          _key = generateUuid();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final r = widget.reserva;
    return AlertDialog(
      backgroundColor: t.surface,
      title: const Text('Cancelar reserva'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error != null) ...[
                ProblemAlert(
                  error: _error!,
                  message: cancelErrorMessage(_error),
                ),
                const SizedBox(height: 16),
              ],
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Vas a cancelar '),
                    TextSpan(
                      text: r.experiencia.nombre,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: ' del ${formatDay('${r.fecha}T12:00:00Z')}.',
                    ),
                  ],
                ),
                style: text.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Primero se cancela con el proveedor y después se devuelve el '
                'pago. Solo las experiencias con cancelación gratuita lo '
                'permiten.',
                style: text.bodySmall,
              ),
              const SizedBox(height: 12),
              RamTextField(
                label: 'Motivo (opcional)',
                fieldKey: const ValueKey('cancel-motivo'),
                controller: _motivo,
                maxLength: 200,
              ),
            ],
          ),
        ),
      ),
      actions: [
        RamButton(
          label: 'Conservar reserva',
          variant: RamButtonVariant.secondary,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        RamButton(label: 'Sí, cancelar', loading: _busy, onPressed: _confirm),
      ],
    );
  }
}
