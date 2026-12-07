// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'monto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Monto {

 String get moneda; String get monto;
/// Create a copy of Monto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MontoCopyWith<Monto> get copyWith => _$MontoCopyWithImpl<Monto>(this as Monto, _$identity);

  /// Serializes this Monto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Monto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Monto&&(identical(other.moneda, _this.moneda) || other.moneda == _this.moneda)&&(identical(other.monto, _this.monto) || other.monto == _this.monto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Monto;
  return Object.hash(runtimeType,_this.moneda,_this.monto);
}

@override
String toString() {
  final _this = this as Monto;
  return 'Monto(moneda: ${_this.moneda}, monto: ${_this.monto})';
}


}

/// @nodoc
abstract mixin class $MontoCopyWith<$Res>  {
  factory $MontoCopyWith(Monto value, $Res Function(Monto) _then) = _$MontoCopyWithImpl;
@useResult
$Res call({
 String moneda, String monto
});




}
/// @nodoc
class _$MontoCopyWithImpl<$Res>
    implements $MontoCopyWith<$Res> {
  _$MontoCopyWithImpl(this._self, this._then);

  final Monto _self;
  final $Res Function(Monto) _then;

/// Create a copy of Monto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? moneda = null,Object? monto = null,}) {
  return _then(Monto(
moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Monto].
extension MontoPatterns on Monto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Monto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Monto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Monto value)  $default,){
final _that = this;
switch (_that) {
case _Monto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Monto value)?  $default,){
final _that = this;
switch (_that) {
case _Monto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String moneda,  String monto)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Monto() when $default != null:
return $default(_that.moneda,_that.monto);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String moneda,  String monto)  $default,) {final _that = this;
switch (_that) {
case _Monto():
return $default(_that.moneda,_that.monto);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String moneda,  String monto)?  $default,) {final _that = this;
switch (_that) {
case _Monto() when $default != null:
return $default(_that.moneda,_that.monto);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Monto extends Monto {
  const _Monto({this.moneda = 'USD', this.monto = '0.00'}): super._();
  factory _Monto.fromJson(Map<String, dynamic> json) => _$MontoFromJson(json);

@override@JsonKey() final  String moneda;
@override@JsonKey() final  String monto;

/// Create a copy of Monto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MontoCopyWith<_Monto> get copyWith => __$MontoCopyWithImpl<_Monto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MontoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Monto&&(identical(other.moneda, moneda) || other.moneda == moneda)&&(identical(other.monto, monto) || other.monto == monto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,moneda,monto);
}

@override
String toString() {
    return 'Monto(moneda: $moneda, monto: $monto)';
}


}

/// @nodoc
abstract mixin class _$MontoCopyWith<$Res> implements $MontoCopyWith<$Res> {
  factory _$MontoCopyWith(_Monto value, $Res Function(_Monto) _then) = __$MontoCopyWithImpl;
@override @useResult
$Res call({
 String moneda, String monto
});




}
/// @nodoc
class __$MontoCopyWithImpl<$Res>
    implements _$MontoCopyWith<$Res> {
  __$MontoCopyWithImpl(this._self, this._then);

  final _Monto _self;
  final $Res Function(_Monto) _then;

/// Create a copy of Monto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? moneda = null,Object? monto = null,}) {
  return _then(_Monto(
moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,monto: null == monto ? _self.monto : monto // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
