import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart' show numStyle;
import 'package:ram_alliance_app/core/widgets/problem_alert.dart';
import 'package:ram_alliance_app/core/widgets/ram_button.dart';
import 'package:ram_alliance_app/core/widgets/ram_dropdown.dart';
import 'package:ram_alliance_app/core/widgets/ram_suggest_field.dart';
import 'package:ram_alliance_app/core/widgets/states.dart';
import 'package:ram_alliance_app/core/widgets/status_badge.dart';
import 'package:ram_alliance_app/features/admin/application/system_providers.dart';
import 'package:ram_alliance_app/features/admin/domain/admin_errors.dart';
import 'package:ram_alliance_app/features/admin/domain/observability_logic.dart';
import 'package:ram_alliance_app/features/admin/domain/system_models.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_dialogs.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_list.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_page.dart';
import 'package:ram_alliance_app/features/admin/presentation/widgets/admin_parts.dart';

const _estadoLabel = {
  'PENDING': 'Pendiente',
  'DELIVERED': 'Entregada',
  'DEAD': 'Sin entregar',
};

BadgeTone _estadoTone(String estado) => switch (estado) {
  'DELIVERED' => BadgeTone.success,
  'PENDING' => BadgeTone.warning,
  'DEAD' => BadgeTone.danger,
  _ => BadgeTone.neutral,
};

String _fecha(String? iso) =>
    iso == null || iso.isEmpty ? '—' : formatAdminDateTime(iso);

/// Webhooks (`AdminWebhooksPage.tsx`): lo que llegó a cada receptor de avisos
/// (Booking entre ellos) y el reintento de lo que no llegó. Se actualiza solo
/// al ritmo del despachador (15 s). `?estado=DEAD` abre filtrado por las
/// entregas sin entregar (el dashboard enlaza así).
class AdminWebhooksPage extends ConsumerStatefulWidget {
  const AdminWebhooksPage({this.query = const {}, super.key});

  final Map<String, String> query;

  @override
  ConsumerState<AdminWebhooksPage> createState() => _AdminWebhooksPageState();
}

class _AdminWebhooksPageState extends ConsumerState<AdminWebhooksPage> {
  final _tipo = TextEditingController();
  final _owner = TextEditingController();
  Timer? _timer;
  late String _estadoDraft;
  late ({String estado, String tipo, String owner}) _applied;
  WebhookSuscripcion? _suscripcion;
  var _pagina = 1;
  var _retrying = false;
  Object? _retryError;
  DateTime? _updatedAt;
  Object? _seen;
  WebhookEntregasPagina? _last;

  static String _estadoFromQuery(Map<String, String> q) =>
      estadosEntrega.contains(q['estado']) ? q['estado']! : '';

