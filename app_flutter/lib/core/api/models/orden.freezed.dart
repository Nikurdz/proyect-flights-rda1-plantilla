// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'orden.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AsientoOrden {

 String get asiento; String get numeroVuelo;
/// Create a copy of AsientoOrden
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AsientoOrdenCopyWith<AsientoOrden> get copyWith => _$AsientoOrdenCopyWithImpl<AsientoOrden>(this as AsientoOrden, _$identity);

  /// Serializes this AsientoOrden to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AsientoOrden;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AsientoOrden&&(identical(other.asiento, _this.asiento) || other.asiento == _this.asiento)&&(identical(other.numeroVuelo, _this.numeroVuelo) || other.numeroVuelo == _this.numeroVuelo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AsientoOrden;
  return Object.hash(runtimeType,_this.asiento,_this.numeroVuelo);
}

@override
String toString() {
  final _this = this as AsientoOrden;
  return 'AsientoOrden(asiento: ${_this.asiento}, numeroVuelo: ${_this.numeroVuelo})';
}


}

/// @nodoc
abstract mixin class $AsientoOrdenCopyWith<$Res>  {
  factory $AsientoOrdenCopyWith(AsientoOrden value, $Res Function(AsientoOrden) _then) = _$AsientoOrdenCopyWithImpl;
@useResult
$Res call({
 String asiento, String numeroVuelo
});




}
/// @nodoc
class _$AsientoOrdenCopyWithImpl<$Res>
    implements $AsientoOrdenCopyWith<$Res> {
  _$AsientoOrdenCopyWithImpl(this._self, this._then);

  final AsientoOrden _self;
  final $Res Function(AsientoOrden) _then;

/// Create a copy of AsientoOrden
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? asiento = null,Object? numeroVuelo = null,}) {
  return _then(AsientoOrden(
asiento: null == asiento ? _self.asiento : asiento // ignore: cast_nullable_to_non_nullable
as String,numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AsientoOrden].
extension AsientoOrdenPatterns on AsientoOrden {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AsientoOrden value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AsientoOrden() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AsientoOrden value)  $default,){
final _that = this;
switch (_that) {
case _AsientoOrden():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AsientoOrden value)?  $default,){
final _that = this;
switch (_that) {
case _AsientoOrden() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String asiento,  String numeroVuelo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AsientoOrden() when $default != null:
return $default(_that.asiento,_that.numeroVuelo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String asiento,  String numeroVuelo)  $default,) {final _that = this;
switch (_that) {
case _AsientoOrden():
return $default(_that.asiento,_that.numeroVuelo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String asiento,  String numeroVuelo)?  $default,) {final _that = this;
switch (_that) {
case _AsientoOrden() when $default != null:
return $default(_that.asiento,_that.numeroVuelo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AsientoOrden implements AsientoOrden {
  const _AsientoOrden({required this.asiento, this.numeroVuelo = ''});
  factory _AsientoOrden.fromJson(Map<String, dynamic> json) => _$AsientoOrdenFromJson(json);

@override final  String asiento;
@override@JsonKey() final  String numeroVuelo;

/// Create a copy of AsientoOrden
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AsientoOrdenCopyWith<_AsientoOrden> get copyWith => __$AsientoOrdenCopyWithImpl<_AsientoOrden>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AsientoOrdenToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AsientoOrden&&(identical(other.asiento, asiento) || other.asiento == asiento)&&(identical(other.numeroVuelo, numeroVuelo) || other.numeroVuelo == numeroVuelo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,asiento,numeroVuelo);
}

@override
String toString() {
    return 'AsientoOrden(asiento: $asiento, numeroVuelo: $numeroVuelo)';
}


}

/// @nodoc
abstract mixin class _$AsientoOrdenCopyWith<$Res> implements $AsientoOrdenCopyWith<$Res> {
  factory _$AsientoOrdenCopyWith(_AsientoOrden value, $Res Function(_AsientoOrden) _then) = __$AsientoOrdenCopyWithImpl;
@override @useResult
$Res call({
 String asiento, String numeroVuelo
});




}
/// @nodoc
class __$AsientoOrdenCopyWithImpl<$Res>
    implements _$AsientoOrdenCopyWith<$Res> {
  __$AsientoOrdenCopyWithImpl(this._self, this._then);

  final _AsientoOrden _self;
  final $Res Function(_AsientoOrden) _then;

/// Create a copy of AsientoOrden
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? asiento = null,Object? numeroVuelo = null,}) {
  return _then(_AsientoOrden(
asiento: null == asiento ? _self.asiento : asiento // ignore: cast_nullable_to_non_nullable
as String,numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ItinerarioOrden {

 String get numeroVuelo; String get origen; String get destino; String get salida; String get llegada; String get familia; OperadorRef? get operador;
/// Create a copy of ItinerarioOrden
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItinerarioOrdenCopyWith<ItinerarioOrden> get copyWith => _$ItinerarioOrdenCopyWithImpl<ItinerarioOrden>(this as ItinerarioOrden, _$identity);

  /// Serializes this ItinerarioOrden to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ItinerarioOrden;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItinerarioOrden&&(identical(other.numeroVuelo, _this.numeroVuelo) || other.numeroVuelo == _this.numeroVuelo)&&(identical(other.origen, _this.origen) || other.origen == _this.origen)&&(identical(other.destino, _this.destino) || other.destino == _this.destino)&&(identical(other.salida, _this.salida) || other.salida == _this.salida)&&(identical(other.llegada, _this.llegada) || other.llegada == _this.llegada)&&(identical(other.familia, _this.familia) || other.familia == _this.familia)&&(identical(other.operador, _this.operador) || other.operador == _this.operador));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ItinerarioOrden;
  return Object.hash(runtimeType,_this.numeroVuelo,_this.origen,_this.destino,_this.salida,_this.llegada,_this.familia,_this.operador);
}

@override
String toString() {
  final _this = this as ItinerarioOrden;
  return 'ItinerarioOrden(numeroVuelo: ${_this.numeroVuelo}, origen: ${_this.origen}, destino: ${_this.destino}, salida: ${_this.salida}, llegada: ${_this.llegada}, familia: ${_this.familia}, operador: ${_this.operador})';
}


}

/// @nodoc
abstract mixin class $ItinerarioOrdenCopyWith<$Res>  {
  factory $ItinerarioOrdenCopyWith(ItinerarioOrden value, $Res Function(ItinerarioOrden) _then) = _$ItinerarioOrdenCopyWithImpl;
@useResult
$Res call({
 String numeroVuelo, String origen, String destino, String salida, String llegada, String familia, OperadorRef? operador
});


$OperadorRefCopyWith<$Res>? get operador;

}
/// @nodoc
class _$ItinerarioOrdenCopyWithImpl<$Res>
    implements $ItinerarioOrdenCopyWith<$Res> {
  _$ItinerarioOrdenCopyWithImpl(this._self, this._then);

  final ItinerarioOrden _self;
  final $Res Function(ItinerarioOrden) _then;

/// Create a copy of ItinerarioOrden
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? numeroVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,Object? llegada = null,Object? familia = null,Object? operador = freezed,}) {
  return _then(ItinerarioOrden(
numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,llegada: null == llegada ? _self.llegada : llegada // ignore: cast_nullable_to_non_nullable
as String,familia: null == familia ? _self.familia : familia // ignore: cast_nullable_to_non_nullable
as String,operador: freezed == operador ? _self.operador : operador // ignore: cast_nullable_to_non_nullable
as OperadorRef?,
  ));
}
/// Create a copy of ItinerarioOrden
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OperadorRefCopyWith<$Res>? get operador {
    if (_self.operador == null) {
    return null;
  }

  return $OperadorRefCopyWith<$Res>(_self.operador!, (value) {
    return _then(_self.copyWith(operador: value));
  });
}
}


/// Adds pattern-matching-related methods to [ItinerarioOrden].
extension ItinerarioOrdenPatterns on ItinerarioOrden {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItinerarioOrden value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItinerarioOrden() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItinerarioOrden value)  $default,){
final _that = this;
switch (_that) {
case _ItinerarioOrden():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItinerarioOrden value)?  $default,){
final _that = this;
switch (_that) {
case _ItinerarioOrden() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String numeroVuelo,  String origen,  String destino,  String salida,  String llegada,  String familia,  OperadorRef? operador)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItinerarioOrden() when $default != null:
return $default(_that.numeroVuelo,_that.origen,_that.destino,_that.salida,_that.llegada,_that.familia,_that.operador);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String numeroVuelo,  String origen,  String destino,  String salida,  String llegada,  String familia,  OperadorRef? operador)  $default,) {final _that = this;
switch (_that) {
case _ItinerarioOrden():
return $default(_that.numeroVuelo,_that.origen,_that.destino,_that.salida,_that.llegada,_that.familia,_that.operador);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String numeroVuelo,  String origen,  String destino,  String salida,  String llegada,  String familia,  OperadorRef? operador)?  $default,) {final _that = this;
switch (_that) {
case _ItinerarioOrden() when $default != null:
return $default(_that.numeroVuelo,_that.origen,_that.destino,_that.salida,_that.llegada,_that.familia,_that.operador);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ItinerarioOrden implements ItinerarioOrden {
  const _ItinerarioOrden({required this.numeroVuelo, required this.origen, required this.destino, required this.salida, required this.llegada, this.familia = '', this.operador});
  factory _ItinerarioOrden.fromJson(Map<String, dynamic> json) => _$ItinerarioOrdenFromJson(json);

@override final  String numeroVuelo;
@override final  String origen;
@override final  String destino;
@override final  String salida;
@override final  String llegada;
@override@JsonKey() final  String familia;
@override final  OperadorRef? operador;

/// Create a copy of ItinerarioOrden
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItinerarioOrdenCopyWith<_ItinerarioOrden> get copyWith => __$ItinerarioOrdenCopyWithImpl<_ItinerarioOrden>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItinerarioOrdenToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItinerarioOrden&&(identical(other.numeroVuelo, numeroVuelo) || other.numeroVuelo == numeroVuelo)&&(identical(other.origen, origen) || other.origen == origen)&&(identical(other.destino, destino) || other.destino == destino)&&(identical(other.salida, salida) || other.salida == salida)&&(identical(other.llegada, llegada) || other.llegada == llegada)&&(identical(other.familia, familia) || other.familia == familia)&&(identical(other.operador, operador) || other.operador == operador));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,numeroVuelo,origen,destino,salida,llegada,familia,operador);
}

@override
String toString() {
    return 'ItinerarioOrden(numeroVuelo: $numeroVuelo, origen: $origen, destino: $destino, salida: $salida, llegada: $llegada, familia: $familia, operador: $operador)';
}


}

/// @nodoc
abstract mixin class _$ItinerarioOrdenCopyWith<$Res> implements $ItinerarioOrdenCopyWith<$Res> {
  factory _$ItinerarioOrdenCopyWith(_ItinerarioOrden value, $Res Function(_ItinerarioOrden) _then) = __$ItinerarioOrdenCopyWithImpl;
@override @useResult
$Res call({
 String numeroVuelo, String origen, String destino, String salida, String llegada, String familia, OperadorRef? operador
});


@override $OperadorRefCopyWith<$Res>? get operador;

}
/// @nodoc
class __$ItinerarioOrdenCopyWithImpl<$Res>
    implements _$ItinerarioOrdenCopyWith<$Res> {
  __$ItinerarioOrdenCopyWithImpl(this._self, this._then);

  final _ItinerarioOrden _self;
  final $Res Function(_ItinerarioOrden) _then;

/// Create a copy of ItinerarioOrden
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? numeroVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,Object? llegada = null,Object? familia = null,Object? operador = freezed,}) {
  return _then(_ItinerarioOrden(
numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,llegada: null == llegada ? _self.llegada : llegada // ignore: cast_nullable_to_non_nullable
as String,familia: null == familia ? _self.familia : familia // ignore: cast_nullable_to_non_nullable
as String,operador: freezed == operador ? _self.operador : operador // ignore: cast_nullable_to_non_nullable
as OperadorRef?,
  ));
}

