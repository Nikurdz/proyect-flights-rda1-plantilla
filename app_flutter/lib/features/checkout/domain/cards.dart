/// Ayudas de la tarjeta del pago simulado. El número escrito solo se usa aquí,
/// en el dispositivo, para reconocer la marca y validar la forma: **nunca** se
/// envía, guarda ni registra. A la API solo llega un token del gateway que lleva
/// la marca y el resultado a simular.
library;

import 'package:flutter/foundation.dart' show immutable;

enum CardBrand { visa, mastercard, amex, diners }

extension CardBrandCode on CardBrand {
  /// Código de la API: `VISA`, `MASTERCARD`, `AMEX`, `DINERS`.
  String get code => name.toUpperCase();
}

/// Marca detectada: una vendida, una que existe pero no se vende, o ninguna.
@immutable
class DetectedBrand {
  const DetectedBrand._(this.brand, this.unsupported);

  factory DetectedBrand.of(CardBrand brand) => DetectedBrand._(brand, false);

  static const none = DetectedBrand._(null, false);
  static const unsupportedBrand = DetectedBrand._(null, true);

  final CardBrand? brand;
  final bool unsupported;

  bool get isNone => brand == null && !unsupported;

  @override
  bool operator ==(Object other) =>
      other is DetectedBrand &&
      other.brand == brand &&
      other.unsupported == unsupported;

  @override
  int get hashCode => Object.hash(brand, unsupported);
}

const List<CardBrand> acceptedBrands = [
  CardBrand.visa,
  CardBrand.mastercard,
  CardBrand.amex,
  CardBrand.diners,
];

const Map<CardBrand, String> brandNames = {
  CardBrand.visa: 'Visa',
  CardBrand.mastercard: 'Mastercard',
  CardBrand.amex: 'American Express',
  CardBrand.diners: 'Diners Club',
};

class _BrandRule {
  const _BrandRule(
    this.brand,
    this.prefix,
    this.length,
    this.cvvLength,
    this.groups,
  );

  final CardBrand brand;
  final RegExp prefix;
  final int length;
  final int cvvLength;
  final List<int> groups;
}

final _rules = <_BrandRule>[
  _BrandRule(CardBrand.amex, RegExp('^3[47]'), 15, 4, const [4, 6, 5]),
  _BrandRule(
    CardBrand.diners,
    RegExp('^(36|30[0-5]|3095|38|39)'),
    14,
    3,
    const [4, 6, 4],
  ),
  _BrandRule(CardBrand.visa, RegExp('^4'), 16, 3, const [4, 4, 4, 4]),
  _BrandRule(
    CardBrand.mastercard,
    RegExp(r'^(5[1-5]|2(2[2-9]|[3-6]\d|7[01]|720))'),
    16,
    3,
    const [4, 4, 4, 4],
  ),
];

// Marcas que existen pero no se venden aquí: se reconocen para dar un mensaje claro.
final _unsupported = RegExp('^(6011|65|64[4-9]|35|62|81)');

String onlyDigits(String value) => value.replaceAll(RegExp(r'\D'), '');

_BrandRule? _ruleOf(DetectedBrand detected) {
  final brand = detected.brand;
  if (brand == null) return null;
  return _rules.firstWhere((r) => r.brand == brand);
}

DetectedBrand detectBrand(String input) {
  final digits = onlyDigits(input);
  if (digits.isEmpty) return DetectedBrand.none;
  for (final rule in _rules) {
    if (rule.prefix.hasMatch(digits)) return DetectedBrand.of(rule.brand);
  }
  return _unsupported.hasMatch(digits)
      ? DetectedBrand.unsupportedBrand
      : DetectedBrand.none;
}

int cardLength(DetectedBrand brand) => _ruleOf(brand)?.length ?? 19;

int cvvLength(DetectedBrand brand) => _ruleOf(brand)?.cvvLength ?? 3;

/// Agrupa los dígitos como los imprime la marca, mientras se escribe.
String formatCardNumber(String input) {
  final brand = detectBrand(input);
  var digits = onlyDigits(input);
  final max = cardLength(brand);
  if (digits.length > max) digits = digits.substring(0, max);
  final groups = _ruleOf(brand)?.groups ?? const [4, 4, 4, 4, 3];
  final parts = <String>[];
  var index = 0;
  for (final size in groups) {
    if (index >= digits.length) break;
    final end = index + size > digits.length ? digits.length : index + size;
    parts.add(digits.substring(index, end));
    index += size;
  }
  return parts.join(' ');
}

/// Suma de verificación de Luhn: la que usan los formularios reales.
bool passesLuhn(String input) {
  final digits = onlyDigits(input);
  if (digits.length < 12) return false;
  var sum = 0;
  var doubleIt = false;
  for (var i = digits.length - 1; i >= 0; i--) {
    var n = int.parse(digits[i]);
    if (doubleIt) {
      n *= 2;
      if (n > 9) n -= 9;
    }
    sum += n;
    doubleIt = !doubleIt;
  }
  return sum % 10 == 0;
}

/// "1228" -> "12/28": inserta la barra mientras se escribe.
String formatExpiry(String input) {
  var digits = onlyDigits(input);
  if (digits.length > 4) digits = digits.substring(0, 4);
  if (digits.isEmpty) return '';
  // Un primer dígito mayor que 1 solo puede ser un mes 02-09: "5" -> "05/".
  if (digits.length == 1 && int.parse(digits) > 1) return '0$digits/';
  if (digits.length <= 2) return digits;
  return '${digits.substring(0, 2)}/${digits.substring(2)}';
}

