import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_date_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/core/widgets/ram_suggest_field.dart';
import 'package:ram_alliance_app/core/widgets/ram_text_field.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart';
import 'package:ram_alliance_app/features/admin/application/system_providers.dart';
import 'package:ram_alliance_app/features/admin/domain/observability_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/trace_models.dart';
import 'package:ram_alliance_app/features/admin/presentation/audit/trace_flow_graph.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_dialogs.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_parts.dart';

String _auditPath(String? correlationId) =>
    correlationId == null || correlationId.isEmpty
    ? '/admin/auditoria'
    : '/admin/auditoria?correlationId=${Uri.encodeQueryComponent(correlationId)}';

/// Trazabilidad (`AdminAuditPage.tsx`): una sola línea de tiempo de eventos,
/// sagas y cambios hechos desde la administración, con el flujo de nodos de
/// cada operación y el mapa general. Solo lectura.
class AdminAuditPage extends ConsumerStatefulWidget {
  const AdminAuditPage({this.query = const {}, super.key});

  /// Parámetros de la URL; `correlationId` abre la línea de tiempo filtrada
  /// por una solicitud.
  final Map<String, String> query;

  @override
  ConsumerState<AdminAuditPage> createState() => _AdminAuditPageState();
}

class _AdminAuditPageState extends ConsumerState<AdminAuditPage> {
  final _numero = TextEditingController();
  final _correlation = TextEditingController();
  final _actor = TextEditingController();
  final _tipo = TextEditingController();
  var _fuente = '';
  var _desde = '';
  var _hasta = '';
  late TrazaForm _applied;
  final _expanded = <String>{};
  TrazaState? _last;

  static String _urlCorrelation(Map<String, String> q) =>
      cleanCorrelation(q['correlationId'] ?? '') ?? '';

  @override
  void initState() {
    super.initState();
    _correlation.text = _urlCorrelation(widget.query);
    _applied = TrazaForm(correlationId: _correlation.text);
  }

  @override
  void didUpdateWidget(AdminAuditPage old) {
    super.didUpdateWidget(old);
    final next = _urlCorrelation(widget.query);
    if (next != _urlCorrelation(old.query)) {
      // Un clic en un id de solicitud: el formulario y la consulta lo siguen.
      _correlation.text = next;
      setState(() => _applied = _applied.copyWith(correlationId: next));
    }
  }

  @override
  void dispose() {
    _numero.dispose();
    _correlation.dispose();
    _actor.dispose();
    _tipo.dispose();
    super.dispose();
  }

  TrazaForm get _draft => TrazaForm(
    numero: _numero.text,
    correlationId: _correlation.text,
    actor: _actor.text,
    tipo: _tipo.text,
    fuente: _fuente,
    desde: _desde,
    hasta: _hasta,
  );

  /// El formulario como se aplica: lo mismo que se envía, sin espacios.
  TrazaForm _normalized(TrazaForm f) {
    final m = toTrazaFiltros(f);
    return TrazaForm(
      numero: m['numero'] ?? '',
      correlationId: m['correlationId'] ?? '',
      actor: m['actor'] ?? '',
      tipo: m['tipo'] ?? '',
      fuente: m['fuente'] ?? '',
      desde: m['desde'] ?? '',
      hasta: m['hasta'] ?? '',
    );
  }

  void _apply() {
    final next = _normalized(_draft);
    setState(() {
      _applied = next;
      _expanded.clear();
    });
    context.go(_auditPath(next.correlationId));
  }

  void _clear() {
    for (final c in [_numero, _correlation, _actor, _tipo]) {
      c.clear();
    }
    setState(() {
      _fuente = '';
      _desde = '';
      _hasta = '';
      _applied = const TrazaForm();
      _expanded.clear();
    });
    context.go(_auditPath(null));
  }

  void _toggle(String key) => setState(() {
    if (!_expanded.remove(key)) _expanded.add(key);
  });

  void _openFlow({String? correlationId, String? numero}) =>
      showAdminDialog<void>(
        context,
        (_) => TracePanelDialog(
          flow: (correlationId: correlationId, numero: numero),
        ),
      );