/// Create a copy of ItinerarioOrden
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OperadorRefCopyWith<$Res>? get operador {
    if (_self.operador == null) {
    return null;
  }

  return $OperadorRefCopyWith<$Res>(_self.operador!, (value) {
    return _then(_self.copyWith(operador: value));
  });
}
}


/// @nodoc
mixin _$PasajeroOrden {

 String get id; String get tipo; String get nombres; String get apellidos; String? get eTicket; String? get qr; List<AsientoOrden> get asientos;
/// Create a copy of PasajeroOrden
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasajeroOrdenCopyWith<PasajeroOrden> get copyWith => _$PasajeroOrdenCopyWithImpl<PasajeroOrden>(this as PasajeroOrden, _$identity);

  /// Serializes this PasajeroOrden to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PasajeroOrden;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PasajeroOrden&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tipo, _this.tipo) || other.tipo == _this.tipo)&&(identical(other.nombres, _this.nombres) || other.nombres == _this.nombres)&&(identical(other.apellidos, _this.apellidos) || other.apellidos == _this.apellidos)&&(identical(other.eTicket, _this.eTicket) || other.eTicket == _this.eTicket)&&(identical(other.qr, _this.qr) || other.qr == _this.qr)&&const DeepCollectionEquality().equals(other.asientos, _this.asientos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PasajeroOrden;
  return Object.hash(runtimeType,_this.id,_this.tipo,_this.nombres,_this.apellidos,_this.eTicket,_this.qr,const DeepCollectionEquality().hash(_this.asientos));
}