  @override
  void initState() {
    super.initState();
    _estadoDraft = _estadoFromQuery(widget.query);
    _tipo.text = widget.query['tipo'] ?? '';
    _owner.text = widget.query['owner'] ?? '';
    _applied = (
      estado: _estadoDraft,
      tipo: _tipo.text.trim(),
      owner: _owner.text.trim(),
    );
    _timer = Timer.periodic(webhooksRefresh, (_) {
      // No se refresca con la app en segundo plano.
      final state = SchedulerBinding.instance.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) _refresh();
    });
  }

  @override
  void didUpdateWidget(AdminWebhooksPage old) {
    super.didUpdateWidget(old);
    final next = _estadoFromQuery(widget.query);
    if (next != _estadoFromQuery(old.query)) {
      setState(() {
        _estadoDraft = next;
        _applied = (estado: next, tipo: _applied.tipo, owner: _applied.owner);
        _pagina = 1;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tipo.dispose();
    _owner.dispose();
    super.dispose();
  }

  void _refresh() {
    ref
      ..invalidate(adminWebhookSuscripcionesProvider)
      ..invalidate(adminWebhookEntregasProvider);
  }

  void _apply() => setState(() {
    _applied = (
      estado: _estadoDraft,
      tipo: _tipo.text.trim(),
      owner: _owner.text.trim(),
    );
    _pagina = 1;
  });

  void _clear() {
    _tipo.clear();
    _owner.clear();
    setState(() {
      _estadoDraft = '';
      _applied = (estado: '', tipo: '', owner: '');
      _suscripcion = null;
      _pagina = 1;
    });
  }

  Future<void> _retry(WebhookEntrega d) async {
    setState(() {
      _retrying = true;
      _retryError = null;
    });
    try {
      final r = await ref
          .read(systemRepositoryProvider)
          .reintentarEntrega(d.deliveryId);
      _refresh();
      if (mounted) {
        showAdminToast(
          context,
          '${d.tipo}${d.pnr != null ? ' (${d.pnr})' : ''}: ${r.mensaje}',
        );
      }
    } on Object catch (error) {
      if (mounted) setState(() => _retryError = error);
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subs = ref.watch(adminWebhookSuscripcionesProvider);
    final entregas = ref.watch(
      adminWebhookEntregasProvider((
        estado: _applied.estado,
        tipo: _applied.tipo,
        owner: _applied.owner,
        suscripcionId: _suscripcion?.suscripcionId,
        pagina: _pagina,
      )),
    );
    final fresh = entregas.value;
    if (fresh != null && !identical(fresh, _seen)) {
      _seen = fresh;
      _updatedAt = DateTime.now();
    }
    _last = fresh ?? _last;
    final data = _last;
    final text = Theme.of(context).textTheme;
    final subItems = subs.value ?? const <WebhookSuscripcion>[];
    final activeFilters =
        (_applied.estado.isNotEmpty ? 1 : 0) +
        (_applied.tipo.isNotEmpty ? 1 : 0) +
        (_applied.owner.isNotEmpty ? 1 : 0);

    return AdminPage(
      route: '/admin/webhooks',
      description:
          'Los webhooks son los avisos automáticos que enviamos a socios como '
          'Booking cuando algo cambia, por ejemplo una reserva cancelada. '
          'Cada aviso enviado es una entrega. «Reintentar» vuelve a enviar '
          'una entrega que no llegó.',
      actions: RamButton(
        label: _updatedAt == null
            ? 'Actualizar'
            : 'Actualizar · ${formatClock(_updatedAt!.toUtc().toIso8601String())}',
        icon: LucideIcons.refreshCw,
        variant: RamButtonVariant.secondary,
        loading: entregas.isLoading && data != null,
        onPressed: _refresh,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _RetryRules(),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text('Suscripciones', style: text.titleMedium),
          ),
          const SizedBox(height: 8),
          if (subs.hasError && !subs.hasValue)
            ProblemAlert(
              error: subs.error!,
              onRetry: () => ref.invalidate(adminWebhookSuscripcionesProvider),
            )
          else if (!subs.hasValue)
            const ListSkeleton(label: 'Cargando suscripciones')
          else if (subItems.isEmpty)
            const EmptyState(
              icon: LucideIcons.send,
              title: 'No hay suscripciones registradas',
              description:
                  'Cuando un socio se suscriba a los avisos, aparecerá aquí.',
            )
          else
            AdminList<WebhookSuscripcion>(
              label: 'Suscripciones de webhooks',
              minTableWidth: 1000,
              columns: const [
                AdminColumn('Dueño', flex: 1.8),
                AdminColumn('URL', flex: 2.2),
                AdminColumn('Versión', flex: 0.9),
                AdminColumn('Activa', flex: 0.8),
                AdminColumn('Eventos', flex: 1.4),
                AdminColumn('Entregas', flex: 2),
                AdminColumn('Acciones', flex: 1.4, end: true),
              ],
              items: subItems,
              cells: (context, s) => [
                _SubOwner(
                  sub: s,
                  selected: _suscripcion?.suscripcionId == s.suscripcionId,
                ),
                Text(s.url, style: numStyle(text.bodySmall!)),
                Text('v${s.apiVersion}', style: text.labelLarge),
                _ActiveBadge(active: s.activa),
                _EventsToggle(events: s.eventos),
                _DeliveryCounts(counts: s.entregas),
                _PickButton(
                  sub: s,
                  onPressed: () => setState(() {
                    _suscripcion = s;
                    _pagina = 1;
                  }),
                ),
              ],
              card: (context, s) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _SubOwner(
                          sub: s,
                          selected:
                              _suscripcion?.suscripcionId == s.suscripcionId,
                        ),
                      ),
                      _ActiveBadge(active: s.activa),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${s.url} · v${s.apiVersion}',
                    style: numStyle(text.bodySmall!),
                  ),
                  const SizedBox(height: 8),
                  _EventsToggle(events: s.eventos),
                  const SizedBox(height: 8),
                  _DeliveryCounts(counts: s.entregas),
                  const SizedBox(height: 10),
                  _PickButton(
                    sub: s,
                    expand: true,
                    onPressed: () => setState(() {
                      _suscripcion = s;
                      _pagina = 1;
                    }),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 28),
          Semantics(
            header: true,
            child: Text(
              'Entregas (más recientes primero)',
              style: text.titleMedium,
            ),
          ),
          const SizedBox(height: 8),
          FilterPanel(
            defaultOpen: true,
            activeCount: activeFilters,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ResponsiveGrid(
                  minTileWidth: 230,
                  maxColumns: 3,
                  children: [
                    RamDropdown<String>(
                      label: 'Estado',
                      value: _estadoDraft,
                      items: {
                        '': 'Todos',
                        for (final e in estadosEntrega) e: _estadoLabel[e]!,
                      },
                      onChanged: (v) => setState(() => _estadoDraft = v),
                    ),
                    RamSuggestField(
                      fieldKey: const ValueKey('hooks-tipo'),
                      label: 'Tipo de evento',
                      hint: 'Parte del nombre del evento',
                      maxLength: 40,
                      controller: _tipo,
                      suggestions: uniqueSuggestions([
                        for (final s in subItems) ...s.eventos,
                        for (final e in data?.items ?? const <WebhookEntrega>[])
                          e.tipo,
                      ]),
                    ),
                    RamSuggestField(
                      fieldKey: const ValueKey('hooks-owner'),
                      label: 'Dueño',
                      hint: 'Id del socio o de la persona',
                      maxLength: 100,
                      controller: _owner,
                      suggestions: uniqueSuggestions([
                        for (final s in subItems) s.owner,
                        for (final e in data?.items ?? const <WebhookEntrega>[])
                          e.owner,
                      ]),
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
          if (_suscripcion != null)
            AdminNote(
              live: true,
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Solo las entregas de la suscripción de '
                    '${_suscripcion!.owner} (${_suscripcion!.url}).',
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _suscripcion = null;
                      _pagina = 1;
                    }),
                    child: const Text('Ver todas'),
                  ),
                ],
              ),
            ),
          if (_retryError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProblemAlert(
                error: _retryError!,
                message: adminErrorMessage(
                  _retryError,
                  AdminContext.reintentarWebhook,
                ),
              ),
            ),
          if (entregas.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProblemAlert(
                error: entregas.error!,
                onRetry: () => ref.invalidate(adminWebhookEntregasProvider),
              ),
            ),
          if (data == null && !entregas.hasError)
            const ListSkeleton(label: 'Cargando entregas')
          else if (data != null && data.items.isEmpty)
            const EmptyState(
              icon: LucideIcons.send,
              title: 'No hay entregas con estos filtros',
              description: 'Cambia el estado o el tipo de evento.',
            )
          else if (data != null) ...[
            AdminList<WebhookEntrega>(
              label: 'Entregas de webhooks',
              minTableWidth: 1200,
              columns: const [
                AdminColumn('Fecha (hora de Ecuador)', flex: 1.4),
                AdminColumn('Tipo / dueño', flex: 1.8),
                AdminColumn('PNR / orden socio', flex: 1.5),
                AdminColumn('Estado', flex: 1.3),
                AdminColumn('Intentos', flex: 1, end: true),
                AdminColumn('Último código / error', flex: 2),
                AdminColumn('Próximo intento', flex: 1.4),
                AdminColumn('Acciones', end: true),
              ],
              items: data.items,
              cells: (context, d) => [
                Text(_fecha(d.creadaEn), style: numStyle(text.bodySmall!)),
                _DeliveryType(d: d),
                _DeliveryRefs(d: d),
                _DeliveryState(d: d),
                Text('${d.intentos}', style: numStyle(text.bodyMedium!)),
                _LastResult(d: d),
                Text(
                  _fecha(d.proximoIntento),
                  style: numStyle(text.bodySmall!),
                ),
                _RetryButton(d: d, busy: _retrying, onPressed: () => _retry(d)),
              ],
              card: (context, d) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: _DeliveryType(d: d)),
                      _DeliveryState(d: d),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_fecha(d.creadaEn)} · ${d.intentos} intento(s)',
                    style: numStyle(text.bodySmall!),
                  ),
                  const SizedBox(height: 6),
                  _DeliveryRefs(d: d),
                  const SizedBox(height: 6),
                  _LastResult(d: d),
                  if (d.proximoIntento != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Próximo intento: ${_fecha(d.proximoIntento)}',
                      style: numStyle(text.bodySmall!),
                    ),
                  ],
                  if (d.estado == 'DEAD' || d.estado == 'PENDING') ...[
                    const SizedBox(height: 10),
                    _RetryButton(
                      d: d,
                      busy: _retrying,
                      expand: true,
                      onPressed: () => _retry(d),
                    ),
                  ],
                ],
              ),
            ),
            PaginationBar(
              label: 'Paginación de entregas',
              summary:
                  '${data.total} entrega(s) · página ${data.pagina} de '
                  '${data.totalPaginas}',
              canPrevious: _pagina > 1 && !entregas.isLoading,
              canNext: _pagina < data.totalPaginas && !entregas.isLoading,
              onPrevious: () => setState(() => _pagina = _pagina - 1),
              onNext: () => setState(() => _pagina = _pagina + 1),
            ),
          ],
        ],
      ),
    );
  }
}