  void _openMap() => showAdminDialog<void>(
    context,
    (_) => TracePanelDialog(
      mapa: (
        desde: _applied.desde.isEmpty ? null : _applied.desde,
        hasta: _applied.hasta.isEmpty ? null : _applied.hasta,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(adminTrazaProvider(_applied));
    _last = query.value ?? _last;
    final data = _last;
    final items = data?.items ?? const <TrazaItem>[];
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final activeCount = toTrazaFiltros(_applied).length;

    return AdminPage(
      route: '/admin/auditoria',
      description:
          'Todo lo que pasó en el sistema: eventos, procesos y cambios '
          'hechos desde la administración. Los proveedores no se incluyen.',
      actions: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          RamButton(
            label: 'Mapa general',
            icon: LucideIcons.network,
            variant: RamButtonVariant.secondary,
            onPressed: _openMap,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilterPanel(
            defaultOpen: true,
            activeCount: activeCount,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResponsiveGrid(
                  minTileWidth: 230,
                  maxColumns: 4,
                  children: [
                    RamSuggestField(
                      fieldKey: const ValueKey('traza-numero'),
                      label: 'Orden o PNR',
                      hint: 'Ej. el número de orden o ABC123',
                      controller: _numero,
                      suggestions: uniqueSuggestions([
                        for (final i in items) i.numero,
                      ]),
                    ),
                    RamTextField(
                      fieldKey: const ValueKey('traza-correlation'),
                      label: 'Id de solicitud',
                      hint: 'Pega el id de una solicitud',
                      helper:
                          'Sale en cada fila y agrupa todo lo que hizo una '
                          'misma acción.',
                      controller: _correlation,
                    ),
                    RamSuggestField(
                      fieldKey: const ValueKey('traza-actor'),
                      label: 'Quién lo hizo',
                      hint: 'Id de la persona o del sistema',
                      controller: _actor,
                      suggestions: uniqueSuggestions([
                        for (final i in items) i.actorId,
                      ]),
                    ),
                    RamSuggestField(
                      fieldKey: const ValueKey('traza-tipo'),
                      label: 'Tipo',
                      hint: 'Parte del nombre del evento',
                      helper:
                          'Escribe una palabra del Tipo que ves en la tabla.',
                      controller: _tipo,
                      suggestions: uniqueSuggestions([
                        for (final i in items) i.tipo,
                      ]),
                    ),
                    RamDropdown<String>(
                      label: 'Fuente',
                      value: _fuente,
                      items: const {'': 'Todas', ...fuenteLabels},
                      onChanged: (v) => setState(() => _fuente = v),
                    ),
                    RamDateField(
                      fieldKey: const ValueKey('traza-desde'),
                      label: 'Desde (día de Ecuador)',
                      value: _desde,
                      max: _hasta.isEmpty ? null : _hasta,
                      onChanged: (v) => setState(() => _desde = v),
                    ),
                    RamDateField(
                      fieldKey: const ValueKey('traza-hasta'),
                      label: 'Hasta (día de Ecuador)',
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
                    RamButton(label: 'Buscar', onPressed: _apply),
                    RamButton(
                      label: 'Limpiar',
                      variant: RamButtonVariant.secondary,
                      onPressed: _clear,
                    ),
                    // Junto a los filtros, sin desplazar la tabla: el flujo de
                    // la orden o PNR buscados (y el de la solicitud, si se
                    // filtra por ella).
                    if (_applied.numero.isNotEmpty)
                      RamButton(
                        label: 'Ver flujo de ${_applied.numero}',
                        icon: LucideIcons.network,
                        variant: RamButtonVariant.secondary,
                        onPressed: () => _openFlow(numero: _applied.numero),
                      ),
                    if (_applied.correlationId.isNotEmpty)
                      RamButton(
                        label: 'Ver flujo de la solicitud',
                        icon: LucideIcons.network,
                        variant: RamButtonVariant.secondary,
                        onPressed: () =>
                            _openFlow(correlationId: _applied.correlationId),
                      ),
                  ],
                ),
              ],
            ),
          ),
          CsvExportBar(
            note:
                'Más reciente primero, hora de Ecuador. El CSV usa los '
                'filtros aplicados y no contiene datos personales.',
            filenamePrefix: 'trazabilidad',
            fetch: () => ref
                .read(systemRepositoryProvider)
                .exportarTrazaCsv(toTrazaFiltros(_applied)),
          ),
          if (_applied.correlationId.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  liveRegion: true,
                  container: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.goldSoft,
                      borderRadius: BorderRadius.circular(RamRadius.xl),
                      border: Border.all(color: t.gold.withValues(alpha: 0.4)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                const TextSpan(
                                  text: 'Filtrando por la solicitud ',
                                ),
                                TextSpan(
                                  text: _applied.correlationId,
                                  style: numStyleOf(text.bodySmall),
                                ),
                              ],
                            ),
                            style: text.bodySmall?.copyWith(
                              color: t.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextButton(
                            onPressed: () => _openFlow(
                              correlationId: _applied.correlationId,
                            ),
                            child: const Text('Ver flujo'),
                          ),
                          IconButton(
                            tooltip: 'Quitar el filtro de solicitud',
                            icon: const Icon(LucideIcons.x, size: 16),
                            onPressed: () {
                              _correlation.clear();
                              setState(() {
                                _applied = _applied.copyWith(correlationId: '');
                              });
                              context.go(_auditPath(null));
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (query.hasError && data == null)
            ProblemAlert(
              error: query.error!,
              onRetry: () => ref.invalidate(adminTrazaProvider),
            )
          else if (data == null)
            const ListSkeleton(label: 'Cargando la línea de tiempo')
          else if (items.isEmpty)
            const EmptyState(
              icon: LucideIcons.clipboardList,
              title: 'No hay actividad registrada con estos filtros',
              description: 'Prueba con otras fechas o quita algún filtro.',
            )
          else ...[
            if (query.hasError)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ProblemAlert(
                  error: query.error!,
                  onRetry: () => ref.invalidate(adminTrazaProvider),
                ),
              ),
            _Timeline(
              items: items,
              expanded: _expanded,
              onToggle: _toggle,
              onFlow: (id) => _openFlow(correlationId: id),
            ),
            if (data.moreError != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ProblemAlert(error: data.moreError!),
              ),
            if (data.hasMore)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Center(
                  child: RamButton(
                    label: 'Cargar más',
                    variant: RamButtonVariant.secondary,
                    loading: data.loadingMore,
                    onPressed: () => ref
                        .read(adminTrazaProvider(_applied).notifier)
                        .loadMore(),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Línea de tiempo
// ---------------------------------------------------------------------------

// «Ver flujo» va bajo la fecha, en la primera columna (y no en una columna
// propia al final) para que se vea sin desplazar la tabla; el resumen es la
// columna más ancha y puede ocupar varias líneas.
const _cols = <(String, int)>[
  ('Cuándo (hora de Ecuador)', 15),
  ('Fuente', 12),
  ('Tipo', 19),
  ('Estado', 17),
  ('Quién lo hizo', 13),
  ('Referencia', 12),
  ('Resumen', 24),
  ('Id de solicitud', 20),
];
const _tableMinWidth = 1160.0;

StatusBadge _fuenteBadge(String fuente) => StatusBadge(
  label: fuenteLabel(fuente),
  tone: switch (fuente) {
    'saga' => BadgeTone.warning,
    _ => BadgeTone.neutral,
  },
);

class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.items,
    required this.expanded,
    required this.onToggle,
    required this.onFlow,
  });

  final List<TrazaItem> items;
  final Set<String> expanded;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onFlow;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    if (context.screenSize == ScreenSize.compact) {
      return Semantics(
        container: true,
        label: 'Línea de tiempo de eventos, procesos y cambios',
        child: Column(
          children: [
            for (final it in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _TimelineCard(
                  item: it,
                  open: expanded.contains(it.key),
                  onToggle: () => onToggle(it.key),
                  onFlow: onFlow,
                ),
              ),
          ],
        ),
      );
    }
    return Semantics(
      container: true,
      label: 'Línea de tiempo de eventos, procesos y cambios',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(RamRadius.xl),
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: math.max(c.maxWidth, _tableMinWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: t.ink.withValues(alpha: 0.04),
                      ),
                      child: Row(
                        children: [
                          for (final (label, flex) in _cols)
                            Expanded(
                              flex: flex,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                child: Text(
                                  label,
                                  style: text.labelMedium?.copyWith(
                                    color: t.ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    for (final it in items)
                      _TimelineRow(
                        item: it,
                        open: expanded.contains(it.key),
                        onToggle: () => onToggle(it.key),
                        onFlow: onFlow,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.item,
    required this.open,
    required this.onToggle,
    required this.onFlow,
  });

  final TrazaItem item;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<String> onFlow;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final it = item;
    Widget cell(int i, Widget child) => Expanded(
      flex: _cols[i].$2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Align(alignment: Alignment.centerLeft, child: child),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              cell(
                0,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatAdminDateTime(it.en),
                      style: numStyleOf(text.bodySmall),
                    ),
                    if (it.correlationId != null) ...[
                      const SizedBox(height: 6),
                      _FlowButton(item: it, onFlow: onFlow),
                    ],
                  ],
                ),
              ),
              cell(1, _fuenteBadge(it.fuente)),
              cell(2, _TypeCell(item: it, open: open, onToggle: onToggle)),
              cell(3, TraceStatusBadge(estado: it.estado)),
              cell(4, _ActorCell(item: it)),
              cell(
                5,
                Text(
                  it.numero ?? it.referencia ?? '—',
                  style: numStyleOf(text.bodySmall),
                ),
              ),
              cell(6, Text(it.resumen ?? '—', style: text.bodySmall)),
              cell(7, _CorrelationLink(id: it.correlationId)),
            ],
          ),
          if (it.esSaga && open)
            DecoratedBox(
              decoration: BoxDecoration(color: t.paper),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _SagaSteps(item: it),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({
    required this.item,
    required this.open,
    required this.onToggle,
    required this.onFlow,
  });

  final TrazaItem item;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<String> onFlow;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final it = item;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(RamRadius.xl),
        border: Border.all(color: t.line),
        boxShadow: t.shadowCard,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TypeCell(item: it, open: open, onToggle: onToggle),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _fuenteBadge(it.fuente),
                TraceStatusBadge(estado: it.estado),
                Text(
                  formatAdminDateTime(it.en),
                  style: numStyleOf(text.bodySmall),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _ActorCell(item: it),
            if (it.numero != null || it.referencia != null)
              Text(
                'Referencia ${it.numero ?? it.referencia}',
                style: numStyleOf(text.bodySmall),
              ),
            if (it.resumen != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(it.resumen!, style: text.bodySmall),
              ),
            const SizedBox(height: 8),
            _CorrelationLink(id: it.correlationId),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: _FlowButton(item: it, onFlow: onFlow),
            ),
            if (it.esSaga && open) ...[
              const SizedBox(height: 12),
              _SagaSteps(item: it),
            ],
          ],
        ),
      ),
    );
  }
}

/// El tipo de la fila; una saga se despliega para ver sus pasos.
class _TypeCell extends StatelessWidget {
  const _TypeCell({
    required this.item,
    required this.open,
    required this.onToggle,
  });

  final TrazaItem item;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = numStyleOf(text.labelLarge);
    if (!item.esSaga) return Text(item.tipo, style: style);
    final t = context.ram;
    return Semantics(
      button: true,
      expanded: open,
      label: '${open ? 'Ocultar' : 'Ver'} los pasos de la saga ${item.tipo}',
      excludeSemantics: true,
      onTap: onToggle,
      child: InkWell(
        borderRadius: BorderRadius.circular(RamRadius.lg),
        onTap: onToggle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                open ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                size: 14,
                color: t.muted,
              ),
              const SizedBox(width: 4),
              Flexible(child: Text(item.tipo, style: style)),
              const SizedBox(width: 6),
              Text('(${item.pasos.length} pasos)', style: text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActorCell extends StatelessWidget {
  const _ActorCell({required this.item});

  final TrazaItem item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: item.actorTipo ?? '—'),
          if (item.actorId != null)
            TextSpan(
              text: '  ${abbreviateId(item.actorId)}',
              style: numStyleOf(text.bodySmall),
            ),
        ],
      ),
      style: text.bodySmall,
    );
  }
}

/// Un id de solicitud que abre la línea de tiempo filtrada por él.
class _CorrelationLink extends StatelessWidget {
  const _CorrelationLink({required this.id});

  final String? id;

  @override
  Widget build(BuildContext context) {
    final cid = id;
    if (cid == null) return const Text('—');
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Semantics(
      link: true,
      label: 'Ver todo lo que tocó la solicitud $cid',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(RamRadius.lg),
        onTap: () => context.go(_auditPath(cid)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Tooltip(
              message: 'Ver todo lo que tocó esta solicitud',
              child: Text(
                cid,
                style: numStyleOf(text.bodySmall).copyWith(
                  color: t.goldText,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlowButton extends StatelessWidget {
  const _FlowButton({required this.item, required this.onFlow});

  final TrazaItem item;
  final ValueChanged<String> onFlow;

  @override
  Widget build(BuildContext context) {
    final id = item.correlationId;
    return Semantics(
      label: 'Ver flujo de la solicitud ${id ?? ''}',
      button: true,
      excludeSemantics: true,
      onTap: id == null ? null : () => onFlow(id),
      child: RamButton(
        label: 'Ver flujo',
        variant: RamButtonVariant.secondary,
        onPressed: id == null ? null : () => onFlow(id),
      ),
    );
  }
}

/// Los pasos de una saga en orden de ejecución.
class _SagaSteps extends StatelessWidget {
  const _SagaSteps({required this.item});

  final TrazaItem item;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final pasos = [...item.pasos]
      ..sort((a, b) => a.secuencia.compareTo(b.secuencia));
    if (pasos.isEmpty) {
      return Text('Sin pasos registrados.', style: text.bodySmall);
    }
    return Semantics(
      container: true,
      label: 'Pasos de la saga ${item.tipo} en orden de ejecución',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in pasos)
            Builder(
              builder: (context) {
                final e = pasoEstado(p.estado);
                final danger = e.tone == AuditTone.danger;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: danger ? t.dangerSoft.withValues(alpha: 0.6) : null,
                    border: Border(bottom: BorderSide(color: t.line)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${p.secuencia}',
                          style: numStyleOf(text.bodySmall),
                        ),
                        Text(p.nombre, style: text.labelLarge),
                        StatusBadge(
                          label: e.label,
                          tone: auditBadgeTone(e.tone),
                        ),
                        Text(
                          p.duracionMs == null
                              ? '—'
                              : formatDuration(p.duracionMs!),
                          style: numStyleOf(text.bodySmall),
                        ),
                        if (p.detalle != null)
                          Text(p.detalle!, style: text.bodySmall),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Panel con el diagrama (flujo de una operación o mapa general)
// ---------------------------------------------------------------------------

/// El diagrama de un flujo ([flow]) o del mapa general ([mapa]); se actualiza
/// solo cada 10 s mientras está abierto.
class TracePanelDialog extends ConsumerStatefulWidget {
  const TracePanelDialog({this.flow, this.mapa, super.key})
    : assert(
        (flow == null) != (mapa == null),
        'Un panel muestra un flujo o el mapa, no ambos.',
      );

  final FlujoQuery? flow;
  final MapaQuery? mapa;

  @override
  ConsumerState<TracePanelDialog> createState() => _TracePanelDialogState();
}

class _TracePanelDialogState extends ConsumerState<TracePanelDialog> {
  Timer? _timer;

  bool get _isMap => widget.mapa != null;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(traceRefresh, (_) {
      final state = SchedulerBinding.instance.lifecycleState;
      if (state != null && state != AppLifecycleState.resumed) return;
      if (_isMap) {
        ref.invalidate(adminTrazaMapaProvider);
      } else {
        ref.invalidate(adminTrazaFlujoProvider);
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
    final text = Theme.of(context).textTheme;
    final flow = widget.flow;
    final mapa = widget.mapa;
    final subject = flow != null
        ? (flow.numero != null
              ? 'Orden o PNR ${flow.numero}'
              : 'Solicitud ${flow.correlationId}')
        : (mapa!.desde != null || mapa.hasta != null)
        ? 'Periodo ${mapa.desde ?? '…'} a ${mapa.hasta ?? '…'} (días de '
              'Ecuador)'
        : 'Todo el periodo';

    Widget body;
    if (flow != null) {
      final q = ref.watch(adminTrazaFlujoProvider(flow));
      final d = q.value;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (q.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProblemAlert(
                error: q.error!,
                onRetry: () => ref.invalidate(adminTrazaFlujoProvider),
              ),
            ),
          if (d == null && !q.hasError)
            const ListSkeleton(label: 'Cargando el diagrama')
          else if (d != null) ...[
            if (d.correlaciones.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Reúne ${d.correlaciones.length} solicitudes: '
                  '${d.correlaciones.join(', ')}',
                  style: text.bodySmall,
                ),
              ),
            TraceFlowGraph(
              nodos: d.nodos,
              aristas: d.aristas,
              truncado: d.truncado,
            ),
          ],
        ],
      );
    } else {
      final q = ref.watch(adminTrazaMapaProvider(mapa!));
      final d = q.value;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (q.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProblemAlert(
                error: q.error!,
                onRetry: () => ref.invalidate(adminTrazaMapaProvider),
              ),
            ),
          if (d == null && !q.hasError)
            const ListSkeleton(label: 'Cargando el diagrama')
          else if (d != null)
            TraceFlowGraph(nodos: d.nodos, enlaces: d.enlaces),
        ],
      );
    }

    return AdminDialogFrame(
      title: _isMap ? 'Mapa general de comunicación' : 'Flujo de comunicación',
      description:
          '$subject. Se actualiza cada ${traceRefresh.inSeconds} s mientras '
          'este panel está abierto; las horas son de Ecuador.',
      maxWidth: 1100,
      child: body,
    );
  }
}
