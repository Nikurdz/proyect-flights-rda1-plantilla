import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ram_alliance_app/core/money/money.dart';

part 'monto.freezed.dart';
part 'monto.g.dart';

/// Importe como lo envía la API (`MontoDto`): moneda y string decimal.
@freezed
abstract class Monto with _$Monto {
  const factory Monto({
    @Default('USD') String moneda,
    @Default('0.00') String monto,
  }) = _Monto;

  const Monto._();

  factory Monto.fromJson(Map<String, dynamic> json) => _$MontoFromJson(json);

  /// En unidades menores enteras (cero si el texto no es un decimal válido).
  Money get money =>
      Money.tryParse(monto, currency: moneda) ?? Money.zero(currency: moneda);

  /// "$1,234.56".
  String get formatted => formatMoney(monto, currency: moneda);
}
