import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/money/money.dart';

void main() {
  group('Money.parse', () {
    test('convierte decimales sin pasar por double', () {
      expect(Money.parse('123.45').minor, 12345);
      expect(Money.parse('0.07').minor, 7);
      expect(Money.parse('7.5').minor, 750);
      expect(Money.parse('1234').minor, 123400);
      expect(Money.parse('-5.10').minor, -510);
      // 0.1 + 0.2 en double es 0.30000000000000004; aquí es exacto.
      expect((Money.parse('0.10') + Money.parse('0.20')).minor, 30);
      expect(Money.parse('9007199254740.99').minor, 900719925474099);
    });

    test('acepta ceros sobrantes pero no decimales de más', () {
      expect(Money.parse('1.500').minor, 150);
      expect(() => Money.parse('1.005'), throwsFormatException);
    });

    test('rechaza texto que no es un importe', () {
      for (final bad in ['', 'abc', '1,50', '1.', '.5', '1e3']) {
        expect(() => Money.parse(bad), throwsFormatException, reason: bad);
      }
      expect(Money.tryParse('x'), isNull);
      expect(Money.tryParse(null), isNull);
    });
  });

  group('formato USD en-US', () {
    test('agrupa miles y fija dos decimales', () {
      expect(Money.parse('0').format(), r'$0.00');
      expect(Money.parse('5').format(), r'$5.00');
      expect(Money.parse('345.00').format(), r'$345.00');
      expect(Money.parse('1234.5').format(), r'$1,234.50');
      expect(Money.parse('1234567.89').format(), r'$1,234,567.89');
      expect(Money.parse('-1234.56').format(), r'-$1,234.56');
    });

    test('formatMoney devuelve "-" si falta o es inválido', () {
      expect(formatMoney(null), '-');
      expect(formatMoney('no'), '-');
      expect(formatMoney('12.3'), r'$12.30');
      expect(formatMoney('10', currency: 'EUR'), 'EUR 10.00');
    });
  });

  group('aritmética', () {
    test('suma, resta y multiplica en unidades menores', () {
      final fare = Money.parse('89.99');
      expect((fare * 3).toDecimalString(), '269.97');
      expect((fare - Money.parse('0.99')).toDecimalString(), '89.00');
      expect((-fare).toDecimalString(), '-89.99');
      expect(const Money.zero().isZero, isTrue);
    });

    test('toDecimalString devuelve lo que entra', () {
      for (final v in ['0.00', '0.05', '12.30', '-0.99', '1000.00']) {
        expect(Money.parse(v).toDecimalString(), v);
      }
    });

    test('no mezcla monedas y compara', () {
      expect(
        () => Money.parse('1') + Money.parse('1', currency: 'EUR'),
        throwsArgumentError,
      );
      expect(Money.parse('2').compareTo(Money.parse('1')), greaterThan(0));
      expect(Money.parse('1.00'), Money.parse('1'));
    });
  });
}
