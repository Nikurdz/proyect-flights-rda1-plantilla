import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart';
import 'package:ram_alliance_app/features/admin/application/system_providers.dart';
import 'package:ram_alliance_app/features/admin/domain/observability_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/system_models.dart';
import 'package:ram_alliance_app/features/admin/presentation/observability/latency_chart.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_parts.dart';

String _hora(String? iso) =>
    iso == null || iso.isEmpty ? '—' : formatClock(iso);

/// Cómo se comporta la plataforma (`AdminObservabilityPage.tsx`): el resumen
/// sale de la base de datos (durable) y «En vivo» son los contadores de este
/// proceso, que parten de cero en cada reinicio del servidor.
class AdminObservabilityPage extends ConsumerStatefulWidget {
  const AdminObservabilityPage({super.key});

  @override
  ConsumerState<AdminObservabilityPage> createState() =>
      _AdminObservabilityPageState();
}

class _AdminObservabilityPageState
    extends ConsumerState<AdminObservabilityPage> {
  Timer? _runtimeTimer;
  Timer? _resumenTimer;
  var _ventana = '24h';
  var _paused = false;
  DateTime? _runtimeAt;
  Object? _runtimeSeen;
  ObservabilidadRuntime? _lastRuntime;
  ObservabilidadResumen? _lastResumen;

  bool get _foreground {
    final state = SchedulerBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  @override
  void initState() {
    super.initState();
    _runtimeTimer = Timer.periodic(runtimeRefresh, (_) {
      if (!_paused && _foreground) ref.invalidate(adminRuntimeProvider);
    });
    _resumenTimer = Timer.periodic(resumenRefresh, (_) {
      if (_foreground) ref.invalidate(adminObsResumenProvider);
    });
  }

  @override
  void dispose() {
    _runtimeTimer?.cancel();
    _resumenTimer?.cancel();
    super.dispose();
  }

  void _refreshAll() => ref
    ..invalidate(adminObsResumenProvider)
    ..invalidate(adminRuntimeProvider);

  @override
  Widget build(BuildContext context) {
    final resumen = ref.watch(adminObsResumenProvider(_ventana));
    final runtime = ref.watch(adminRuntimeProvider);
    _lastResumen = resumen.value ?? _lastResumen;
    final fresh = runtime.value;
    if (fresh != null && !identical(fresh, _runtimeSeen)) {
      _runtimeSeen = fresh;
      _runtimeAt = DateTime.now();
    }
    _lastRuntime = fresh ?? _lastRuntime;
    final s = _lastResumen;
    final r = _lastRuntime;

    return AdminPage(
      route: '/admin/observabilidad',
      description:
          'Cómo se está comportando la plataforma: compras, pagos y procesos '
          'automáticos. Las cifras de «En vivo» parten de cero cuando se '
          'reinicia el servidor.',
      actions: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (s != null && s.porRevisar == 0)
            const _AttentionBadge(
              label: 'Todo en orden',
              icon: LucideIcons.circleCheck,
              tone: BadgeTone.success,
            ),
          if (s != null && s.porRevisar > 0)
            _AttentionBadge(
              label: '${s.porRevisar} por revisar',
              icon: LucideIcons.triangleAlert,
              tone: BadgeTone.warning,
            ),
          _WindowToggle(
            value: _ventana,
            onChanged: (v) => setState(() => _ventana = v),
          ),
          RamButton(
            label: s == null
                ? 'Actualizar'
                : 'Actualizado ${formatClock(s.generadoEn)}',
            icon: LucideIcons.refreshCw,
            variant: RamButtonVariant.ghost,
            loading: resumen.isLoading && s != null,
            onPressed: _refreshAll,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (resumen.hasError && s == null)
            ProblemAlert(
              error: resumen.error!,
              onRetry: () => ref.invalidate(adminObsResumenProvider),
            )
          else if (s == null)
            const ListSkeleton(label: 'Cargando el resumen')
          else ...[
            if (resumen.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ProblemAlert(
                  error: resumen.error!,
                  onRetry: () => ref.invalidate(adminObsResumenProvider),
                ),
              ),
            _SummaryBody(s: s),
          ],
          const SizedBox(height: 24),
          _LivePanel(
            runtime: runtime,
            data: r,
            paused: _paused,
            updatedAt: _runtimeAt,
            onTogglePause: () => setState(() => _paused = !_paused),
            onRetry: () => ref.invalidate(adminRuntimeProvider),
          ),
        ],
      ),
    );
  }
}