@override
String toString() {
  final _this = this as PasajeroOrden;
  return 'PasajeroOrden(id: ${_this.id}, tipo: ${_this.tipo}, nombres: ${_this.nombres}, apellidos: ${_this.apellidos}, eTicket: ${_this.eTicket}, qr: ${_this.qr}, asientos: ${_this.asientos})';
}


}

/// @nodoc
abstract mixin class $PasajeroOrdenCopyWith<$Res>  {
  factory $PasajeroOrdenCopyWith(PasajeroOrden value, $Res Function(PasajeroOrden) _then) = _$PasajeroOrdenCopyWithImpl;
@useResult
$Res call({
 String id, String tipo, String nombres, String apellidos, String? eTicket, String? qr, List<AsientoOrden> asientos
});




}
/// @nodoc
class _$PasajeroOrdenCopyWithImpl<$Res>
    implements $PasajeroOrdenCopyWith<$Res> {
  _$PasajeroOrdenCopyWithImpl(this._self, this._then);

  final PasajeroOrden _self;
  final $Res Function(PasajeroOrden) _then;

/// Create a copy of PasajeroOrden
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tipo = null,Object? nombres = null,Object? apellidos = null,Object? eTicket = freezed,Object? qr = freezed,Object? asientos = null,}) {
  return _then(PasajeroOrden(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,nombres: null == nombres ? _self.nombres : nombres // ignore: cast_nullable_to_non_nullable
as String,apellidos: null == apellidos ? _self.apellidos : apellidos // ignore: cast_nullable_to_non_nullable
as String,eTicket: freezed == eTicket ? _self.eTicket : eTicket // ignore: cast_nullable_to_non_nullable
as String?,qr: freezed == qr ? _self.qr : qr // ignore: cast_nullable_to_non_nullable
as String?,asientos: null == asientos ? _self.asientos : asientos // ignore: cast_nullable_to_non_nullable
as List<AsientoOrden>,
  ));
}

}


/// Adds pattern-matching-related methods to [PasajeroOrden].
extension PasajeroOrdenPatterns on PasajeroOrden {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PasajeroOrden value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PasajeroOrden() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PasajeroOrden value)  $default,){
final _that = this;
switch (_that) {
case _PasajeroOrden():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PasajeroOrden value)?  $default,){
final _that = this;
switch (_that) {
case _PasajeroOrden() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tipo,  String nombres,  String apellidos,  String? eTicket,  String? qr,  List<AsientoOrden> asientos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PasajeroOrden() when $default != null:
return $default(_that.id,_that.tipo,_that.nombres,_that.apellidos,_that.eTicket,_that.qr,_that.asientos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tipo,  String nombres,  String apellidos,  String? eTicket,  String? qr,  List<AsientoOrden> asientos)  $default,) {final _that = this;
switch (_that) {
case _PasajeroOrden():
return $default(_that.id,_that.tipo,_that.nombres,_that.apellidos,_that.eTicket,_that.qr,_that.asientos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tipo,  String nombres,  String apellidos,  String? eTicket,  String? qr,  List<AsientoOrden> asientos)?  $default,) {final _that = this;
switch (_that) {
case _PasajeroOrden() when $default != null:
return $default(_that.id,_that.tipo,_that.nombres,_that.apellidos,_that.eTicket,_that.qr,_that.asientos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PasajeroOrden implements PasajeroOrden {
  const _PasajeroOrden({required this.id, this.tipo = 'ADULT', this.nombres = '', this.apellidos = '', this.eTicket, this.qr,  List<AsientoOrden> asientos = const <AsientoOrden>[]}): _asientos = asientos;
  factory _PasajeroOrden.fromJson(Map<String, dynamic> json) => _$PasajeroOrdenFromJson(json);

@override final  String id;
@override@JsonKey() final  String tipo;
@override@JsonKey() final  String nombres;
@override@JsonKey() final  String apellidos;
@override final  String? eTicket;
@override final  String? qr;
 final  List<AsientoOrden> _asientos;
@override@JsonKey() List<AsientoOrden> get asientos {
  if (_asientos is EqualUnmodifiableListView) return _asientos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_asientos);
}


/// Create a copy of PasajeroOrden
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PasajeroOrdenCopyWith<_PasajeroOrden> get copyWith => __$PasajeroOrdenCopyWithImpl<_PasajeroOrden>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PasajeroOrdenToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasajeroOrden&&(identical(other.id, id) || other.id == id)&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.nombres, nombres) || other.nombres == nombres)&&(identical(other.apellidos, apellidos) || other.apellidos == apellidos)&&(identical(other.eTicket, eTicket) || other.eTicket == eTicket)&&(identical(other.qr, qr) || other.qr == qr)&&const DeepCollectionEquality().equals(other.asientos, _asientos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tipo,nombres,apellidos,eTicket,qr,const DeepCollectionEquality().hash(_asientos));
}

@override
String toString() {
    return 'PasajeroOrden(id: $id, tipo: $tipo, nombres: $nombres, apellidos: $apellidos, eTicket: $eTicket, qr: $qr, asientos: $asientos)';
}


}

/// @nodoc
abstract mixin class _$PasajeroOrdenCopyWith<$Res> implements $PasajeroOrdenCopyWith<$Res> {
  factory _$PasajeroOrdenCopyWith(_PasajeroOrden value, $Res Function(_PasajeroOrden) _then) = __$PasajeroOrdenCopyWithImpl;
@override @useResult
$Res call({
 String id, String tipo, String nombres, String apellidos, String? eTicket, String? qr, List<AsientoOrden> asientos
});




}
/// @nodoc
class __$PasajeroOrdenCopyWithImpl<$Res>
    implements _$PasajeroOrdenCopyWith<$Res> {
  __$PasajeroOrdenCopyWithImpl(this._self, this._then);

  final _PasajeroOrden _self;
  final $Res Function(_PasajeroOrden) _then;

/// Create a copy of PasajeroOrden
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tipo = null,Object? nombres = null,Object? apellidos = null,Object? eTicket = freezed,Object? qr = freezed,Object? asientos = null,}) {
  return _then(_PasajeroOrden(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,nombres: null == nombres ? _self.nombres : nombres // ignore: cast_nullable_to_non_nullable
as String,apellidos: null == apellidos ? _self.apellidos : apellidos // ignore: cast_nullable_to_non_nullable
as String,eTicket: freezed == eTicket ? _self.eTicket : eTicket // ignore: cast_nullable_to_non_nullable
as String?,qr: freezed == qr ? _self.qr : qr // ignore: cast_nullable_to_non_nullable
as String?,asientos: null == asientos ? _self._asientos : asientos // ignore: cast_nullable_to_non_nullable
as List<AsientoOrden>,
  ));
}


}


