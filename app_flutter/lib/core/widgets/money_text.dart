import 'package:material_ui/material_ui.dart';
import 'package:ram_alliance_app/core/money/money.dart';
import 'package:ram_alliance_app/core/theme/app_theme.dart';

/// Tamaños de un importe (`MoneyText.tsx`).
enum MoneySize {
  sm(12, 700),
  md(14, 600),
  lg(18, 700),
  xl(20, 700),
  xxl(24, 700);

  MoneySize(this.size, this.weight);

  final double size;
  final int weight;
}

/// Importe formateado a partir del string decimal de la API ("$1,234.56").
/// Cifras tabulares para que las columnas de precios se alineen.
class MoneyText extends StatelessWidget {
  const MoneyText({
    required this.amount,
    this.currency = 'USD',
    this.size = MoneySize.md,
    this.color,
    this.strike = false,
    super.key,
  });

  /// Importe decimal ("80.50") o `null` si falta.
  final String? amount;
  final String currency;
  final MoneySize size;
  final Color? color;
  final bool strike;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final ink = color ?? Theme.of(context).textTheme.bodyMedium?.color;
    return Text(
      formatMoney(amount, currency: currency),
      style:
          ramStyle(
            size.size,
            size.size * 1.3,
            ink ?? base.color ?? const Color(0xFF000000),
            weight: size.weight,
          ).copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
            decoration: strike ? TextDecoration.lineThrough : null,
          ),
    );
  }
}

/// Estilo con cifras tabulares (`.num` de React).
TextStyle numStyle(TextStyle style) =>
    style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