/// «Cuándo se reintenta una entrega», plegado.
class _RetryRules extends StatefulWidget {
  const _RetryRules();

  @override
  State<_RetryRules> createState() => _RetryRulesState();
}

class _RetryRulesState extends State<_RetryRules> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(RamRadius.xl),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            child: InkWell(
              borderRadius: BorderRadius.circular(RamRadius.xl),
              onTap: () => setState(() => _open = !_open),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Cuándo se reintenta una entrega',
                          style: text.labelLarge,
                        ),
                      ),
                      Icon(
                        _open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                        size: 16,
                        color: t.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                'El sistema envía cada ${webhooksRefresh.inSeconds} s y, si '
                'el socio no responde bien, reintenta a 1 min, 5 min, 30 '
                'min, 2 h y 6 h. Después de eso la entrega queda «Sin '
                'entregar» y se puede reintentar a mano. Esta página se '
                'actualiza sola con el mismo ritmo. Las horas se muestran en '
                'hora de Ecuador.',
                style: text.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

class _SubOwner extends StatelessWidget {
  const _SubOwner({required this.sub, required this.selected});

  final WebhookSuscripcion sub;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(sub.owner, style: numStyle(text.labelLarge!)),
        Text('Creada ${_fecha(sub.creadaEn)}', style: text.bodySmall),
        if (selected)
          Text(
            'Viendo sus entregas',
            style: text.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
      ],
    );
  }
}

