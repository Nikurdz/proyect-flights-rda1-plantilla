// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cliente.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ClienteView {

 String get clienteId; String get correo; bool get correoVerificado; String get nombres; String get apellidos; String get numeroSocio; bool get consentimientoMarketing;
/// Create a copy of ClienteView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClienteViewCopyWith<ClienteView> get copyWith => _$ClienteViewCopyWithImpl<ClienteView>(this as ClienteView, _$identity);

  /// Serializes this ClienteView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ClienteView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClienteView&&(identical(other.clienteId, _this.clienteId) || other.clienteId == _this.clienteId)&&(identical(other.correo, _this.correo) || other.correo == _this.correo)&&(identical(other.correoVerificado, _this.correoVerificado) || other.correoVerificado == _this.correoVerificado)&&(identical(other.nombres, _this.nombres) || other.nombres == _this.nombres)&&(identical(other.apellidos, _this.apellidos) || other.apellidos == _this.apellidos)&&(identical(other.numeroSocio, _this.numeroSocio) || other.numeroSocio == _this.numeroSocio)&&(identical(other.consentimientoMarketing, _this.consentimientoMarketing) || other.consentimientoMarketing == _this.consentimientoMarketing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ClienteView;
  return Object.hash(runtimeType,_this.clienteId,_this.correo,_this.correoVerificado,_this.nombres,_this.apellidos,_this.numeroSocio,_this.consentimientoMarketing);
}

@override
String toString() {
  final _this = this as ClienteView;
  return 'ClienteView(clienteId: ${_this.clienteId}, correo: ${_this.correo}, correoVerificado: ${_this.correoVerificado}, nombres: ${_this.nombres}, apellidos: ${_this.apellidos}, numeroSocio: ${_this.numeroSocio}, consentimientoMarketing: ${_this.consentimientoMarketing})';
}


}