/// @nodoc
mixin _$ContactoOrden {

 String? get correo; String? get telefono;
/// Create a copy of ContactoOrden
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactoOrdenCopyWith<ContactoOrden> get copyWith => _$ContactoOrdenCopyWithImpl<ContactoOrden>(this as ContactoOrden, _$identity);

  /// Serializes this ContactoOrden to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContactoOrden;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactoOrden&&(identical(other.correo, _this.correo) || other.correo == _this.correo)&&(identical(other.telefono, _this.telefono) || other.telefono == _this.telefono));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContactoOrden;
  return Object.hash(runtimeType,_this.correo,_this.telefono);
}

@override
String toString() {
  final _this = this as ContactoOrden;
  return 'ContactoOrden(correo: ${_this.correo}, telefono: ${_this.telefono})';
}


}

/// @nodoc
abstract mixin class $ContactoOrdenCopyWith<$Res>  {
  factory $ContactoOrdenCopyWith(ContactoOrden value, $Res Function(ContactoOrden) _then) = _$ContactoOrdenCopyWithImpl;
@useResult
$Res call({
 String? correo, String? telefono
});




}
/// @nodoc
class _$ContactoOrdenCopyWithImpl<$Res>
    implements $ContactoOrdenCopyWith<$Res> {
  _$ContactoOrdenCopyWithImpl(this._self, this._then);

  final ContactoOrden _self;
  final $Res Function(ContactoOrden) _then;

/// Create a copy of ContactoOrden
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? correo = freezed,Object? telefono = freezed,}) {
  return _then(ContactoOrden(
correo: freezed == correo ? _self.correo : correo // ignore: cast_nullable_to_non_nullable
as String?,telefono: freezed == telefono ? _self.telefono : telefono // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactoOrden].
extension ContactoOrdenPatterns on ContactoOrden {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactoOrden value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactoOrden() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactoOrden value)  $default,){
final _that = this;
switch (_that) {
case _ContactoOrden():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactoOrden value)?  $default,){
final _that = this;
switch (_that) {
case _ContactoOrden() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? correo,  String? telefono)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactoOrden() when $default != null:
return $default(_that.correo,_that.telefono);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? correo,  String? telefono)  $default,) {final _that = this;
switch (_that) {
case _ContactoOrden():
return $default(_that.correo,_that.telefono);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? correo,  String? telefono)?  $default,) {final _that = this;
switch (_that) {
case _ContactoOrden() when $default != null:
return $default(_that.correo,_that.telefono);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContactoOrden implements ContactoOrden {
  const _ContactoOrden({this.correo, this.telefono});
  factory _ContactoOrden.fromJson(Map<String, dynamic> json) => _$ContactoOrdenFromJson(json);

@override final  String? correo;
@override final  String? telefono;

/// Create a copy of ContactoOrden
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactoOrdenCopyWith<_ContactoOrden> get copyWith => __$ContactoOrdenCopyWithImpl<_ContactoOrden>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContactoOrdenToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactoOrden&&(identical(other.correo, correo) || other.correo == correo)&&(identical(other.telefono, telefono) || other.telefono == telefono));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,correo,telefono);
}

@override
String toString() {
    return 'ContactoOrden(correo: $correo, telefono: $telefono)';
}


}

