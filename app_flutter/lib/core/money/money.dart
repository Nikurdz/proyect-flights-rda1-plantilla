import 'package:flutter/foundation.dart' show immutable;

/// Importe en **unidades menores enteras** (centavos), como el backend.
///
/// La API envía los montos como string decimal ("123.45"): se convierte al
/// entrar con [Money.parse] y nunca se usa `double` en los cálculos.
@immutable
class Money implements Comparable<Money> {
  const Money(this.minor, {this.currency = 'USD', this.decimals = 2});

  /// Importe cero en [currency].
  const Money.zero({this.currency = 'USD', this.decimals = 2}) : minor = 0;

  /// Convierte un string decimal ("123.45", "-5", "7.5") sin pasar por double.
  ///
  /// Lanza [FormatException] si el texto no es un número decimal válido o si
  /// trae más decimales de los que admite la moneda.
  factory Money.parse(
    String value, {
    String currency = 'USD',
    int decimals = 2,
  }) {
    final match = _decimal.firstMatch(value.trim());
    if (match == null) {
      throw FormatException('Importe no válido', value);
    }
    final negative = match.group(1) == '-';
    final whole = match.group(2)!;
    final fraction = match.group(3) ?? '';
    if (fraction.length > decimals) {
      // Se aceptan ceros sobrantes ("1.500" con 2 decimales), nada más.
      final extra = fraction.substring(decimals);
      if (extra.replaceAll('0', '').isNotEmpty) {
        throw FormatException('Demasiados decimales', value);
      }
    }
    final padded = fraction.padRight(decimals, '0').substring(0, decimals);
    final units = int.parse('$whole$padded');
    return Money(
      negative ? -units : units,
      currency: currency,
      decimals: decimals,
    );
  }

  /// Como [parse], pero devuelve `null` si el texto no es válido o es nulo.
  static Money? tryParse(
    String? value, {
    String currency = 'USD',
    int decimals = 2,
  }) {
    if (value == null) return null;
    try {
      return Money.parse(value, currency: currency, decimals: decimals);
    } on FormatException {
      return null;
    }
  }

  static final RegExp _decimal = RegExp(r'^([+-])?(\d+)(?:\.(\d+))?$');

  /// Unidades menores (centavos para USD).
  final int minor;
  final String currency;
  final int decimals;

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;

  Money operator +(Money other) {
    _check(other);
    return Money(minor + other.minor, currency: currency, decimals: decimals);
  }

  Money operator -(Money other) {
    _check(other);
    return Money(minor - other.minor, currency: currency, decimals: decimals);
  }

  /// Multiplica por una cantidad entera (pasajeros, equipaje…).
  Money operator *(int times) =>
      Money(minor * times, currency: currency, decimals: decimals);

  Money operator -() => Money(-minor, currency: currency, decimals: decimals);

  void _check(Money other) {
    if (other.currency != currency || other.decimals != decimals) {
      throw ArgumentError('No se pueden mezclar $currency y ${other.currency}');
    }
  }

  /// String decimal de la API: "1234.50".
  String toDecimalString() {
    final abs = minor.abs();
    final digits = abs.toString().padLeft(decimals + 1, '0');
    final whole = digits.substring(0, digits.length - decimals);
    final fraction = digits.substring(digits.length - decimals);
    final sign = minor < 0 ? '-' : '';
    return decimals == 0 ? '$sign$whole' : '$sign$whole.$fraction';
  }

  /// Formato para personas, en-US: "$1,234.56". Otras monedas: "EUR 1,234.56".
  String format() {
    final abs = Money(minor.abs(), currency: currency, decimals: decimals);
    final text = abs.toDecimalString();
    final dot = text.indexOf('.');
    final whole = dot < 0 ? text : text.substring(0, dot);
    final fraction = dot < 0 ? '' : text.substring(dot);
    final grouped = whole.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final prefix = currency.toUpperCase() == 'USD'
        ? r'$'
        : '${currency.toUpperCase()} ';
    return '${minor < 0 ? '-' : ''}$prefix$grouped$fraction';
  }

  @override
  int compareTo(Money other) {
    _check(other);
    return minor.compareTo(other.minor);
  }

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minor == minor &&
      other.currency == currency &&
      other.decimals == decimals;

  @override
  int get hashCode => Object.hash(minor, currency, decimals);

  @override
  String toString() => 'Money(${toDecimalString()} $currency)';
}

/// Equivalente de `formatMoney` del frontend React: "-" si falta o no es válido.
String formatMoney(String? amount, {String currency = 'USD'}) {
  final money = Money.tryParse(amount, currency: currency);
  return money?.format() ?? '-';
}