class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) => StatusBadge(
    label: active ? 'Sí' : 'No',
    tone: active ? BadgeTone.success : BadgeTone.neutral,
  );
}

/// «N evento(s)»: despliega la lista de eventos a los que está suscrita.
class _EventsToggle extends StatefulWidget {
  const _EventsToggle({required this.events});

  final List<String> events;

  @override
  State<_EventsToggle> createState() => _EventsToggleState();
}

class _EventsToggleState extends State<_EventsToggle> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = context.ram;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          child: InkWell(
            borderRadius: BorderRadius.circular(RamRadius.lg),
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _open ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                    size: 14,
                    color: t.muted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.events.length} evento(s)',
                    style: text.labelLarge,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_open)
          for (final e in widget.events)
            Text(e, style: numStyle(text.bodySmall!)),
      ],
    );
  }
}

class _DeliveryCounts extends StatelessWidget {
  const _DeliveryCounts({required this.counts});

  final WebhookEntregasConteo counts;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      StatusBadge(
        label: '${counts.entregadas} entregadas',
        tone: BadgeTone.success,
      ),
      StatusBadge(
        label: '${counts.pendientes} pendientes',
        tone: BadgeTone.warning,
      ),
      StatusBadge(
        label: '${counts.muertas} sin entregar',
        tone: counts.muertas > 0 ? BadgeTone.danger : BadgeTone.neutral,
      ),
    ],
  );
}