/// @nodoc
abstract mixin class _$ContactoOrdenCopyWith<$Res> implements $ContactoOrdenCopyWith<$Res> {
  factory _$ContactoOrdenCopyWith(_ContactoOrden value, $Res Function(_ContactoOrden) _then) = __$ContactoOrdenCopyWithImpl;
@override @useResult
$Res call({
 String? correo, String? telefono
});




}
/// @nodoc
class __$ContactoOrdenCopyWithImpl<$Res>
    implements _$ContactoOrdenCopyWith<$Res> {
  __$ContactoOrdenCopyWithImpl(this._self, this._then);

  final _ContactoOrden _self;
  final $Res Function(_ContactoOrden) _then;

/// Create a copy of ContactoOrden
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correo = freezed,Object? telefono = freezed,}) {
  return _then(_ContactoOrden(
correo: freezed == correo ? _self.correo : correo // ignore: cast_nullable_to_non_nullable
as String?,telefono: freezed == telefono ? _self.telefono : telefono // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$OrdenView {

 String get numeroOrden; String get estado; Monto get total; String get ordenId; String? get pnr; String get mercado; List<ItinerarioOrden> get itinerarios; List<PasajeroOrden> get pasajeros; ContactoOrden? get contacto; String get creadaEn;
/// Create a copy of OrdenView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrdenViewCopyWith<OrdenView> get copyWith => _$OrdenViewCopyWithImpl<OrdenView>(this as OrdenView, _$identity);

  /// Serializes this OrdenView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrdenView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrdenView&&(identical(other.numeroOrden, _this.numeroOrden) || other.numeroOrden == _this.numeroOrden)&&(identical(other.estado, _this.estado) || other.estado == _this.estado)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.ordenId, _this.ordenId) || other.ordenId == _this.ordenId)&&(identical(other.pnr, _this.pnr) || other.pnr == _this.pnr)&&(identical(other.mercado, _this.mercado) || other.mercado == _this.mercado)&&const DeepCollectionEquality().equals(other.itinerarios, _this.itinerarios)&&const DeepCollectionEquality().equals(other.pasajeros, _this.pasajeros)&&(identical(other.contacto, _this.contacto) || other.contacto == _this.contacto)&&(identical(other.creadaEn, _this.creadaEn) || other.creadaEn == _this.creadaEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrdenView;
  return Object.hash(runtimeType,_this.numeroOrden,_this.estado,_this.total,_this.ordenId,_this.pnr,_this.mercado,const DeepCollectionEquality().hash(_this.itinerarios),const DeepCollectionEquality().hash(_this.pasajeros),_this.contacto,_this.creadaEn);
}

@override
String toString() {
  final _this = this as OrdenView;
  return 'OrdenView(numeroOrden: ${_this.numeroOrden}, estado: ${_this.estado}, total: ${_this.total}, ordenId: ${_this.ordenId}, pnr: ${_this.pnr}, mercado: ${_this.mercado}, itinerarios: ${_this.itinerarios}, pasajeros: ${_this.pasajeros}, contacto: ${_this.contacto}, creadaEn: ${_this.creadaEn})';
}


}

/// @nodoc
abstract mixin class $OrdenViewCopyWith<$Res>  {
  factory $OrdenViewCopyWith(OrdenView value, $Res Function(OrdenView) _then) = _$OrdenViewCopyWithImpl;
@useResult
$Res call({
 String numeroOrden, String estado, Monto total, String ordenId, String? pnr, String mercado, List<ItinerarioOrden> itinerarios, List<PasajeroOrden> pasajeros, ContactoOrden? contacto, String creadaEn
});


$MontoCopyWith<$Res> get total;$ContactoOrdenCopyWith<$Res>? get contacto;

}
/// @nodoc
class _$OrdenViewCopyWithImpl<$Res>
    implements $OrdenViewCopyWith<$Res> {
  _$OrdenViewCopyWithImpl(this._self, this._then);

  final OrdenView _self;
  final $Res Function(OrdenView) _then;

/// Create a copy of OrdenView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? numeroOrden = null,Object? estado = null,Object? total = null,Object? ordenId = null,Object? pnr = freezed,Object? mercado = null,Object? itinerarios = null,Object? pasajeros = null,Object? contacto = freezed,Object? creadaEn = null,}) {
  return _then(OrdenView(
numeroOrden: null == numeroOrden ? _self.numeroOrden : numeroOrden // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Monto,ordenId: null == ordenId ? _self.ordenId : ordenId // ignore: cast_nullable_to_non_nullable
as String,pnr: freezed == pnr ? _self.pnr : pnr // ignore: cast_nullable_to_non_nullable
as String?,mercado: null == mercado ? _self.mercado : mercado // ignore: cast_nullable_to_non_nullable
as String,itinerarios: null == itinerarios ? _self.itinerarios : itinerarios // ignore: cast_nullable_to_non_nullable
as List<ItinerarioOrden>,pasajeros: null == pasajeros ? _self.pasajeros : pasajeros // ignore: cast_nullable_to_non_nullable
as List<PasajeroOrden>,contacto: freezed == contacto ? _self.contacto : contacto // ignore: cast_nullable_to_non_nullable
as ContactoOrden?,creadaEn: null == creadaEn ? _self.creadaEn : creadaEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of OrdenView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get total {
  
  return $MontoCopyWith<$Res>(_self.total, (value) {
    return _then(_self.copyWith(total: value));
  });
}/// Create a copy of OrdenView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContactoOrdenCopyWith<$Res>? get contacto {
    if (_self.contacto == null) {
    return null;
  }

  return $ContactoOrdenCopyWith<$Res>(_self.contacto!, (value) {
    return _then(_self.copyWith(contacto: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrdenView].
extension OrdenViewPatterns on OrdenView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrdenView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrdenView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrdenView value)  $default,){
final _that = this;
switch (_that) {
case _OrdenView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrdenView value)?  $default,){
final _that = this;
switch (_that) {
case _OrdenView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String numeroOrden,  String estado,  Monto total,  String ordenId,  String? pnr,  String mercado,  List<ItinerarioOrden> itinerarios,  List<PasajeroOrden> pasajeros,  ContactoOrden? contacto,  String creadaEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrdenView() when $default != null:
return $default(_that.numeroOrden,_that.estado,_that.total,_that.ordenId,_that.pnr,_that.mercado,_that.itinerarios,_that.pasajeros,_that.contacto,_that.creadaEn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String numeroOrden,  String estado,  Monto total,  String ordenId,  String? pnr,  String mercado,  List<ItinerarioOrden> itinerarios,  List<PasajeroOrden> pasajeros,  ContactoOrden? contacto,  String creadaEn)  $default,) {final _that = this;
switch (_that) {
case _OrdenView():
return $default(_that.numeroOrden,_that.estado,_that.total,_that.ordenId,_that.pnr,_that.mercado,_that.itinerarios,_that.pasajeros,_that.contacto,_that.creadaEn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String numeroOrden,  String estado,  Monto total,  String ordenId,  String? pnr,  String mercado,  List<ItinerarioOrden> itinerarios,  List<PasajeroOrden> pasajeros,  ContactoOrden? contacto,  String creadaEn)?  $default,) {final _that = this;
switch (_that) {
case _OrdenView() when $default != null:
return $default(_that.numeroOrden,_that.estado,_that.total,_that.ordenId,_that.pnr,_that.mercado,_that.itinerarios,_that.pasajeros,_that.contacto,_that.creadaEn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrdenView implements OrdenView {
  const _OrdenView({required this.numeroOrden, required this.estado, required this.total, this.ordenId = '', this.pnr, this.mercado = 'ec',  List<ItinerarioOrden> itinerarios = const <ItinerarioOrden>[],  List<PasajeroOrden> pasajeros = const <PasajeroOrden>[], this.contacto, this.creadaEn = ''}): _itinerarios = itinerarios,_pasajeros = pasajeros;
  factory _OrdenView.fromJson(Map<String, dynamic> json) => _$OrdenViewFromJson(json);

@override final  String numeroOrden;
@override final  String estado;
@override final  Monto total;
@override@JsonKey() final  String ordenId;
@override final  String? pnr;
@override@JsonKey() final  String mercado;
 final  List<ItinerarioOrden> _itinerarios;
@override@JsonKey() List<ItinerarioOrden> get itinerarios {
  if (_itinerarios is EqualUnmodifiableListView) return _itinerarios;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_itinerarios);
}

 final  List<PasajeroOrden> _pasajeros;
@override@JsonKey() List<PasajeroOrden> get pasajeros {
  if (_pasajeros is EqualUnmodifiableListView) return _pasajeros;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pasajeros);
}

@override final  ContactoOrden? contacto;
@override@JsonKey() final  String creadaEn;

/// Create a copy of OrdenView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrdenViewCopyWith<_OrdenView> get copyWith => __$OrdenViewCopyWithImpl<_OrdenView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrdenViewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrdenView&&(identical(other.numeroOrden, numeroOrden) || other.numeroOrden == numeroOrden)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.total, total) || other.total == total)&&(identical(other.ordenId, ordenId) || other.ordenId == ordenId)&&(identical(other.pnr, pnr) || other.pnr == pnr)&&(identical(other.mercado, mercado) || other.mercado == mercado)&&const DeepCollectionEquality().equals(other.itinerarios, _itinerarios)&&const DeepCollectionEquality().equals(other.pasajeros, _pasajeros)&&(identical(other.contacto, contacto) || other.contacto == contacto)&&(identical(other.creadaEn, creadaEn) || other.creadaEn == creadaEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,numeroOrden,estado,total,ordenId,pnr,mercado,const DeepCollectionEquality().hash(_itinerarios),const DeepCollectionEquality().hash(_pasajeros),contacto,creadaEn);
}

@override
String toString() {
    return 'OrdenView(numeroOrden: $numeroOrden, estado: $estado, total: $total, ordenId: $ordenId, pnr: $pnr, mercado: $mercado, itinerarios: $itinerarios, pasajeros: $pasajeros, contacto: $contacto, creadaEn: $creadaEn)';
}


}

/// @nodoc
abstract mixin class _$OrdenViewCopyWith<$Res> implements $OrdenViewCopyWith<$Res> {
  factory _$OrdenViewCopyWith(_OrdenView value, $Res Function(_OrdenView) _then) = __$OrdenViewCopyWithImpl;
@override @useResult
$Res call({
 String numeroOrden, String estado, Monto total, String ordenId, String? pnr, String mercado, List<ItinerarioOrden> itinerarios, List<PasajeroOrden> pasajeros, ContactoOrden? contacto, String creadaEn
});


@override $MontoCopyWith<$Res> get total;@override $ContactoOrdenCopyWith<$Res>? get contacto;

}
/// @nodoc
class __$OrdenViewCopyWithImpl<$Res>
    implements _$OrdenViewCopyWith<$Res> {
  __$OrdenViewCopyWithImpl(this._self, this._then);

  final _OrdenView _self;
  final $Res Function(_OrdenView) _then;

/// Create a copy of OrdenView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? numeroOrden = null,Object? estado = null,Object? total = null,Object? ordenId = null,Object? pnr = freezed,Object? mercado = null,Object? itinerarios = null,Object? pasajeros = null,Object? contacto = freezed,Object? creadaEn = null,}) {
  return _then(_OrdenView(
numeroOrden: null == numeroOrden ? _self.numeroOrden : numeroOrden // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Monto,ordenId: null == ordenId ? _self.ordenId : ordenId // ignore: cast_nullable_to_non_nullable
as String,pnr: freezed == pnr ? _self.pnr : pnr // ignore: cast_nullable_to_non_nullable
as String?,mercado: null == mercado ? _self.mercado : mercado // ignore: cast_nullable_to_non_nullable
as String,itinerarios: null == itinerarios ? _self._itinerarios : itinerarios // ignore: cast_nullable_to_non_nullable
as List<ItinerarioOrden>,pasajeros: null == pasajeros ? _self._pasajeros : pasajeros // ignore: cast_nullable_to_non_nullable
as List<PasajeroOrden>,contacto: freezed == contacto ? _self.contacto : contacto // ignore: cast_nullable_to_non_nullable
as ContactoOrden?,creadaEn: null == creadaEn ? _self.creadaEn : creadaEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of OrdenView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get total {
  
  return $MontoCopyWith<$Res>(_self.total, (value) {
    return _then(_self.copyWith(total: value));
  });
}/// Create a copy of OrdenView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContactoOrdenCopyWith<$Res>? get contacto {
    if (_self.contacto == null) {
    return null;
  }

  return $ContactoOrdenCopyWith<$Res>(_self.contacto!, (value) {
    return _then(_self.copyWith(contacto: value));
  });
}
}


/// @nodoc
mixin _$ItinerarioVerificado {

 String get numeroVuelo; String get origen; String get destino; String get salida;
/// Create a copy of ItinerarioVerificado
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItinerarioVerificadoCopyWith<ItinerarioVerificado> get copyWith => _$ItinerarioVerificadoCopyWithImpl<ItinerarioVerificado>(this as ItinerarioVerificado, _$identity);

  /// Serializes this ItinerarioVerificado to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ItinerarioVerificado;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItinerarioVerificado&&(identical(other.numeroVuelo, _this.numeroVuelo) || other.numeroVuelo == _this.numeroVuelo)&&(identical(other.origen, _this.origen) || other.origen == _this.origen)&&(identical(other.destino, _this.destino) || other.destino == _this.destino)&&(identical(other.salida, _this.salida) || other.salida == _this.salida));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ItinerarioVerificado;
  return Object.hash(runtimeType,_this.numeroVuelo,_this.origen,_this.destino,_this.salida);
}

@override
String toString() {
  final _this = this as ItinerarioVerificado;
  return 'ItinerarioVerificado(numeroVuelo: ${_this.numeroVuelo}, origen: ${_this.origen}, destino: ${_this.destino}, salida: ${_this.salida})';
}


}

/// @nodoc
abstract mixin class $ItinerarioVerificadoCopyWith<$Res>  {
  factory $ItinerarioVerificadoCopyWith(ItinerarioVerificado value, $Res Function(ItinerarioVerificado) _then) = _$ItinerarioVerificadoCopyWithImpl;
@useResult
$Res call({
 String numeroVuelo, String origen, String destino, String salida
});




}
/// @nodoc
class _$ItinerarioVerificadoCopyWithImpl<$Res>
    implements $ItinerarioVerificadoCopyWith<$Res> {
  _$ItinerarioVerificadoCopyWithImpl(this._self, this._then);

  final ItinerarioVerificado _self;
  final $Res Function(ItinerarioVerificado) _then;

/// Create a copy of ItinerarioVerificado
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? numeroVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,}) {
  return _then(ItinerarioVerificado(
numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ItinerarioVerificado].
extension ItinerarioVerificadoPatterns on ItinerarioVerificado {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItinerarioVerificado value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItinerarioVerificado() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItinerarioVerificado value)  $default,){
final _that = this;
switch (_that) {
case _ItinerarioVerificado():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItinerarioVerificado value)?  $default,){
final _that = this;
switch (_that) {
case _ItinerarioVerificado() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String numeroVuelo,  String origen,  String destino,  String salida)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItinerarioVerificado() when $default != null:
return $default(_that.numeroVuelo,_that.origen,_that.destino,_that.salida);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String numeroVuelo,  String origen,  String destino,  String salida)  $default,) {final _that = this;
switch (_that) {
case _ItinerarioVerificado():
return $default(_that.numeroVuelo,_that.origen,_that.destino,_that.salida);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String numeroVuelo,  String origen,  String destino,  String salida)?  $default,) {final _that = this;
switch (_that) {
case _ItinerarioVerificado() when $default != null:
return $default(_that.numeroVuelo,_that.origen,_that.destino,_that.salida);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ItinerarioVerificado implements ItinerarioVerificado {
  const _ItinerarioVerificado({required this.numeroVuelo, required this.origen, required this.destino, required this.salida});
  factory _ItinerarioVerificado.fromJson(Map<String, dynamic> json) => _$ItinerarioVerificadoFromJson(json);

@override final  String numeroVuelo;
@override final  String origen;
@override final  String destino;
@override final  String salida;

/// Create a copy of ItinerarioVerificado
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItinerarioVerificadoCopyWith<_ItinerarioVerificado> get copyWith => __$ItinerarioVerificadoCopyWithImpl<_ItinerarioVerificado>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItinerarioVerificadoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItinerarioVerificado&&(identical(other.numeroVuelo, numeroVuelo) || other.numeroVuelo == numeroVuelo)&&(identical(other.origen, origen) || other.origen == origen)&&(identical(other.destino, destino) || other.destino == destino)&&(identical(other.salida, salida) || other.salida == salida));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,numeroVuelo,origen,destino,salida);
}

@override
String toString() {
    return 'ItinerarioVerificado(numeroVuelo: $numeroVuelo, origen: $origen, destino: $destino, salida: $salida)';
}


}

/// @nodoc
abstract mixin class _$ItinerarioVerificadoCopyWith<$Res> implements $ItinerarioVerificadoCopyWith<$Res> {
  factory _$ItinerarioVerificadoCopyWith(_ItinerarioVerificado value, $Res Function(_ItinerarioVerificado) _then) = __$ItinerarioVerificadoCopyWithImpl;
@override @useResult
$Res call({
 String numeroVuelo, String origen, String destino, String salida
});




}
/// @nodoc
class __$ItinerarioVerificadoCopyWithImpl<$Res>
    implements _$ItinerarioVerificadoCopyWith<$Res> {
  __$ItinerarioVerificadoCopyWithImpl(this._self, this._then);

  final _ItinerarioVerificado _self;
  final $Res Function(_ItinerarioVerificado) _then;

/// Create a copy of ItinerarioVerificado
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? numeroVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,}) {
  return _then(_ItinerarioVerificado(
numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$VerificacionBillete {

 bool get valido; String? get estado; String? get pnr; List<ItinerarioVerificado> get itinerarios;
/// Create a copy of VerificacionBillete
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerificacionBilleteCopyWith<VerificacionBillete> get copyWith => _$VerificacionBilleteCopyWithImpl<VerificacionBillete>(this as VerificacionBillete, _$identity);

  /// Serializes this VerificacionBillete to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VerificacionBillete;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VerificacionBillete&&(identical(other.valido, _this.valido) || other.valido == _this.valido)&&(identical(other.estado, _this.estado) || other.estado == _this.estado)&&(identical(other.pnr, _this.pnr) || other.pnr == _this.pnr)&&const DeepCollectionEquality().equals(other.itinerarios, _this.itinerarios));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VerificacionBillete;
  return Object.hash(runtimeType,_this.valido,_this.estado,_this.pnr,const DeepCollectionEquality().hash(_this.itinerarios));
}

@override
String toString() {
  final _this = this as VerificacionBillete;
  return 'VerificacionBillete(valido: ${_this.valido}, estado: ${_this.estado}, pnr: ${_this.pnr}, itinerarios: ${_this.itinerarios})';
}


}

/// @nodoc
abstract mixin class $VerificacionBilleteCopyWith<$Res>  {
  factory $VerificacionBilleteCopyWith(VerificacionBillete value, $Res Function(VerificacionBillete) _then) = _$VerificacionBilleteCopyWithImpl;
@useResult
$Res call({
 bool valido, String? estado, String? pnr, List<ItinerarioVerificado> itinerarios
});




}
/// @nodoc
class _$VerificacionBilleteCopyWithImpl<$Res>
    implements $VerificacionBilleteCopyWith<$Res> {
  _$VerificacionBilleteCopyWithImpl(this._self, this._then);

  final VerificacionBillete _self;
  final $Res Function(VerificacionBillete) _then;

/// Create a copy of VerificacionBillete
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? valido = null,Object? estado = freezed,Object? pnr = freezed,Object? itinerarios = null,}) {
  return _then(VerificacionBillete(
valido: null == valido ? _self.valido : valido // ignore: cast_nullable_to_non_nullable
as bool,estado: freezed == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String?,pnr: freezed == pnr ? _self.pnr : pnr // ignore: cast_nullable_to_non_nullable
as String?,itinerarios: null == itinerarios ? _self.itinerarios : itinerarios // ignore: cast_nullable_to_non_nullable
as List<ItinerarioVerificado>,
  ));
}

}


/// Adds pattern-matching-related methods to [VerificacionBillete].
extension VerificacionBilletePatterns on VerificacionBillete {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VerificacionBillete value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VerificacionBillete() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VerificacionBillete value)  $default,){
final _that = this;
switch (_that) {
case _VerificacionBillete():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VerificacionBillete value)?  $default,){
final _that = this;
switch (_that) {
case _VerificacionBillete() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool valido,  String? estado,  String? pnr,  List<ItinerarioVerificado> itinerarios)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VerificacionBillete() when $default != null:
return $default(_that.valido,_that.estado,_that.pnr,_that.itinerarios);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool valido,  String? estado,  String? pnr,  List<ItinerarioVerificado> itinerarios)  $default,) {final _that = this;
switch (_that) {
case _VerificacionBillete():
return $default(_that.valido,_that.estado,_that.pnr,_that.itinerarios);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool valido,  String? estado,  String? pnr,  List<ItinerarioVerificado> itinerarios)?  $default,) {final _that = this;
switch (_that) {
case _VerificacionBillete() when $default != null:
return $default(_that.valido,_that.estado,_that.pnr,_that.itinerarios);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VerificacionBillete implements VerificacionBillete {
  const _VerificacionBillete({this.valido = false, this.estado, this.pnr,  List<ItinerarioVerificado> itinerarios = const <ItinerarioVerificado>[]}): _itinerarios = itinerarios;
  factory _VerificacionBillete.fromJson(Map<String, dynamic> json) => _$VerificacionBilleteFromJson(json);

@override@JsonKey() final  bool valido;
@override final  String? estado;
@override final  String? pnr;
 final  List<ItinerarioVerificado> _itinerarios;
@override@JsonKey() List<ItinerarioVerificado> get itinerarios {
  if (_itinerarios is EqualUnmodifiableListView) return _itinerarios;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_itinerarios);
}


/// Create a copy of VerificacionBillete
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerificacionBilleteCopyWith<_VerificacionBillete> get copyWith => __$VerificacionBilleteCopyWithImpl<_VerificacionBillete>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VerificacionBilleteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VerificacionBillete&&(identical(other.valido, valido) || other.valido == valido)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.pnr, pnr) || other.pnr == pnr)&&const DeepCollectionEquality().equals(other.itinerarios, _itinerarios));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,valido,estado,pnr,const DeepCollectionEquality().hash(_itinerarios));
}