/// Mensaje de error o `null` si el vencimiento es un mes real que no pasó.
String? validateExpiry(String value, DateTime now) {
  final m = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(value);
  if (m == null) return 'Usa el formato MM/AA.';
  final month = int.parse(m.group(1)!);
  final year = 2000 + int.parse(m.group(2)!);
  if (month < 1 || month > 12) return 'El mes no es válido.';
  if (year < now.year || (year == now.year && month < now.month)) {
    return 'La tarjeta está vencida.';
  }
  if (year > now.year + 20) return 'Revisa el año de vencimiento.';
  return null;
}

class CardErrors {
  const CardErrors({this.number, this.holder, this.expiry, this.cvv});

  final String? number;
  final String? holder;
  final String? expiry;
  final String? cvv;

  bool get isEmpty =>
      number == null && holder == null && expiry == null && cvv == null;

  String? operator [](String field) => switch (field) {
    'number' => number,
    'holder' => holder,
    'expiry' => expiry,
    'cvv' => cvv,
    _ => null,
  };
}

CardErrors validateCard({
  required String number,
  required String holder,
  required String expiry,
  required String cvv,
  required DateTime now,
}) {
  final brand = detectBrand(number);
  final digits = onlyDigits(number);
  String? numberError;
  if (digits.isEmpty) {
    numberError = 'Ingresa el número de tu tarjeta.';
  } else if (brand.unsupported) {
    numberError = 'Esta marca de tarjeta no está disponible. Usa Visa, Mastercard, American Express o Diners Club.';
  } else if (brand.isNone) {
    numberError = 'No reconocemos este número. Acepta Visa, Mastercard, American Express y Diners Club.';
  } else if (digits.length != cardLength(brand)) {
    numberError = 'El número debe tener ${cardLength(brand)} dígitos.';
  } else if (!passesLuhn(digits)) {
    numberError = 'El número no es válido. Revisa que no tenga errores.';
  }

  final holderError =
      RegExp(r"^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ' .-]{3,60}$").hasMatch(holder.trim())
      ? null
      : 'Ingresa el nombre tal como aparece en la tarjeta.';

  final needed = cvvLength(brand);
  final cvvError = RegExp('^\\d{$needed}\$').hasMatch(cvv)
      ? null
      : 'Son $needed dígitos.';

  return CardErrors(
    number: numberError,
    holder: holderError,
    expiry: validateExpiry(expiry, now),
    cvv: cvvError,
  );
}

/// Resultado que simulará el gateway con un número de prueba.
enum GatewayOutcome {
  approved,
  declined,
  insufficient,
  expired,
  fraud,
  captureFail,
}

@immutable
class GatewayChoice {
  const GatewayChoice({
    required this.token,
    required this.marca,
    required this.outcome,
  });

  final String token;
  final CardBrand marca;
  final GatewayOutcome outcome;

  @override
  bool operator ==(Object other) =>
      other is GatewayChoice &&
      other.token == token &&
      other.marca == marca &&
      other.outcome == outcome;

  @override
  int get hashCode => Object.hash(token, marca, outcome);
}

class TestNumber {
  const TestNumber(this.number, this.outcome, this.label, this.token);

  final String number;
  final GatewayOutcome outcome;
  final String label;
  final String token;
}

/// Números especiales (como las tarjetas de prueba de los proveedores de pago
/// reales) que hacen fallar al gateway simulado a propósito. Cualquier otro
/// número válido se aprueba.
const testNumbers = <TestNumber>[
  TestNumber(
    '4000000000000002',
    GatewayOutcome.declined,
    'Rechazada por el banco',
    'tok_declined',
  ),
  TestNumber(
    '4000000000009995',
    GatewayOutcome.insufficient,
    'Fondos insuficientes',
    'tok_insufficient',
  ),
  TestNumber(
    '4000000000000069',
    GatewayOutcome.expired,
    'Tarjeta vencida',
    'tok_expired',
  ),
  TestNumber(
    '4100000000000019',
    GatewayOutcome.fraud,
    'Bloqueo antifraude',
    'tok_fraud',
  ),
  TestNumber(
    '4000000000000341',
    GatewayOutcome.captureFail,
    'Aprobada, falla el cobro final',
    'tok_visa_capture_fail',
  ),
];

/// Números de prueba que se aprueban, uno por marca.
const approvedTestNumbers = <({CardBrand brand, String number})>[
  (brand: CardBrand.visa, number: '4111111111111111'),
  (brand: CardBrand.mastercard, number: '5555555555554444'),
  (brand: CardBrand.amex, number: '378282246310005'),
  (brand: CardBrand.diners, number: '36227206271667'),
];

/// Convierte un número validado en el token que se envía; `null` si la marca
/// no se vende.
GatewayChoice? resolveGatewayChoice(String number) {
  final detected = detectBrand(number);
  final brand = detected.brand;
  if (brand == null) return null;
  final digits = onlyDigits(number);
  for (final special in testNumbers) {
    if (special.number == digits) {
      return GatewayChoice(
        token: special.token,
        marca: brand,
        outcome: special.outcome,
      );
    }
  }
  return GatewayChoice(
    token: 'tok_${brand.name}_ok',
    marca: brand,
    outcome: GatewayOutcome.approved,
  );
}
