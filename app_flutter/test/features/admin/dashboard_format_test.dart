import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ram_alliance_app/features/admin/domain/dashboard_format.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es_EC'));

  test('formatea centavos como USD y lo inválido como guion', () {
    expect(centsToUsd(123456), r'$1,234.56');
    expect(centsToUsd(0), r'$0.00');
    expect(centsToUsd(null), '—');
    expect(centsToUsd(double.nan), '—');
  });

  test('las tasas nulas se muestran como guion', () {
    expect(formatRate(null), '—');
    expect(formatRate(0.5), contains('50'));
    expect(formatRate(0.1234), '12,3 %');
  });

  test('compacta los valores del eje', () {
    expect(compactUsd(50000), r'$500');
    expect(compactUsd(150000), r'$1.5 k');
    expect(compactUsd(250000000), r'$2.5 M');
  });

  test('acorta fechas y calcula máximos redondos', () {
    expect(shortDay('2026-10-07'), '07/10');
    expect(shortDay('hoy'), 'hoy');
    expect(niceMax(0), 1);
    expect(niceMax(37), 50);
    expect(niceMax(120), 200);
    expect(niceMax(1), 1);
  });

  test('marca la ocupación de 90 % o más', () {
    expect(isFull(0.9), isTrue);
    expect(isFull(0.89), isFalse);
  });

  test('arma trozos ordenados y sin ceros', () {
    final s = toSlices({'A': 1, 'B': 5, 'C': 0}, (k) => k.toLowerCase());
    expect([for (final x in s) x.key], ['B', 'A']);
    expect(orderSlices({'EMITIDA': 2}).first.label, 'Confirmada');
    expect(paymentSlices({'CAPTURADO': 1}).first.label, 'Capturado');
    expect(passengerSlices({'ADULT': 3}).first.label, 'Adulto');
    expect(toSlices(null, (k) => k), isEmpty);
  });

  test('calcula partes y ventanas vacías', () {
    expect(sharePct(1, 0), '0 %');
    expect(sharePct(1, 4), contains('25'));
    expect(sharePct(1, 3), '33,3 %');
    expect(
      isEmptyWindow(
        ordenesEmitidas: 0,
        serie: const [(ordenes: 0, ofertas: 0)],
      ),
      isTrue,
    );
    expect(isEmptyWindow(ordenesEmitidas: 1, serie: const []), isFalse);
    expect(
      isEmptyWindow(
        ordenesEmitidas: 0,
        serie: const [(ordenes: 0, ofertas: 2)],
      ),
      isFalse,
    );
  });

  test('el tono de una tasa sube con el umbral y sin dato queda neutro', () {
    expect(rateTone(null, 0.1, 0.25), Tone.neutral);
    expect(rateTone(0.05, 0.1, 0.25), Tone.success);
    expect(rateTone(0.1, 0.1, 0.25), Tone.warning);
    expect(rateTone(0.3, 0.1, 0.25), Tone.danger);
  });

  test('formatInt agrupa los miles al estilo de Ecuador', () {
    expect(formatInt(null), '—');
    expect(formatInt(12345), '12.345');
  });
}
