import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart' show numStyle;
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/features/admin/application/admin_providers.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_dashboard.dart';
import 'package:ram_alliance_app/features/admin/domain/dashboard_format.dart';
import 'package:ram_alliance_app/features/admin/presentation/dashboard/charts.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_page.dart';

const _windows = [7, 30, 90];

/// Cada cuánto se refresca el resumen mientras la app está a la vista.
const dashboardRefresh = Duration(seconds: 60);

/// Resumen de ventas y operación de los últimos 7, 30 o 90 días
/// (`AdminDashboardPage.tsx`). Solo administradores (la guarda y la API).
class AdminDashboardPage extends ConsumerStatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  ConsumerState<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends ConsumerState<AdminDashboardPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(dashboardRefresh, (_) {
      // No se refresca con la app en segundo plano.
      final state = SchedulerBinding.instance.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) {
        ref.invalidate(adminDashboardProvider);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dias = ref.watch(dashboardDiasProvider);
    final dash = ref.watch(adminDashboardProvider);
    final data = dash.value;
    final updated = data == null || data.generadoEn.isEmpty
        ? 'Actualizar'
        : 'Actualizado ${formatTime(data.generadoEn)}';
    return AdminPage(
      route: '/admin/dashboard',
      description: data == null
          ? 'Ventas y operación de los últimos días (hora de Ecuador).'
          : 'Ventas y operación del ${data.desde} al ${data.hasta} '
                '(hora de Ecuador).',
      actions: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _WindowToggle(
            value: dias,
            onChanged: ref.read(dashboardDiasProvider.notifier).select,
          ),
          RamButton(
            label: updated,
            icon: LucideIcons.refreshCw,
            variant: RamButtonVariant.ghost,
            loading: dash.isLoading && data != null,
            onPressed: () => ref.invalidate(adminDashboardProvider),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (dash.hasError && data == null)
            ProblemAlert(
              error: dash.error!,
              onRetry: () => ref.invalidate(adminDashboardProvider),
            )
          else if (data == null)
            const _DashboardSkeleton()
          else ...[
            if (dash.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ProblemAlert(
                  error: dash.error!,
                  onRetry: () => ref.invalidate(adminDashboardProvider),
                ),
              ),
            DashboardContent(d: data),
          ],
        ],
      ),
    );
  }
}

