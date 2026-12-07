import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/theme/ram_tokens.dart';
import 'package:ram_alliance_app/core/widgets/breakpoints.dart';
import 'package:ram_alliance_app/core/widgets/ram_card.dart';

/// Una columna de [AdminList]: su título, su peso en el ancho y si va a la
/// derecha (importes, acciones).
class AdminColumn {
  const AdminColumn(this.label, {this.flex = 1, this.end = false});

  final String label;
  final double flex;
  final bool end;
}

/// Lista del back office adaptable: en pantallas estrechas (< 600) es una pila
/// de tarjetas; en las demás, una tabla que se desplaza en horizontal cuando
/// no cabe (`min-w-[…]` + `overflow-x-auto` de React).
class AdminList<T> extends StatelessWidget {
  const AdminList({
    required this.label,
    required this.columns,
    required this.items,
    required this.cells,
    required this.card,
    this.minTableWidth = 760,
    super.key,
  });

  /// Nombre de la tabla para lectores de pantalla.
  final String label;
  final List<AdminColumn> columns;
  final List<T> items;

  /// Las celdas de una fila, una por columna.
  final List<Widget> Function(BuildContext context, T item) cells;

  /// La tarjeta de una fila en pantallas estrechas.
  final Widget Function(BuildContext context, T item) card;
  final double minTableWidth;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    if (context.screenSize == ScreenSize.compact) {
      return Semantics(
        container: true,
        label: label,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in items) ...[
              RamCard(
                padding: const EdgeInsets.all(14),
                child: card(context, item),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      );
    }
    final t = context.ram;
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(RamRadius.xl),
          border: Border.all(color: t.line),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(RamRadius.xl),
          child: LayoutBuilder(
            builder: (context, c) {
              final width = math.max(c.maxWidth, minTableWidth);
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: width,
                  child: Table(
                    columnWidths: {
                      for (var i = 0; i < columns.length; i++)
                        i: FlexColumnWidth(columns[i].flex),
                    },
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    border: TableBorder(
                      horizontalInside: BorderSide(color: t.line),
                    ),
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                          color: t.ink.withValues(alpha: 0.04),
                        ),
                        children: [
                          for (final col in columns)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Text(
                                col.label,
                                textAlign: col.end
                                    ? TextAlign.end
                                    : TextAlign.start,
                                style: text.labelMedium?.copyWith(
                                  color: t.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      for (final item in items)
                        TableRow(
                          children: [
                            for (final (i, cell) in cells(
                              context,
                              item,
                            ).indexed)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                child: Align(
                                  alignment: columns[i].end
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: cell,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Pareja «etiqueta / valor» de una tarjeta o de un detalle.
class LabeledValue extends StatelessWidget {
  const LabeledValue({
    required this.label,
    required this.value,
    this.mono = false,
    super.key,
  });

  /// Texto simple como valor.
  factory LabeledValue.text(String label, String value, {bool mono = false}) =>
      LabeledValue(label: label, value: Text(value), mono: mono);

  final String label;
  final Widget value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: text.labelMedium),
        const SizedBox(height: 2),
        DefaultTextStyle.merge(
          style: (text.bodyMedium ?? const TextStyle()).copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: mono ? const [FontFeature.tabularFigures()] : null,
          ),
          child: value,
        ),
      ],
    );
  }
}

/// Un bloque de un detalle: título y contenido.
class DetailSection extends StatelessWidget {
  const DetailSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

/// Una fila resaltada de un detalle (un vuelo, un pasajero).
class DetailRow extends StatelessWidget {
  const DetailRow({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.ram.paper,
        borderRadius: BorderRadius.circular(RamRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: child,
      ),
    ),
  );
}
