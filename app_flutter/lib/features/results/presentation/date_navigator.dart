import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/api/models/catalog.dart';
import 'package:ram_alliance_app/core/api/models/monto.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/time/day_math.dart';
import 'package:ram_alliance_app/core/time/ecuador_time.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/money_text.dart';

/// Los 7 días alrededor del elegido, cada uno con su precio más bajo
/// (`DateNavigator.tsx`). En teléfonos es una fila con desplazamiento.
class DateNavigator extends StatefulWidget {
  const DateNavigator({
    required this.currentDate,
    required this.minDate,
    required this.onSelectDate,
    this.lowestPrice,
    this.alternatives = const [],
    this.label = 'Cambia el día de viaje',
    super.key,
  });

  final String currentDate;
  final String minDate;
  final Monto? lowestPrice;
  final List<FechaAlternativa> alternatives;
  final ValueChanged<String> onSelectDate;
  final String label;

  @override
  State<DateNavigator> createState() => _DateNavigatorState();
}

class _DateNavigatorState extends State<DateNavigator> {
  final _scroll = ScrollController();
  String? _centered;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<String> get _window {
    final list = <String>[];
    for (var offset = -3; offset <= 3; offset++) {
      final d = addDaysToDate(widget.currentDate, offset);
      if (d.compareTo(widget.minDate) >= 0) list.add(d);
    }
    while (list.length < 7) {
      list.add(addDaysToDate(list.isEmpty ? widget.currentDate : list.last, 1));
    }
    return list;
  }

  /// En teléfonos mantiene a la vista el día elegido (como React con
  /// `scrollIntoView`), sin animar si la persona pide menos movimiento.
  void _centerSelected(List<String> days) {
    if (_centered == widget.currentDate) return;
    _centered = widget.currentDate;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final index = days.indexOf(widget.currentDate);
      if (index < 0) return;
      const item = 120.0 + 8;
      final viewport = _scroll.position.viewportDimension;
      final target = (index * item - (viewport - 120) / 2).clamp(
        0.0,
        _scroll.position.maxScrollExtent,
      );
      _scroll.jumpTo(target);
    });
  }

  Future<void> _pick() async {
    final min = parseYmd(widget.minDate);
    final current = parseYmd(widget.currentDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(current.year, current.month, current.day),
      firstDate: DateTime(min.year, min.month, min.day),
      lastDate: DateTime(min.year + 2, min.month, min.day),
      helpText: 'Elegir una fecha',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (picked != null) {
      widget.onSelectDate(
        formatYmd(DateTime.utc(picked.year, picked.month, picked.day)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    final canGoPrevious =
        addDaysToDate(widget.currentDate, -1).compareTo(widget.minDate) >= 0;
    final prices = <String, Monto>{
      if (widget.lowestPrice != null) widget.currentDate: widget.lowestPrice!,
      for (final a in widget.alternatives) a.fecha: a.precioDesde,
    };
    final days = _window;
    final compact = context.screenSize == ScreenSize.compact;
    if (compact) _centerSelected(days);

    Widget stepButton(
      String label,
      IconData icon,
      VoidCallback? onTap, {
      bool iconFirst = true,
    }) {
      final content = [
        if (iconFirst) Icon(icon, size: 16, color: t.ink),
        if (!compact) ...[
          if (iconFirst) const SizedBox(width: 4),
          Text(label, style: text.labelLarge),
          if (!iconFirst) const SizedBox(width: 4),
        ],
        if (!iconFirst) Icon(icon, size: 16, color: t.ink),
      ];
      return Semantics(
        button: true,
        enabled: onTap != null,
        label: 'Ver ${label.toLowerCase()}',
        child: ExcludeSemantics(
          child: Opacity(
            opacity: onTap == null ? 0.35 : 1,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(RamRadius.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(RamRadius.lg),
                    border: Border.all(color: t.lineStrong),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: content,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget dayChip(String day) {
      final selected = day == widget.currentDate;
      final info = describeDay(day);
      final price = prices[day];
      final fg = selected ? t.onInk : t.ink;
      final soft = selected ? t.onInk.withValues(alpha: 0.8) : t.muted;
      return Semantics(
        button: true,
        selected: selected,
        label:
            '${info.weekday} ${info.dayMonth}, '
            '${price != null
                ? 'desde ${price.formatted}'
                : selected
                ? 'día elegido'
                : 'ver vuelos'}',
        child: ExcludeSemantics(
          child: InkWell(
            onTap: () => widget.onSelectDate(day),
            borderRadius: BorderRadius.circular(RamRadius.lg),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: selected ? t.ink : t.paper,
                borderRadius: BorderRadius.circular(RamRadius.lg),
                border: Border.all(color: selected ? t.ink : t.line),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      info.weekday,
                      style: text.bodySmall?.copyWith(color: soft),
                    ),
                    Text(
                      info.dayMonth,
                      style: text.bodyMedium?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (price != null)
                      MoneyText(
                        amount: price.monto,
                        currency: price.moneda,
                        color: fg,
                      )
                    else
                      Text(
                        selected ? 'Día elegido' : 'Ver vuelos',
                        style: text.bodySmall?.copyWith(color: soft),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    header: true,
                    child: Text(widget.label, style: text.titleMedium),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      stepButton(
                        'Día anterior',
                        LucideIcons.chevronLeft,
                        canGoPrevious
                            ? () => widget.onSelectDate(
                                addDaysToDate(widget.currentDate, -1),
                              )
                            : null,
                      ),
                      const SizedBox(width: 8),
                      stepButton(
                        'Día siguiente',
                        LucideIcons.chevronRight,
                        () => widget.onSelectDate(
                          addDaysToDate(widget.currentDate, 1),
                        ),
                        iconFirst: false,
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: 'Elegir una fecha en el calendario',
                        child: ExcludeSemantics(
                          child: InkWell(
                            onTap: _pick,
                            borderRadius: BorderRadius.circular(RamRadius.lg),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  RamRadius.lg,
                                ),
                                border: Border.all(color: t.lineStrong),
                              ),
                              child: SizedBox.square(
                                dimension: 44,
                                child: Icon(
                                  LucideIcons.calendar,
                                  size: 18,
                                  color: t.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (compact)
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    itemCount: days.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) =>
                        SizedBox(width: 120, child: dayChip(days[i])),
                  ),
                )
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < days.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(child: dayChip(days[i])),
                      ],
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