@override
String toString() {
    return 'VerificacionBillete(valido: $valido, estado: $estado, pnr: $pnr, itinerarios: $itinerarios)';
}


}

/// @nodoc
abstract mixin class _$VerificacionBilleteCopyWith<$Res> implements $VerificacionBilleteCopyWith<$Res> {
  factory _$VerificacionBilleteCopyWith(_VerificacionBillete value, $Res Function(_VerificacionBillete) _then) = __$VerificacionBilleteCopyWithImpl;
@override @useResult
$Res call({
 bool valido, String? estado, String? pnr, List<ItinerarioVerificado> itinerarios
});




}
/// @nodoc
class __$VerificacionBilleteCopyWithImpl<$Res>
    implements _$VerificacionBilleteCopyWith<$Res> {
  __$VerificacionBilleteCopyWithImpl(this._self, this._then);

  final _VerificacionBillete _self;
  final $Res Function(_VerificacionBillete) _then;

/// Create a copy of VerificacionBillete
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? valido = null,Object? estado = freezed,Object? pnr = freezed,Object? itinerarios = null,}) {
  return _then(_VerificacionBillete(
valido: null == valido ? _self.valido : valido // ignore: cast_nullable_to_non_nullable
as bool,estado: freezed == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String?,pnr: freezed == pnr ? _self.pnr : pnr // ignore: cast_nullable_to_non_nullable
as String?,itinerarios: null == itinerarios ? _self._itinerarios : itinerarios // ignore: cast_nullable_to_non_nullable
as List<ItinerarioVerificado>,
  ));
}


}

// dart format on
