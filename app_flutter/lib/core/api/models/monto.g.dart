// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Monto _$MontoFromJson(Map<String, dynamic> json) => _Monto(
  moneda: json['moneda'] as String? ?? 'USD',
  monto: json['monto'] as String? ?? '0.00',
);

Map<String, dynamic> _$MontoToJson(_Monto instance) => <String, dynamic>{
  'moneda': instance.moneda,
  'monto': instance.monto,
};