class _PickButton extends StatelessWidget {
  const _PickButton({
    required this.sub,
    required this.onPressed,
    this.expand = false,
  });

  final WebhookSuscripcion sub;
  final VoidCallback onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Ver las entregas de ${sub.owner}',
    button: true,
    excludeSemantics: true,
    onTap: onPressed,
    child: RamButton(
      label: 'Ver entregas',
      variant: RamButtonVariant.secondary,
      expand: expand,
      onPressed: onPressed,
    ),
  );
}

class _DeliveryType extends StatelessWidget {
  const _DeliveryType({required this.d});

  final WebhookEntrega d;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(d.tipo, style: numStyle(text.labelLarge!)),
        Text(d.owner ?? '—', style: numStyle(text.bodySmall!)),
      ],
    );
  }
}

class _DeliveryRefs extends StatelessWidget {
  const _DeliveryRefs({required this.d});

  final WebhookEntrega d;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(d.pnr ?? '—', style: numStyle(text.labelLarge!)),
        Text(d.partnerOrderId ?? '—', style: numStyle(text.bodySmall!)),
      ],
    );
  }
}

class _DeliveryState extends StatelessWidget {
  const _DeliveryState({required this.d});

  final WebhookEntrega d;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusBadge(
          label: _estadoLabel[d.estado] ?? d.estado,
          tone: _estadoTone(d.estado),
        ),
        if (d.entregadaEn != null)
          Text(_fecha(d.entregadaEn), style: numStyle(text.bodySmall!)),
      ],
    );
  }
}

/// Último código HTTP y error del receptor.
class _LastResult extends StatelessWidget {
  const _LastResult({required this.d});

  final WebhookEntrega d;

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final code = d.ultimoCodigo;
    final error = d.ultimoError;
    if (code == null && (error == null || error.isEmpty)) {
      return const Text('—');
    }
    final ok = code != null && code >= 200 && code < 300;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (code != null)
          Text(
            'HTTP $code',
            style: numStyle(text.labelLarge!)
                .copyWith(color: ok ? t.success : t.danger),
          ),
        if (error != null && error.isNotEmpty)
          Text(
            error.length > 120 ? '${error.substring(0, 120)}…' : error,
            style: text.bodySmall?.copyWith(color: t.danger),
          ),
      ],
    );
  }
}

class _RetryButton extends StatelessWidget {
  const _RetryButton({
    required this.d,
    required this.busy,
    required this.onPressed,
    this.expand = false,
  });

  final WebhookEntrega d;
  final bool busy;
  final VoidCallback onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    if (d.estado != 'DEAD' && d.estado != 'PENDING') {
      return const SizedBox.shrink();
    }
    return Semantics(
      label: 'Reintentar la entrega ${d.tipo} ${d.pnr ?? d.deliveryId}',
      button: true,
      excludeSemantics: true,
      onTap: busy ? null : onPressed,
      child: RamButton(
        label: 'Reintentar',
        variant: d.estado == 'DEAD'
            ? RamButtonVariant.danger
            : RamButtonVariant.secondary,
        expand: expand,
        onPressed: busy ? null : onPressed,
      ),
    );
  }
}
