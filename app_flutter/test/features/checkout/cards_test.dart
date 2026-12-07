import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/features/checkout/domain/cards.dart';

void main() {
  final now = DateTime(2026, 10, 5);

  group('marca mientras se escribe', () {
    test('reconoce la marca por los primeros dígitos', () {
      expect(detectBrand('4').brand, CardBrand.visa);
      expect(detectBrand('4111 1111').brand, CardBrand.visa);
      expect(detectBrand('51').brand, CardBrand.mastercard);
      expect(detectBrand('2221').brand, CardBrand.mastercard);
      expect(detectBrand('2720').brand, CardBrand.mastercard);
      expect(detectBrand('34').brand, CardBrand.amex);
      expect(detectBrand('37').brand, CardBrand.amex);
      expect(detectBrand('36').brand, CardBrand.diners);
      expect(detectBrand('3056').brand, CardBrand.diners);
    });

    test(
      'marca las que existen pero no se venden y los prefijos desconocidos',
      () {
        expect(detectBrand('6011').unsupported, isTrue); // Discover
        expect(detectBrand('3528').unsupported, isTrue); // JCB
        expect(detectBrand('9').isNone, isTrue);
        expect(detectBrand('').isNone, isTrue);
      },
    );

    test('el código de seguridad tiene 4 dígitos solo en American Express', () {
      expect(cvvLength(DetectedBrand.of(CardBrand.amex)), 4);
      expect(cvvLength(DetectedBrand.of(CardBrand.visa)), 3);
      expect(cvvLength(DetectedBrand.none), 3);
    });
  });

  group('formato', () {
    test('agrupa los dígitos como los imprime la marca', () {
      expect(formatCardNumber('4111'), '4111');
      expect(formatCardNumber('41111'), '4111 1');
      expect(formatCardNumber('4111111111111111'), '4111 1111 1111 1111');
      expect(formatCardNumber('378282246310005'), '3782 822463 10005');
      expect(formatCardNumber('36227206271667'), '3622 720627 1667');
    });

    test('descarta lo que no es dígito y limita el largo', () {
      expect(
        formatCardNumber('4111-1111 abcd 1111 1111 999'),
        '4111 1111 1111 1111',
      );
    });

    test('inserta la barra del vencimiento al escribir', () {
      expect(formatExpiry('1'), '1');
      expect(formatExpiry('5'), '05/');
      expect(formatExpiry('12'), '12');
      expect(formatExpiry('122'), '12/2');
      expect(formatExpiry('1228'), '12/28');
      expect(formatExpiry('12/2899'), '12/28');
    });
  });

  group('validación', () {
    test(
      'Luhn acepta cada número de prueba documentado y rechaza un error',
      () {
        for (final n in approvedTestNumbers) {
          expect(passesLuhn(n.number), isTrue, reason: n.number);
        }
        for (final n in testNumbers) {
          expect(passesLuhn(n.number), isTrue, reason: n.number);
        }
        expect(passesLuhn('4111111111111112'), isFalse);
        expect(passesLuhn('411111'), isFalse);
      },
    );

    test('el vencimiento debe ser un mes real que no pasó', () {
      expect(validateExpiry('12/28', now), isNull);
      expect(validateExpiry('10/26', now), isNull); // este mes aún vale
      expect(validateExpiry('09/26', now), contains('vencida'));
      expect(validateExpiry('13/28', now), contains('mes'));
      expect(validateExpiry('1/2', now), contains('MM/AA'));
      expect(validateExpiry('12/60', now), contains('año'));
    });

    test('acepta una tarjeta completa y señala cada campo malo', () {
      CardErrors check({
        String number = '4111 1111 1111 1111',
        String holder = 'ANA PEREZ',
        String expiry = '12/28',
        String cvv = '123',
      }) => validateCard(
        number: number,
        holder: holder,
        expiry: expiry,
        cvv: cvv,
        now: now,
      );

      expect(check().isEmpty, isTrue);
      expect(check(number: '').number, contains('Ingresa'));
      expect(
        check(number: '4111 1111 1111 111').number,
        contains('16 dígitos'),
      );
      expect(
        check(number: '4111 1111 1111 1112').number,
        contains('no es válido'),
      );
      expect(
        check(number: '6011 0009 9013 9424').number,
        contains('no está disponible'),
      );
      expect(check(number: '9999 9999').number, contains('No reconocemos'));
      expect(check(holder: 'A').holder, isNotNull);
      expect(check(expiry: '01/20').expiry, contains('vencida'));
      expect(check(cvv: '12').cvv, contains('3 dígitos'));
      expect(check(number: '3782 822463 10005').cvv, contains('4 dígitos'));
    });
  });

  group('lo que se envía al gateway', () {
    test('cualquier número válido se aprueba con el token de su marca', () {
      expect(
        resolveGatewayChoice('4111 1111 1111 1111'),
        const GatewayChoice(
          token: 'tok_visa_ok',
          marca: CardBrand.visa,
          outcome: GatewayOutcome.approved,
        ),
      );
      expect(
        resolveGatewayChoice('5555 5555 5555 4444')?.token,
        'tok_mastercard_ok',
      );
      expect(resolveGatewayChoice('378282246310005')?.token, 'tok_amex_ok');
      expect(resolveGatewayChoice('36227206271667')?.token, 'tok_diners_ok');
      // Nunca el número: el token no lo contiene.
      for (final n in approvedTestNumbers) {
        expect(
          resolveGatewayChoice(n.number)?.token,
          isNot(contains(n.number)),
        );
      }
    });

    test('los números especiales simulan un fallo', () {
      expect(
        resolveGatewayChoice('4000 0000 0000 0002')?.token,
        'tok_declined',
      );
      expect(
        resolveGatewayChoice('4000000000009995')?.token,
        'tok_insufficient',
      );
      expect(resolveGatewayChoice('4000000000000069')?.token, 'tok_expired');
      expect(resolveGatewayChoice('4100000000000019')?.token, 'tok_fraud');
      expect(
        resolveGatewayChoice('4000000000000341')?.token,
        'tok_visa_capture_fail',
      );
      expect(
        resolveGatewayChoice('4100000000000019')?.outcome,
        GatewayOutcome.fraud,
      );
    });

    test('rechaza una marca que no se vende', () {
      expect(resolveGatewayChoice('6011000990139424'), isNull);
      expect(resolveGatewayChoice(''), isNull);
    });

    test('el código de la marca es el de la API', () {
      expect(CardBrand.visa.code, 'VISA');
      expect(CardBrand.mastercard.code, 'MASTERCARD');
      expect(CardBrand.amex.code, 'AMEX');
      expect(CardBrand.diners.code, 'DINERS');
    });
  });
}
