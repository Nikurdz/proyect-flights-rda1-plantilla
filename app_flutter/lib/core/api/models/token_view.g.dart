// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'token_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TokenView _$TokenViewFromJson(Map<String, dynamic> json) => _TokenView(
  accessToken: json['accessToken'] as String,
  tokenType: json['tokenType'] as String? ?? 'Bearer',
  expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$TokenViewToJson(_TokenView instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'tokenType': instance.tokenType,
      'expiresIn': instance.expiresIn,
    };
