// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'token_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TokenView {

 String get accessToken; String get tokenType; int get expiresIn;
/// Create a copy of TokenView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TokenViewCopyWith<TokenView> get copyWith => _$TokenViewCopyWithImpl<TokenView>(this as TokenView, _$identity);

  /// Serializes this TokenView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TokenView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TokenView&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.tokenType, _this.tokenType) || other.tokenType == _this.tokenType)&&(identical(other.expiresIn, _this.expiresIn) || other.expiresIn == _this.expiresIn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TokenView;
  return Object.hash(runtimeType,_this.accessToken,_this.tokenType,_this.expiresIn);
}

@override
String toString() {
  final _this = this as TokenView;
  return 'TokenView(accessToken: ${_this.accessToken}, tokenType: ${_this.tokenType}, expiresIn: ${_this.expiresIn})';
}


}

/// @nodoc
abstract mixin class $TokenViewCopyWith<$Res>  {
  factory $TokenViewCopyWith(TokenView value, $Res Function(TokenView) _then) = _$TokenViewCopyWithImpl;
@useResult
$Res call({
 String accessToken, String tokenType, int expiresIn
});




}
/// @nodoc
class _$TokenViewCopyWithImpl<$Res>
    implements $TokenViewCopyWith<$Res> {
  _$TokenViewCopyWithImpl(this._self, this._then);

  final TokenView _self;
  final $Res Function(TokenView) _then;

/// Create a copy of TokenView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessToken = null,Object? tokenType = null,Object? expiresIn = null,}) {
  return _then(TokenView(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,tokenType: null == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String,expiresIn: null == expiresIn ? _self.expiresIn : expiresIn // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TokenView].
extension TokenViewPatterns on TokenView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TokenView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TokenView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TokenView value)  $default,){
final _that = this;
switch (_that) {
case _TokenView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TokenView value)?  $default,){
final _that = this;
switch (_that) {
case _TokenView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accessToken,  String tokenType,  int expiresIn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TokenView() when $default != null:
return $default(_that.accessToken,_that.tokenType,_that.expiresIn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accessToken,  String tokenType,  int expiresIn)  $default,) {final _that = this;
switch (_that) {
case _TokenView():
return $default(_that.accessToken,_that.tokenType,_that.expiresIn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accessToken,  String tokenType,  int expiresIn)?  $default,) {final _that = this;
switch (_that) {
case _TokenView() when $default != null:
return $default(_that.accessToken,_that.tokenType,_that.expiresIn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TokenView implements TokenView {
  const _TokenView({required this.accessToken, this.tokenType = 'Bearer', this.expiresIn = 0});
  factory _TokenView.fromJson(Map<String, dynamic> json) => _$TokenViewFromJson(json);

@override final  String accessToken;
@override@JsonKey() final  String tokenType;
@override@JsonKey() final  int expiresIn;

/// Create a copy of TokenView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TokenViewCopyWith<_TokenView> get copyWith => __$TokenViewCopyWithImpl<_TokenView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TokenViewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TokenView&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.tokenType, tokenType) || other.tokenType == tokenType)&&(identical(other.expiresIn, expiresIn) || other.expiresIn == expiresIn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accessToken,tokenType,expiresIn);
}

@override
String toString() {
    return 'TokenView(accessToken: $accessToken, tokenType: $tokenType, expiresIn: $expiresIn)';
}


}

/// @nodoc
abstract mixin class _$TokenViewCopyWith<$Res> implements $TokenViewCopyWith<$Res> {
  factory _$TokenViewCopyWith(_TokenView value, $Res Function(_TokenView) _then) = __$TokenViewCopyWithImpl;
@override @useResult
$Res call({
 String accessToken, String tokenType, int expiresIn
});




}
/// @nodoc
class __$TokenViewCopyWithImpl<$Res>
    implements _$TokenViewCopyWith<$Res> {
  __$TokenViewCopyWithImpl(this._self, this._then);

  final _TokenView _self;
  final $Res Function(_TokenView) _then;

/// Create a copy of TokenView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessToken = null,Object? tokenType = null,Object? expiresIn = null,}) {
  return _then(_TokenView(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,tokenType: null == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String,expiresIn: null == expiresIn ? _self.expiresIn : expiresIn // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
