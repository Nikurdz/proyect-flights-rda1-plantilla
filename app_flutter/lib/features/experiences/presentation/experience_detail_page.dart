import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/experiencia.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_badge.dart';
import 'package:ram_alliance_app/core/widgets/skeleton.dart';
import 'package:ram_alliance_app/features/experiences/application/experiencias_providers.dart';
import 'package:ram_alliance_app/features/experiences/domain/experiencias_rules.dart';
import 'package:ram_alliance_app/features/experiences/presentation/experience_image.dart';
import 'package:ram_alliance_app/features/experiences/presentation/reservation_form.dart';

RamBadgeVariant badgeVariant(EstadoTono tone) => switch (tone) {
  EstadoTono.success => RamBadgeVariant.success,
  EstadoTono.outline => RamBadgeVariant.outline,
  EstadoTono.danger => RamBadgeVariant.danger,
  EstadoTono.warning => RamBadgeVariant.warning,
  EstadoTono.secondary => RamBadgeVariant.secondary,
};

/// Una experiencia con su formulario de reserva (`ExperienceDetailPage.tsx`).
class ExperienceDetailPage extends ConsumerStatefulWidget {
  const ExperienceDetailPage({required this.id, super.key});

  final String id;

  @override
  ConsumerState<ExperienceDetailPage> createState() =>
      _ExperienceDetailPageState();
}

class _ExperienceDetailPageState extends ConsumerState<ExperienceDetailPage> {
  ReservaExterna? _reserva;

  void _reserved(ReservaExterna r) {
    setState(() => _reserva = r);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          'Reserva realizada. Enviamos la confirmación de '
          '«${r.experiencia.nombre}» a tu correo.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(experienciaProvider(widget.id));
    final experiencia = async.value;

    return ContentWidth(
      maxWidth: 1024 + 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.go('/experiencias'),
                icon: Icon(LucideIcons.arrowLeft, size: 16, color: t.muted),
                label: Text(
                  'Volver a experiencias',
                  style: text.labelLarge?.copyWith(color: t.muted),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (async.hasError && experiencia == null) ...[
              ProblemAlert(
                error: async.error!,
                onRetry: () => ref.invalidate(experienciaProvider(widget.id)),
              ),
            ] else if (experiencia == null)
              const LoadingBlock(
                label: 'Cargando',
                child: Column(
                  children: [
                    Skeleton(height: 256, radius: 12),
                    SizedBox(height: 16),
                    Skeleton(height: 384, radius: 12),
                  ],
                ),
              )
            else ...[
              _Article(experiencia: experiencia),
              const SizedBox(height: 24),
              if (_reserva != null)
                _Result(reserva: _reserva!)
              else
                ReservationForm(
                  experiencia: experiencia,
                  onReserved: _reserved,
                  onPriceChanged: () =>
                      ref.invalidate(experienciaProvider(widget.id)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Article extends StatelessWidget {
  const _Article({required this.experiencia});

  final ExperienciaView experiencia;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final e = experiencia;
    final compact = context.screenSize == ScreenSize.compact;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(RamRadius.xl),
        border: Border.all(color: t.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(RamRadius.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExperienceImage(url: e.imagenUrl, height: compact ? 224 : 288),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      RamBadge(label: e.tipo),
                      if (e.cancelacionGratis)
                        const RamBadge(
                          label: 'Cancelación gratuita',
                          variant: RamBadgeVariant.success,
                        )
                      else
                        const RamBadge(
                          label: 'Sin cancelación gratuita',
                          variant: RamBadgeVariant.warning,
                        ),
                      for (final c in e.categorias)
                        RamBadge(label: c, variant: RamBadgeVariant.secondary),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    header: true,
                    child: Text(
                      e.nombre,
                      style: text.headlineMedium?.copyWith(fontSize: 31),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text('Ofrece ${e.proveedor}', style: text.bodySmall),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Text(e.descripcion, style: text.bodyMedium),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 24,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (e.duracion != null && e.duracion!.isNotEmpty)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(LucideIcons.clock, size: 16, color: t.muted),
                            const SizedBox(width: 6),
                            Text(
                              e.duracion!,
                              style: text.bodyMedium?.copyWith(color: t.muted),
                            ),
                          ],
                        ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Por persona: ',
                            style: text.bodyMedium?.copyWith(color: t.muted),
                          ),
                          MoneyText(
                            amount: e.precio.monto,
                            currency: e.precio.moneda,
                            size: MoneySize.lg,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// El resultado de una reserva lograda: estado, total y número de factura.
class _Result extends StatelessWidget {
  const _Result({required this.reserva});

  final ReservaExterna reserva;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final r = reserva;
    final estado = estadoReserva(r.estado);

    Widget item(String label, Widget value) => SizedBox(
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.bodySmall),
          const SizedBox(height: 4),
          value,
        ],
      ),
    );

    return Semantics(
      container: true,
      label: '¡Reserva realizada!',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.success.withValues(alpha: 0.4)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      LucideIcons.circleCheck,
                      size: 28,
                      color: t.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          liveRegion: true,
                          child: Text(
                            '¡Reserva realizada!',
                            style: text.headlineMedium,
                          ),
                        ),
                        Text(
                          'Enviamos la confirmación a tu correo. Guarda estos '
                          'datos.',
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  item(
                    'Estado',
                    Align(
                      alignment: Alignment.centerLeft,
                      child: RamBadge(
                        label: estado.label,
                        variant: badgeVariant(estadoReservaTono(r.estado)),
                      ),
                    ),
                  ),
                  item(
                    'Experiencia',
                    Text(
                      r.experiencia.nombre,
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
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
                    'Total pagado',
                    MoneyText(
                      amount: r.total.monto,
                      currency: r.total.moneda,
                      size: MoneySize.lg,
                    ),
                  ),
                  if (r.referenciaProveedor != null &&
                      r.referenciaProveedor!.isNotEmpty)
                    item(
                      'Código del proveedor',
                      SelectableText(
                        r.referenciaProveedor!,
                        style: text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: t.goldSoft,
                  borderRadius: BorderRadius.circular(RamRadius.lg),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(LucideIcons.receipt, size: 20, color: t.goldText),
                      const SizedBox(width: 8),
                      Expanded(
                        child: r.factura != null && r.factura!.isNotEmpty
                            ? Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(
                                      text: 'Factura electrónica ',
                                    ),
                                    TextSpan(
                                      text: r.factura,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                style: text.bodySmall?.copyWith(color: t.ink),
                              )
                            : Text(
                                'La factura se emitirá en unos instantes.',
                                style: text.bodySmall?.copyWith(color: t.ink),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              if (sinCancelacionGratis(
                r.estado,
                cancelacionGratis: r.cancelacionGratis,
              )) ...[
                const SizedBox(height: 12),
                Text('$textoSinCancelacionGratis.', style: text.bodySmall),
              ],
              const SizedBox(height: 20),
              Wrap(
                spacing: 24,
                children: [
                  TextButton(
                    onPressed: () => context.go('/mis-experiencias'),
                    child: Text(
                      'Ver mis experiencias',
                      style: text.labelLarge?.copyWith(color: t.goldText),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/experiencias'),
                    child: Text(
                      'Seguir explorando',
                      style: text.labelLarge?.copyWith(color: t.muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