class _AttentionBadge extends StatelessWidget {
  const _AttentionBadge({
    required this.label,
    required this.icon,
    required this.tone,
  });

  final String label;
  final IconData icon;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final (bg, fg) = tone == BadgeTone.success
        ? (t.successSoft, t.success)
        : (t.warningSoft, t.warning);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 6),
              Text(label, style: ramStyle(13, 18, fg, weight: 700)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Últimas 24 h / Últimos 7 días.
class _WindowToggle extends StatelessWidget {
  const _WindowToggle({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    return Semantics(
      container: true,
      label: 'Ventana de tiempo',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final e in observabilityWindows.entries)
                Semantics(
                  button: true,
                  selected: value == e.key,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(RamRadius.lg),
                    onTap: () => onChanged(e.key),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: value == e.key ? t.ink : Colors.transparent,
                        borderRadius: BorderRadius.circular(RamRadius.lg),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: 44,
                          minWidth: 44,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              e.value,
                              style: ramStyle(
                                14,
                                20,
                                value == e.key ? t.onInk : t.muted,
                                weight: 600,
                              ),
                            ),
                          ),
                        ),
                      ),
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

// ---------------------------------------------------------------------------
// Resumen de la base de datos
// ---------------------------------------------------------------------------

class _SummaryBody extends StatelessWidget {
  const _SummaryBody({required this.s});

  final ObservabilidadResumen s;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final ingresos = s.ingresos;
    final cobradas = ingresos.fold<int>(0, (n, i) => n + i.ordenes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResponsiveGrid(
          minTileWidth: 140,
          spacing: 12,
          maxColumns: 6,
          children: [
            KpiTile(
              label: 'Órdenes',
              value: Text('${s.ordenes.total}'),
              note: '${s.ordenes.porEstado['EMITIDA'] ?? 0} emitidas',
            ),
            KpiTile(
              label: 'Ingresos',
              value: ingresos.isEmpty
                  ? const Text('—')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final i in ingresos)
                          MoneyText(
                            amount: i.monto,
                            currency: i.moneda,
                            size: MoneySize.xl,
                          ),
                      ],
                    ),
              note: ingresos.isEmpty
                  ? 'Sin cobros'
                  : '$cobradas órdenes cobradas',
            ),
            KpiTile(
              label: 'Rechazo de pago',
              value: Text(formatRate(s.rechazoDePago)),
              color: toneColor(t, rateTone(s.rechazoDePago, 0.15, 0.35)),
              note: 'del total de intentos',
            ),
            KpiTile(
              label: 'Antifraude',
              value: Text(formatRate(s.antifraude)),
              color: toneColor(t, rateTone(s.antifraude, 0.05, 0.15)),
              note: 'rechazados por riesgo',
            ),
            KpiTile(
              label: 'Compensadas',
              value: Text(formatRate(s.compensacion)),
              color: toneColor(t, rateTone(s.compensacion, 0.02, 0.1)),
              note: 'cobro anulado por fallo de emisión',
            ),
            KpiTile(
              label: 'Ocupación',
              value: Text(formatRate(s.ocupacion)),
              note: '${s.asientosLibres} de ${s.capacidad} asientos libres',
            ),
          ],
        ),
        const SizedBox(height: 20),
        ResponsiveGrid(
          minTileWidth: 300,
          maxColumns: 3,
          children: [
            AdminPanel(
              title: 'Órdenes por estado',
              hint: 'Creadas en la ventana elegida.',
              child: _Bars(
                counts: s.ordenes.porEstado,
                label: orderStatusLabel,
              ),
            ),
            AdminPanel(
              title: 'Pagos por estado',
              hint: 'Un intento de pago por fila de estado.',
              child: _Bars(counts: s.pagos.porEstado, label: paymentStateLabel),
            ),
            AdminPanel(
              title: 'Ofertas por estado',
              child: _Bars(counts: s.ofertas.porEstado, label: offerStateLabel),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ResponsiveGrid(
          minTileWidth: 300,
          maxColumns: 3,
          children: [
            AdminPanel(
              title: 'Pendientes de reconciliación',
              hint:
                  'Lo que el proceso automático cierra cada minuto; en cero '
                  'es lo normal.',
              child: Column(
                children: [
                  _Pending(
                    label: 'Capturas pendientes',
                    count: s.capturaPendiente,
                    hint: 'Emitida, falta cobrar',
                  ),
                  _Pending(
                    label: 'Anulaciones pendientes',
                    count: s.anulacionPendiente,
                    hint: 'Fallo de emisión, falta liberar el cobro',
                  ),
                  _Pending(
                    label: 'Autorizados sin capturar',
                    count: s.autorizadoSinCaptura,
                    hint: 'Con orden, más de 1 min sin cobrar',
                  ),
                  _Pending(
                    label: 'Emitidas sin confirmación',
                    count: s.emitidasSinConfirmacion,
                    hint: 'Sin correo de confirmación',
                  ),
                  _Pending(
                    label: 'Reservas vencidas sin liberar',
                    count: s.holdsVencidosSinLiberar,
                    hint: 'El barredor va atrasado',
                    last: true,
                  ),
                ],
              ),
            ),
            AdminPanel(
              title: 'Notificaciones',
              hint: 'Correos de la ventana (el envío es simulado).',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Bars(
                    counts: s.notificaciones.porEstado,
                    label: notificationStateLabel,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tasa de fallos: ${formatRate(s.notificacionesFallidas)}',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            AdminPanel(
              title: 'Reservas temporales (holds)',
              hint: 'Asientos retenidos mientras se completa la compra.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Bars(counts: s.holds.porEstado, label: holdStateLabel),
                  const SizedBox(height: 12),
                  Text(
                    'Idempotencia: ${s.idempotenciaEnCurso} en curso · '
                    '${s.idempotenciaError5xx} con error 5xx',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        AdminPanel(
          title: 'Cambios auditados recientes',
          hint: 'Configuración de mercados y otros cambios administrativos.',
          child: s.auditoriaReciente.isEmpty
              ? Text('Aún no hay cambios registrados.', style: text.bodySmall)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final a in s.auditoriaReciente)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 8,
                          runSpacing: 2,
                          children: [
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: a.accion,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(text: ' · ${a.entidad} '),
                                  TextSpan(
                                    text: a.entidadId,
                                    style: numStyle(
                                      text.bodySmall ?? const TextStyle(),
                                    ),
                                  ),
                                ],
                              ),
                              style: text.bodySmall?.copyWith(color: t.ink),
                            ),
                            Text(
                              formatAdminDateTime(a.creadoEn),
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Barras horizontales de un mapa estado -> cantidad, de mayor a menor.
class _Bars extends StatelessWidget {
  const _Bars({required this.counts, required this.label});

  final Map<String, int> counts;
  final String Function(String state) label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = context.ram;
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) {
      return Text('Sin datos en esta ventana.', style: text.bodySmall);
    }
    final max = entries.first.value;
    return Column(
      children: [
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Semantics(
              container: true,
              label: '${label(e.key)}: ${e.value}',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(label(e.key), style: text.labelLarge),
                      ),
                      Text('${e.value}', style: numStyle(text.labelLarge!)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 8,
                      child: Stack(
                        children: [
                          Positioned.fill(child: ColoredBox(color: t.line)),
                          FractionallySizedBox(
                            widthFactor: barPercent(e.value, max) / 100,
                            child: ColoredBox(
                              color: t.gold,
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Pending extends StatelessWidget {
  const _Pending({
    required this.label,
    required this.count,
    required this.hint,
    this.last = false,
  });

  final String label;
  final int count;
  final String hint;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = context.ram;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: t.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: text.labelLarge),
                  Text(hint, style: text.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(label: '$count', tone: badgeTone(pendingTone(count))),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// En vivo (contadores del proceso)
// ---------------------------------------------------------------------------

class _LivePanel extends StatelessWidget {
  const _LivePanel({
    required this.runtime,
    required this.data,
    required this.paused,
    required this.updatedAt,
    required this.onTogglePause,
    required this.onRetry,
  });

  final AsyncValue<ObservabilidadRuntime> runtime;
  final ObservabilidadRuntime? data;
  final bool paused;
  final DateTime? updatedAt;
  final VoidCallback onTogglePause;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final r = data;
    final updated = updatedAt == null
        ? ''
        : ' · actualizado ${formatClock(updatedAt!.toUtc().toIso8601String())}';

    final (Color dot, Color fg, String status) = runtime.hasError && !paused
        ? (t.warning, t.warning, 'Sin conexión · reintentando')
        : paused
        ? (t.muted, t.muted, 'En pausa$updated')
        : (t.success, t.success, 'En vivo$updated');

    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    header: true,
                    child: Text('En vivo', style: text.titleSmall),
                  ),
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: dot,
                            shape: BoxShape.circle,
                          ),
                          child: const SizedBox.square(dimension: 8),
                        ),
                        const SizedBox(width: 6),
                        Text(status, style: ramStyle(13, 18, fg, weight: 700)),
                      ],
                    ),
                  ),
                  RamButton(
                    label: paused ? 'Reanudar' : 'Pausar',
                    icon: paused ? LucideIcons.play : LucideIcons.pause,
                    variant: RamButtonVariant.secondary,
                    onPressed: onTogglePause,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Contadores de este proceso: parten de cero en cada reinicio '
                'del servidor.',
                style: text.bodySmall,
              ),
              const SizedBox(height: 16),
              if (runtime.hasError && r == null)
                ProblemAlert(error: runtime.error!, onRetry: onRetry)
              else if (r == null)
                const ListSkeleton(label: 'Cargando contadores')
              else
                _LiveBody(r: r),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveBody extends StatelessWidget {
  const _LiveBody({required this.r});

  final ObservabilidadRuntime r;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final wide = context.screenSize != ScreenSize.compact;

    final counters = <(String, String, bool)>[
      ('Activo hace', formatUptime(r.uptimeSeconds), false),
      ('Peticiones', '${r.requestsTotal}', false),
      ('Errores 4xx', '${r.clientErrors}', false),
      ('Errores 5xx', '${r.serverErrors}', r.serverErrors > 0),
      ('Límites de tasa', '${r.rateLimited}', false),
    ];

    final routes = _RoutesTable(routes: r.routes);
    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Procesos automáticos', style: text.titleSmall),
        const SizedBox(height: 8),
        if (r.jobs.isEmpty)
          Text(
            'Todavía no se ejecutó ninguno desde el arranque.',
            style: text.bodySmall,
          )
        else
          for (final e in r.jobs.entries) _JobRow(name: e.key, job: e.value),
        const SizedBox(height: 16),
        Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            _CountList(
              title: 'Códigos de error',
              empty: 'Ninguno.',
              counts: r.problemCodes,
            ),
            _CountList(
              title: 'Eventos de dominio',
              empty: 'Ninguno.',
              counts: r.events,
              failures: r.consumerFailures,
            ),
          ],
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label: 'Contadores en vivo',
          child: ResponsiveGrid(
            minTileWidth: 140,
            spacing: 12,
            children: [
              for (final (label, value, danger) in counters)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.paper,
                    borderRadius: BorderRadius.circular(RamRadius.xl),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text(label, style: text.bodySmall),
                        const SizedBox(height: 4),
                        Text(
                          value,
                          style:
                              ramStyle(
                                20,
                                26,
                                danger ? t.danger : t.goldText,
                                weight: 700,
                              ).copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: routes),
              const SizedBox(width: 24),
              Expanded(child: side),
            ],
          )
        else ...[
          routes,
          const SizedBox(height: 20),
          side,
        ],
        const SizedBox(height: 20),
        RouteLatencyChart(routes: r.routes),
        const SizedBox(height: 20),
        _BookingIntegration(r: r),
      ],
    );
  }
}

/// «Rutas más usadas»: las 10 con más actividad.
class _RoutesTable extends StatelessWidget {
  const _RoutesTable({required this.routes});

  final List<RuntimeRuta> routes;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = context.ram;
    final compact = context.screenSize == ScreenSize.compact;
    final shown = routes.take(10).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Rutas más usadas', style: text.titleSmall),
        const SizedBox(height: 8),
        if (shown.isEmpty)
          Text('Aún sin tráfico.', style: text.bodySmall)
        else
          Semantics(
            container: true,
            label: 'Rutas con más actividad',
            child: compact
                ? Column(
                    children: [
                      for (final r in shown)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: t.paper,
                              borderRadius: BorderRadius.circular(RamRadius.lg),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    shortRoute(r.route),
                                    style: numStyle(text.labelMedium!),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${r.count} veces · prom. ${r.avgMs} ms · '
                                    'máx. ${r.maxMs} ms · err. '
                                    '${r.clientErrors + r.serverErrors}',
                                    style: numStyle(text.bodySmall!),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
                : _routesTable(context, shown),
          ),
      ],
    );
  }

  Widget _routesTable(BuildContext context, List<RuntimeRuta> shown) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final head = text.labelMedium?.copyWith(fontWeight: FontWeight.w700);
    final num = numStyle(text.bodySmall!);
    Widget cell(Widget child, {bool end = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Align(
        alignment: end ? Alignment.centerRight : Alignment.centerLeft,
        child: child,
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: t.line),
        borderRadius: BorderRadius.circular(RamRadius.lg),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(RamRadius.lg),
        child: Table(
          columnWidths: const {
            0: FlexColumnWidth(2.6),
            1: FlexColumnWidth(1.1),
            2: FlexColumnWidth(1.2),
            3: FlexColumnWidth(1.2),
            4: FlexColumnWidth(0.9),
          },
          border: TableBorder(horizontalInside: BorderSide(color: t.line)),
          children: [
            TableRow(
              decoration: BoxDecoration(color: t.ink.withValues(alpha: 0.04)),
              children: [
                cell(Text('Ruta', style: head)),
                cell(Text('Veces', style: head), end: true),
                cell(Text('Prom.', style: head), end: true),
                cell(Text('Máx.', style: head), end: true),
                cell(Text('Err.', style: head), end: true),
              ],
            ),
            for (final r in shown)
              TableRow(
                children: [
                  cell(
                    Text(
                      shortRoute(r.route),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: num,
                    ),
                  ),
                  cell(Text('${r.count}', style: num), end: true),
                  cell(Text('${r.avgMs} ms', style: num), end: true),
                  cell(Text('${r.maxMs} ms', style: num), end: true),
                  cell(
                    Text(
                      '${r.clientErrors + r.serverErrors}',
                      style: r.serverErrors > 0
                          ? num.copyWith(color: t.danger)
                          : num,
                    ),
                    end: true,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _JobRow extends StatelessWidget {
  const _JobRow({required this.name, required this.job});

  final String name;
  final RuntimeJob job;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final failed = job.lastError != null && job.lastError!.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.paper,
          borderRadius: BorderRadius.circular(RamRadius.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(jobLabel(name), style: text.labelLarge),
              Text(
                failed
                    ? 'Falló: ${job.lastError}'
                    : 'Último ciclo ${_hora(job.lastRunAt)} · '
                          '${job.lastDurationMs ?? 0} ms',
                style: text.bodySmall?.copyWith(
                  color: failed ? t.danger : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lista corta «nombre … cantidad» (códigos de error, eventos de dominio).
class _CountList extends StatelessWidget {
  const _CountList({
    required this.title,
    required this.empty,
    required this.counts,
    this.failures = const {},
  });

  final String title;
  final String empty;
  final Map<String, int> counts;
  final Map<String, int> failures;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = context.ram;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 150, maxWidth: 260),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: text.labelLarge),
          const SizedBox(height: 4),
          if (counts.isEmpty)
            Text(empty, style: text.bodySmall)
          else
            for (final e in counts.entries.take(8))
              Row(
                children: [
                  Expanded(
                    child: Text(
                      e.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: numStyle(text.bodySmall!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${e.value}',
                    style: numStyle(text.bodySmall!).copyWith(
                      color: (failures[e.key] ?? 0) > 0 ? t.danger : null,
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}

/// La integración con Booking tal como la ve este proceso: la suscripción de
/// webhooks hecha al arrancar y el push de stock.
class _BookingIntegration extends StatelessWidget {
  const _BookingIntegration({required this.r});

  final ObservabilidadRuntime r;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final webhook = r.bookingWebhook;
    final stock = r.bookingStock;
    final job = r.jobs['stock-push'];
    final ws = webhook == null ? null : webhookStateInfo(webhook.estado);
    final sm = stock == null ? null : stockModeInfo(stock.modo);
    final ronda = stock?.ultimaRonda;

    final webhookCard = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Webhooks a Booking', style: text.labelLarge),
            if (ws != null)
              StatusBadge(label: ws.label, tone: badgeTone(ws.tone)),
          ],
        ),
        const SizedBox(height: 4),
        if (webhook == null)
          Text(
            'Sin datos todavía: el registro se hace al arrancar.',
            style: text.bodySmall,
          )
        else ...[
          _Line('Dueño', webhook.owner ?? '—'),
          _Line('Destino', webhook.destino ?? '—'),
          _Line('Suscripción', webhook.suscripcionId ?? '—'),
          if (webhook.detalle != null && webhook.detalle!.isNotEmpty)
            _Line('Detalle', webhook.detalle!),
          _Line('Actualizado', _hora(webhook.updatedAt)),
        ],
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => context.go('/admin/webhooks'),
          child: const Text('Ver entregas de webhooks'),
        ),
      ],
    );

    final stockCard = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Push de stock', style: text.labelLarge),
            if (sm != null)
              StatusBadge(label: sm.label, tone: badgeTone(sm.tone)),
          ],
        ),
        const SizedBox(height: 4),
        if (stock == null)
          Text('Sin datos todavía.', style: text.bodySmall)
        else ...[
          _Line('Destino', stock.destino ?? '—'),
          if (stock.serviceId != null) _Line('service_id', stock.serviceId!),
          if (stock.horizonteDias != null)
            _Line('Horizonte', '${stock.horizonteDias} días'),
          _Line(
            'Última ronda',
            ronda == null
                ? 'Ninguna todavía'
                : '${_hora(ronda.en)} · ${ronda.enviados} enviados · '
                      '${ronda.rechazados} rechazados · ${ronda.fallidos} '
                      'fallidos · ${ronda.sinIntentar} sin intentar de '
                      '${ronda.total}',
          ),
          _Line('Vuelos en espera', '${stock.vuelosEnEspera ?? 0}'),
          if (stock.vuelosEnviadosAlgunaVez != null)
            _Line(
              'Vuelos enviados alguna vez',
              '${stock.vuelosEnviadosAlgunaVez}',
            ),
          if (stock.ultimoRechazo != null)
            _Line(
              'Último rechazo',
              '${_hora(stock.ultimoRechazo!.en)} · '
                  '${stock.ultimoRechazo!.texto}',
              color: t.warning,
            ),
          if (stock.ultimoError != null)
            _Line(
              'Último error',
              '${_hora(stock.ultimoError!.en)} · ${stock.ultimoError!.texto}',
              color: t.danger,
            ),
          if (job != null)
            _Line(
              'Proceso',
              '${job.runs} ciclo(s), ${job.failures} con fallo'
                  '${job.lastRunAt != null ? ' · último ${_hora(job.lastRunAt)}' : ''}',
            ),
        ],
      ],
    );

    return Semantics(
      container: true,
      label: 'Integración con Booking',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.paper,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 2,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Integración con Booking',
                      style: text.titleSmall,
                    ),
                  ),
                  Text(
                    'Datos de este proceso: se reinician al reiniciar el '
                    'servidor.',
                    style: text.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, c) => c.maxWidth >= 720
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: webhookCard),
                          const SizedBox(width: 24),
                          Expanded(child: stockCard),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          webhookCard,
                          const SizedBox(height: 16),
                          stockCard,
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 2,
          children: [
            Text(label, style: text.bodySmall),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: numStyle(text.bodySmall!)
                    .copyWith(color: color ?? t.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