/// @nodoc
abstract mixin class $ClienteViewCopyWith<$Res>  {
  factory $ClienteViewCopyWith(ClienteView value, $Res Function(ClienteView) _then) = _$ClienteViewCopyWithImpl;
@useResult
$Res call({
 String clienteId, String correo, bool correoVerificado, String nombres, String apellidos, String numeroSocio, bool consentimientoMarketing
});




}
/// @nodoc
class _$ClienteViewCopyWithImpl<$Res>
    implements $ClienteViewCopyWith<$Res> {
  _$ClienteViewCopyWithImpl(this._self, this._then);

  final ClienteView _self;
  final $Res Function(ClienteView) _then;

/// Create a copy of ClienteView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clienteId = null,Object? correo = null,Object? correoVerificado = null,Object? nombres = null,Object? apellidos = null,Object? numeroSocio = null,Object? consentimientoMarketing = null,}) {
  return _then(ClienteView(
clienteId: null == clienteId ? _self.clienteId : clienteId // ignore: cast_nullable_to_non_nullable
as String,correo: null == correo ? _self.correo : correo // ignore: cast_nullable_to_non_nullable
as String,correoVerificado: null == correoVerificado ? _self.correoVerificado : correoVerificado // ignore: cast_nullable_to_non_nullable
as bool,nombres: null == nombres ? _self.nombres : nombres // ignore: cast_nullable_to_non_nullable
as String,apellidos: null == apellidos ? _self.apellidos : apellidos // ignore: cast_nullable_to_non_nullable
as String,numeroSocio: null == numeroSocio ? _self.numeroSocio : numeroSocio // ignore: cast_nullable_to_non_nullable
as String,consentimientoMarketing: null == consentimientoMarketing ? _self.consentimientoMarketing : consentimientoMarketing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ClienteView].
extension ClienteViewPatterns on ClienteView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClienteView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClienteView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClienteView value)  $default,){
final _that = this;
switch (_that) {
case _ClienteView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClienteView value)?  $default,){
final _that = this;
switch (_that) {
case _ClienteView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clienteId,  String correo,  bool correoVerificado,  String nombres,  String apellidos,  String numeroSocio,  bool consentimientoMarketing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClienteView() when $default != null:
return $default(_that.clienteId,_that.correo,_that.correoVerificado,_that.nombres,_that.apellidos,_that.numeroSocio,_that.consentimientoMarketing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clienteId,  String correo,  bool correoVerificado,  String nombres,  String apellidos,  String numeroSocio,  bool consentimientoMarketing)  $default,) {final _that = this;
switch (_that) {
case _ClienteView():
return $default(_that.clienteId,_that.correo,_that.correoVerificado,_that.nombres,_that.apellidos,_that.numeroSocio,_that.consentimientoMarketing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clienteId,  String correo,  bool correoVerificado,  String nombres,  String apellidos,  String numeroSocio,  bool consentimientoMarketing)?  $default,) {final _that = this;
switch (_that) {
case _ClienteView() when $default != null:
return $default(_that.clienteId,_that.correo,_that.correoVerificado,_that.nombres,_that.apellidos,_that.numeroSocio,_that.consentimientoMarketing);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ClienteView implements ClienteView {
  const _ClienteView({this.clienteId = '', this.correo = '', this.correoVerificado = false, this.nombres = '', this.apellidos = '', this.numeroSocio = '', this.consentimientoMarketing = false});
  factory _ClienteView.fromJson(Map<String, dynamic> json) => _$ClienteViewFromJson(json);

@override@JsonKey() final  String clienteId;
@override@JsonKey() final  String correo;
@override@JsonKey() final  bool correoVerificado;
@override@JsonKey() final  String nombres;
@override@JsonKey() final  String apellidos;
@override@JsonKey() final  String numeroSocio;
@override@JsonKey() final  bool consentimientoMarketing;

/// Create a copy of ClienteView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClienteViewCopyWith<_ClienteView> get copyWith => __$ClienteViewCopyWithImpl<_ClienteView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClienteViewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClienteView&&(identical(other.clienteId, clienteId) || other.clienteId == clienteId)&&(identical(other.correo, correo) || other.correo == correo)&&(identical(other.correoVerificado, correoVerificado) || other.correoVerificado == correoVerificado)&&(identical(other.nombres, nombres) || other.nombres == nombres)&&(identical(other.apellidos, apellidos) || other.apellidos == apellidos)&&(identical(other.numeroSocio, numeroSocio) || other.numeroSocio == numeroSocio)&&(identical(other.consentimientoMarketing, consentimientoMarketing) || other.consentimientoMarketing == consentimientoMarketing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clienteId,correo,correoVerificado,nombres,apellidos,numeroSocio,consentimientoMarketing);
}

@override
String toString() {
    return 'ClienteView(clienteId: $clienteId, correo: $correo, correoVerificado: $correoVerificado, nombres: $nombres, apellidos: $apellidos, numeroSocio: $numeroSocio, consentimientoMarketing: $consentimientoMarketing)';
}


}

/// @nodoc
abstract mixin class _$ClienteViewCopyWith<$Res> implements $ClienteViewCopyWith<$Res> {
  factory _$ClienteViewCopyWith(_ClienteView value, $Res Function(_ClienteView) _then) = __$ClienteViewCopyWithImpl;
@override @useResult
$Res call({
 String clienteId, String correo, bool correoVerificado, String nombres, String apellidos, String numeroSocio, bool consentimientoMarketing
});




}
/// @nodoc
class __$ClienteViewCopyWithImpl<$Res>
    implements _$ClienteViewCopyWith<$Res> {
  __$ClienteViewCopyWithImpl(this._self, this._then);

  final _ClienteView _self;
  final $Res Function(_ClienteView) _then;

/// Create a copy of ClienteView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clienteId = null,Object? correo = null,Object? correoVerificado = null,Object? nombres = null,Object? apellidos = null,Object? numeroSocio = null,Object? consentimientoMarketing = null,}) {
  return _then(_ClienteView(
clienteId: null == clienteId ? _self.clienteId : clienteId // ignore: cast_nullable_to_non_nullable
as String,correo: null == correo ? _self.correo : correo // ignore: cast_nullable_to_non_nullable
as String,correoVerificado: null == correoVerificado ? _self.correoVerificado : correoVerificado // ignore: cast_nullable_to_non_nullable
as bool,nombres: null == nombres ? _self.nombres : nombres // ignore: cast_nullable_to_non_nullable
as String,apellidos: null == apellidos ? _self.apellidos : apellidos // ignore: cast_nullable_to_non_nullable
as String,numeroSocio: null == numeroSocio ? _self.numeroSocio : numeroSocio // ignore: cast_nullable_to_non_nullable
as String,consentimientoMarketing: null == consentimientoMarketing ? _self.consentimientoMarketing : consentimientoMarketing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$OrdenesPagina {

 List<OrdenView> get items; String? get nextCursor;
/// Create a copy of OrdenesPagina
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrdenesPaginaCopyWith<OrdenesPagina> get copyWith => _$OrdenesPaginaCopyWithImpl<OrdenesPagina>(this as OrdenesPagina, _$identity);

  /// Serializes this OrdenesPagina to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrdenesPagina;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdenesPagina&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrdenesPagina;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextCursor);
}

@override
String toString() {
  final _this = this as OrdenesPagina;
  return 'OrdenesPagina(items: ${_this.items}, nextCursor: ${_this.nextCursor})';
}


}

/// @nodoc
abstract mixin class $OrdenesPaginaCopyWith<$Res>  {
  factory $OrdenesPaginaCopyWith(OrdenesPagina value, $Res Function(OrdenesPagina) _then) = _$OrdenesPaginaCopyWithImpl;
@useResult
$Res call({
 List<OrdenView> items, String? nextCursor
});




}
/// @nodoc
class _$OrdenesPaginaCopyWithImpl<$Res>
    implements $OrdenesPaginaCopyWith<$Res> {
  _$OrdenesPaginaCopyWithImpl(this._self, this._then);

  final OrdenesPagina _self;
  final $Res Function(OrdenesPagina) _then;

/// Create a copy of OrdenesPagina
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(OrdenesPagina(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrdenView>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrdenesPagina].
extension OrdenesPaginaPatterns on OrdenesPagina {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrdenesPagina value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrdenesPagina() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrdenesPagina value)  $default,){
final _that = this;
switch (_that) {
case _OrdenesPagina():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrdenesPagina value)?  $default,){
final _that = this;
switch (_that) {
case _OrdenesPagina() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OrdenView> items,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrdenesPagina() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OrdenView> items,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _OrdenesPagina():
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OrdenView> items,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _OrdenesPagina() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrdenesPagina implements OrdenesPagina {
  const _OrdenesPagina({ List<OrdenView> items = const <OrdenView>[], this.nextCursor}): _items = items;
  factory _OrdenesPagina.fromJson(Map<String, dynamic> json) => _$OrdenesPaginaFromJson(json);

 final  List<OrdenView> _items;
@override@JsonKey() List<OrdenView> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextCursor;

/// Create a copy of OrdenesPagina
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrdenesPaginaCopyWith<_OrdenesPagina> get copyWith => __$OrdenesPaginaCopyWithImpl<_OrdenesPagina>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrdenesPaginaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrdenesPagina&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor);
}

@override
String toString() {
    return 'OrdenesPagina(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$OrdenesPaginaCopyWith<$Res> implements $OrdenesPaginaCopyWith<$Res> {
  factory _$OrdenesPaginaCopyWith(_OrdenesPagina value, $Res Function(_OrdenesPagina) _then) = __$OrdenesPaginaCopyWithImpl;
@override @useResult
$Res call({
 List<OrdenView> items, String? nextCursor
});




}
/// @nodoc
class __$OrdenesPaginaCopyWithImpl<$Res>
    implements _$OrdenesPaginaCopyWith<$Res> {
  __$OrdenesPaginaCopyWithImpl(this._self, this._then);

  final _OrdenesPagina _self;
  final $Res Function(_OrdenesPagina) _then;

/// Create a copy of OrdenesPagina
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_OrdenesPagina(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrdenView>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