class _WindowToggle extends StatelessWidget {
  const _WindowToggle({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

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
              for (final w in _windows)
                Semantics(
                  button: true,
                  selected: value == w,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(RamRadius.lg),
                    onTap: () => onChanged(w),
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: 40,
                        minWidth: 64,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: value == w ? t.ink : null,
                        borderRadius: BorderRadius.circular(RamRadius.lg),
                      ),
                      child: Text(
                        '$w días',
                        style: ramStyle(
                          RamType.small,
                          20,
                          value == w ? t.onInk : t.muted,
                          weight: 500,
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

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    Widget block(double h) => DecoratedBox(
      decoration: BoxDecoration(
        color: t.ink.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(RamRadius.xl),
      ),
      child: SizedBox(height: h),
    );
    return Semantics(
      liveRegion: true,
      label: 'Cargando',
      child: Column(
        children: [
          ResponsiveGrid(
            minTileWidth: 170,
            children: [for (var i = 0; i < 10; i++) block(96)],
          ),
          const SizedBox(height: 16),
          ResponsiveGrid(
            minTileWidth: 420,
            maxColumns: 2,
            children: [for (var i = 0; i < 4; i++) block(256)],
          ),
        ],
      ),
    );
  }
}

/// Los indicadores y las gráficas de una ventana.
class DashboardContent extends StatelessWidget {
  const DashboardContent({required this.d, super.key});

  final AdminDashboard d;

  @override
  Widget build(BuildContext context) {
    final k = d.kpis;
    final empty = isEmptyWindow(
      ordenesEmitidas: k.ordenesEmitidas,
      serie: [
        for (final p in d.serie) (ordenes: p.ordenes, ofertas: p.ofertas),
      ],
    );
    final dead = d.webhooks.entregasMuertas;
    final t = context.ram;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (empty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(RamRadius.xl),
                border: Border.all(color: t.lineStrong),
              ),
              child: EmptyState(
                icon: LucideIcons.chartColumn,
                title: 'Sin ventas en los últimos ${d.dias} días',
                description:
                    'Las métricas aparecerán cuando se emitan órdenes.',
              ),
            ),
          ),
        Semantics(
          container: true,
          label: 'Indicadores',
          child: ResponsiveGrid(
            minTileWidth: 168,
            children: [
              Kpi(
                label: 'Ingresos',
                value: centsToUsd(k.ingresosMinor),
                note: 'últimos ${d.dias} días',
              ),
              Kpi(
                label: 'Órdenes emitidas',
                value: formatInt(k.ordenesEmitidas),
              ),
              Kpi(
                label: 'Ticket promedio',
                value: centsToUsd(k.ticketPromedioMinor),
              ),
              Kpi(label: 'Pasajeros', value: formatInt(k.pasajeros)),
              Kpi(
                label: 'Conversión',
                value: formatRate(k.conversion),
                note: 'ofertas que terminan en orden',
              ),
              Kpi(
                label: 'Tasa de cancelación',
                value: formatRate(k.tasaCancelacion),
                tone: rateTone(k.tasaCancelacion, 0.1, 0.25),
              ),
              Kpi(label: 'Reembolsos', value: centsToUsd(k.reembolsosMinor)),
              Kpi(
                label: 'Ocupación futura',
                value: formatRate(k.ocupacionFutura),
                note: 'vuelos programados',
              ),
              Kpi(
                label: 'Vuelos agotados',
                value: formatInt(k.vuelosAgotados),
                tone: k.vuelosAgotados > 0 ? Tone.warning : Tone.neutral,
              ),
              Kpi(
                label: 'Rechazo de pago',
                value: formatRate(k.rechazoDePago),
                tone: rateTone(k.rechazoDePago, 0.15, 0.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ResponsiveGrid(
          minTileWidth: 420,
          maxColumns: 2,
          children: [
            RevenueAreaChart(
              title: 'Ingresos por día',
              days: d.serie,
              formatValue: centsToUsd,
            ),
            DailyBarsChart(
              title: 'Órdenes y cancelaciones por día',
              days: d.serie,
            ),
            HBarsChart(
              title: 'Embudo de conversión',
              valueHeader: 'Cantidad',
              items: [
                for (final e in d.embudo)
                  HBarItem(
                    label: e.etapa,
                    value: e.valor.toDouble(),
                    display: formatInt(e.valor),
                  ),
              ],
              summary:
                  '${d.embudo.map((e) => '${e.etapa}: ${e.valor}').join('; ')}.',
            ),
            DonutChart(
              title: 'Órdenes por estado',
              slices: orderSlices(d.ordenesPorEstado),
            ),
            DonutChart(
              title: 'Pagos por estado',
              slices: paymentSlices(d.pagosPorEstado),
            ),
            DonutChart(
              title: 'Pasajeros por tipo',
              slices: passengerSlices(d.pasajerosPorTipo),
            ),
            HBarsChart(
              title: 'Rutas más reservadas',
              valueHeader: 'Reservas',
              items: [
                for (final r in d.topRutas)
                  HBarItem(
                    label: r.ruta,
                    value: r.reservas.toDouble(),
                    display: formatInt(r.reservas),
                    note:
                        '${r.canceladas} canceladas, '
                        '${centsToUsd((r.ingresos * 100).round())}',
                  ),
              ],
              summary: d.topRutas.isEmpty
                  ? 'Sin reservas.'
                  : 'Primera: ${d.topRutas.first.ruta} con '
                        '${d.topRutas.first.reservas} reservas.',
            ),
            HBarsChart(
              title: 'Ocupación por ruta',
              valueHeader: 'Ocupación',
              max: 1,
              flagText: '≥ 90 %',
              items: [
                for (final r in d.ocupacionPorRuta)
                  HBarItem(
                    label: r.ruta,
                    value: r.ocupacion,
                    display: formatRate(r.ocupacion),
                    highlight: isFull(r.ocupacion),
                    note: '${r.vuelos} vuelos, ${r.libres} asientos libres',
                  ),
              ],
              summary:
                  '${d.ocupacionPorRuta.where((r) => isFull(r.ocupacion)).length} '
                  'de ${d.ocupacionPorRuta.length} rutas con ocupación de 90 % '
                  'o más.',
            ),
          ],
        ),
        const SizedBox(height: 16),
        ResponsiveGrid(
          minTileWidth: 320,
          maxColumns: 3,
          children: [
            Semantics(
              container: true,
              label: 'Posventa',
              child: RamCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Posventa', style: text.titleMedium),
                    const SizedBox(height: 8),
                    _Stat('Maletas extra', formatInt(d.posventa.maletasExtra)),
                    _Stat(
                      'Ingresos por equipaje',
                      centsToUsd(d.posventa.ingresosEquipajeMinor),
                    ),
                    _Stat(
                      'Cambios de fecha',
                      formatInt(d.posventa.cambiosDeFecha),
                    ),
                    _Stat('Cancelaciones', formatInt(d.posventa.cancelaciones)),
                    _Stat('Check-ins', formatInt(d.posventa.checkIns)),
                  ],
                ),
              ),
            ),
            Semantics(
              container: true,
              label: 'Integración',
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(RamRadius.xl),
                  border: dead > 0
                      ? Border.all(color: t.danger, width: 1.5)
                      : null,
                ),
                child: RamCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Avisos a socios (webhooks)',
                        style: text.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      _Stat(
                        'Entregadas',
                        formatInt(d.webhooks.entregasEntregadas),
                      ),
                      _Stat(
                        'Pendientes',
                        formatInt(d.webhooks.entregasPendientes),
                      ),
                      _Stat(
                        'Sin entregar (reintentos agotados)',
                        formatInt(dead),
                        danger: dead > 0,
                        last: true,
                      ),
                      if (dead > 0) ...[
                        const SizedBox(height: 12),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: t.dangerSoft,
                            borderRadius: BorderRadius.circular(RamRadius.lg),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  LucideIcons.triangleAlert,
                                  size: 16,
                                  color: t.danger,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Hay avisos que no llegaron a su destino.',
                                    style: ramStyle(
                                      RamType.small,
                                      20,
                                      t.danger,
                                      weight: 600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: () =>
                                context.go('/admin/webhooks?estado=DEAD'),
                            child: const Text('Ver los avisos sin entregar'),
                          ),
                        ),
                      ],
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => context.go('/admin/webhooks'),
                          child: const Text('Ver suscripciones y entregas'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Un indicador: etiqueta, valor y nota. El color del valor refuerza el texto.
class Kpi extends StatelessWidget {
  const Kpi({
    required this.label,
    required this.value,
    this.tone = Tone.neutral,
    this.note,
    super.key,
  });

  final String label;
  final String value;
  final Tone tone;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final color = switch (tone) {
      Tone.success => t.success,
      Tone.warning => t.warning,
      Tone.danger => t.danger,
      Tone.neutral => t.ink,
    };
    return Semantics(
      container: true,
      label: '$label: $value${note != null ? ', $note' : ''}',
      child: ExcludeSemantics(
        child: RamCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.bodySmall),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: numStyle(
                  ramStyle(RamType.title, 30, color, weight: 600),
                ),
              ),
              if (note != null) ...[
                const SizedBox(height: 2),
                Text(note!, style: text.labelSmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {this.danger = false, this.last = false});

  final String label;
  final String value;
  final bool danger;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: t.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: danger
                    ? text.bodySmall?.copyWith(
                        color: t.danger,
                        fontWeight: FontWeight.w700,
                      )
                    : text.bodySmall,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: numStyle(
                ramStyle(
                  RamType.small,
                  20,
                  danger ? t.danger : t.ink,
                  weight: 600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
