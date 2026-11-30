// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'oferta.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AsientoElegido {

 String get trayectoId; String get asiento;
/// Create a copy of AsientoElegido
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AsientoElegidoCopyWith<AsientoElegido> get copyWith => _$AsientoElegidoCopyWithImpl<AsientoElegido>(this as AsientoElegido, _$identity);

  /// Serializes this AsientoElegido to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AsientoElegido;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AsientoElegido&&(identical(other.trayectoId, _this.trayectoId) || other.trayectoId == _this.trayectoId)&&(identical(other.asiento, _this.asiento) || other.asiento == _this.asiento));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AsientoElegido;
  return Object.hash(runtimeType,_this.trayectoId,_this.asiento);
}

@override
String toString() {
  final _this = this as AsientoElegido;
  return 'AsientoElegido(trayectoId: ${_this.trayectoId}, asiento: ${_this.asiento})';
}


}

/// @nodoc
abstract mixin class $AsientoElegidoCopyWith<$Res>  {
  factory $AsientoElegidoCopyWith(AsientoElegido value, $Res Function(AsientoElegido) _then) = _$AsientoElegidoCopyWithImpl;
@useResult
$Res call({
 String trayectoId, String asiento
});




}
/// @nodoc
class _$AsientoElegidoCopyWithImpl<$Res>
    implements $AsientoElegidoCopyWith<$Res> {
  _$AsientoElegidoCopyWithImpl(this._self, this._then);

  final AsientoElegido _self;
  final $Res Function(AsientoElegido) _then;

/// Create a copy of AsientoElegido
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trayectoId = null,Object? asiento = null,}) {
  return _then(AsientoElegido(
trayectoId: null == trayectoId ? _self.trayectoId : trayectoId // ignore: cast_nullable_to_non_nullable
as String,asiento: null == asiento ? _self.asiento : asiento // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AsientoElegido].
extension AsientoElegidoPatterns on AsientoElegido {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AsientoElegido value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AsientoElegido() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AsientoElegido value)  $default,){
final _that = this;
switch (_that) {
case _AsientoElegido():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AsientoElegido value)?  $default,){
final _that = this;
switch (_that) {
case _AsientoElegido() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String trayectoId,  String asiento)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AsientoElegido() when $default != null:
return $default(_that.trayectoId,_that.asiento);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String trayectoId,  String asiento)  $default,) {final _that = this;
switch (_that) {
case _AsientoElegido():
return $default(_that.trayectoId,_that.asiento);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String trayectoId,  String asiento)?  $default,) {final _that = this;
switch (_that) {
case _AsientoElegido() when $default != null:
return $default(_that.trayectoId,_that.asiento);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AsientoElegido implements AsientoElegido {
  const _AsientoElegido({required this.trayectoId, required this.asiento});
  factory _AsientoElegido.fromJson(Map<String, dynamic> json) => _$AsientoElegidoFromJson(json);

@override final  String trayectoId;
@override final  String asiento;

/// Create a copy of AsientoElegido
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AsientoElegidoCopyWith<_AsientoElegido> get copyWith => __$AsientoElegidoCopyWithImpl<_AsientoElegido>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AsientoElegidoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AsientoElegido&&(identical(other.trayectoId, trayectoId) || other.trayectoId == trayectoId)&&(identical(other.asiento, asiento) || other.asiento == asiento));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,trayectoId,asiento);
}

@override
String toString() {
    return 'AsientoElegido(trayectoId: $trayectoId, asiento: $asiento)';
}


}

/// @nodoc
abstract mixin class _$AsientoElegidoCopyWith<$Res> implements $AsientoElegidoCopyWith<$Res> {
  factory _$AsientoElegidoCopyWith(_AsientoElegido value, $Res Function(_AsientoElegido) _then) = __$AsientoElegidoCopyWithImpl;
@override @useResult
$Res call({
 String trayectoId, String asiento
});




}
/// @nodoc
class __$AsientoElegidoCopyWithImpl<$Res>
    implements _$AsientoElegidoCopyWith<$Res> {
  __$AsientoElegidoCopyWithImpl(this._self, this._then);

  final _AsientoElegido _self;
  final $Res Function(_AsientoElegido) _then;

/// Create a copy of AsientoElegido
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trayectoId = null,Object? asiento = null,}) {
  return _then(_AsientoElegido(
trayectoId: null == trayectoId ? _self.trayectoId : trayectoId // ignore: cast_nullable_to_non_nullable
as String,asiento: null == asiento ? _self.asiento : asiento // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TrayectoOferta {

 String get itinerarioId; String get numeroVuelo; String get origen; String get destino; String get salida; String get llegada; String get familia; Monto? get total;
/// Create a copy of TrayectoOferta
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrayectoOfertaCopyWith<TrayectoOferta> get copyWith => _$TrayectoOfertaCopyWithImpl<TrayectoOferta>(this as TrayectoOferta, _$identity);

  /// Serializes this TrayectoOferta to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TrayectoOferta;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrayectoOferta&&(identical(other.itinerarioId, _this.itinerarioId) || other.itinerarioId == _this.itinerarioId)&&(identical(other.numeroVuelo, _this.numeroVuelo) || other.numeroVuelo == _this.numeroVuelo)&&(identical(other.origen, _this.origen) || other.origen == _this.origen)&&(identical(other.destino, _this.destino) || other.destino == _this.destino)&&(identical(other.salida, _this.salida) || other.salida == _this.salida)&&(identical(other.llegada, _this.llegada) || other.llegada == _this.llegada)&&(identical(other.familia, _this.familia) || other.familia == _this.familia)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TrayectoOferta;
  return Object.hash(runtimeType,_this.itinerarioId,_this.numeroVuelo,_this.origen,_this.destino,_this.salida,_this.llegada,_this.familia,_this.total);
}

@override
String toString() {
  final _this = this as TrayectoOferta;
  return 'TrayectoOferta(itinerarioId: ${_this.itinerarioId}, numeroVuelo: ${_this.numeroVuelo}, origen: ${_this.origen}, destino: ${_this.destino}, salida: ${_this.salida}, llegada: ${_this.llegada}, familia: ${_this.familia}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $TrayectoOfertaCopyWith<$Res>  {
  factory $TrayectoOfertaCopyWith(TrayectoOferta value, $Res Function(TrayectoOferta) _then) = _$TrayectoOfertaCopyWithImpl;
@useResult
$Res call({
 String itinerarioId, String numeroVuelo, String origen, String destino, String salida, String llegada, String familia, Monto? total
});


$MontoCopyWith<$Res>? get total;

}
/// @nodoc
class _$TrayectoOfertaCopyWithImpl<$Res>
    implements $TrayectoOfertaCopyWith<$Res> {
  _$TrayectoOfertaCopyWithImpl(this._self, this._then);

  final TrayectoOferta _self;
  final $Res Function(TrayectoOferta) _then;

/// Create a copy of TrayectoOferta
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itinerarioId = null,Object? numeroVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,Object? llegada = null,Object? familia = null,Object? total = freezed,}) {
  return _then(TrayectoOferta(
itinerarioId: null == itinerarioId ? _self.itinerarioId : itinerarioId // ignore: cast_nullable_to_non_nullable
as String,numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,llegada: null == llegada ? _self.llegada : llegada // ignore: cast_nullable_to_non_nullable
as String,familia: null == familia ? _self.familia : familia // ignore: cast_nullable_to_non_nullable
as String,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Monto?,
  ));
}
/// Create a copy of TrayectoOferta
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res>? get total {
    if (_self.total == null) {
    return null;
  }

  return $MontoCopyWith<$Res>(_self.total!, (value) {
    return _then(_self.copyWith(total: value));
  });
}
}


/// Adds pattern-matching-related methods to [TrayectoOferta].
extension TrayectoOfertaPatterns on TrayectoOferta {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TrayectoOferta value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TrayectoOferta() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TrayectoOferta value)  $default,){
final _that = this;
switch (_that) {
case _TrayectoOferta():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TrayectoOferta value)?  $default,){
final _that = this;
switch (_that) {
case _TrayectoOferta() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itinerarioId,  String numeroVuelo,  String origen,  String destino,  String salida,  String llegada,  String familia,  Monto? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TrayectoOferta() when $default != null:
return $default(_that.itinerarioId,_that.numeroVuelo,_that.origen,_that.destino,_that.salida,_that.llegada,_that.familia,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itinerarioId,  String numeroVuelo,  String origen,  String destino,  String salida,  String llegada,  String familia,  Monto? total)  $default,) {final _that = this;
switch (_that) {
case _TrayectoOferta():
return $default(_that.itinerarioId,_that.numeroVuelo,_that.origen,_that.destino,_that.salida,_that.llegada,_that.familia,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itinerarioId,  String numeroVuelo,  String origen,  String destino,  String salida,  String llegada,  String familia,  Monto? total)?  $default,) {final _that = this;
switch (_that) {
case _TrayectoOferta() when $default != null:
return $default(_that.itinerarioId,_that.numeroVuelo,_that.origen,_that.destino,_that.salida,_that.llegada,_that.familia,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TrayectoOferta implements TrayectoOferta {
  const _TrayectoOferta({required this.itinerarioId, required this.numeroVuelo, required this.origen, required this.destino, required this.salida, required this.llegada, this.familia = '', this.total});
  factory _TrayectoOferta.fromJson(Map<String, dynamic> json) => _$TrayectoOfertaFromJson(json);

@override final  String itinerarioId;
@override final  String numeroVuelo;
@override final  String origen;
@override final  String destino;
@override final  String salida;
@override final  String llegada;
@override@JsonKey() final  String familia;
@override final  Monto? total;

/// Create a copy of TrayectoOferta
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrayectoOfertaCopyWith<_TrayectoOferta> get copyWith => __$TrayectoOfertaCopyWithImpl<_TrayectoOferta>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TrayectoOfertaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TrayectoOferta&&(identical(other.itinerarioId, itinerarioId) || other.itinerarioId == itinerarioId)&&(identical(other.numeroVuelo, numeroVuelo) || other.numeroVuelo == numeroVuelo)&&(identical(other.origen, origen) || other.origen == origen)&&(identical(other.destino, destino) || other.destino == destino)&&(identical(other.salida, salida) || other.salida == salida)&&(identical(other.llegada, llegada) || other.llegada == llegada)&&(identical(other.familia, familia) || other.familia == familia)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,itinerarioId,numeroVuelo,origen,destino,salida,llegada,familia,total);
}

@override
String toString() {
    return 'TrayectoOferta(itinerarioId: $itinerarioId, numeroVuelo: $numeroVuelo, origen: $origen, destino: $destino, salida: $salida, llegada: $llegada, familia: $familia, total: $total)';
}


}

/// @nodoc
abstract mixin class _$TrayectoOfertaCopyWith<$Res> implements $TrayectoOfertaCopyWith<$Res> {
  factory _$TrayectoOfertaCopyWith(_TrayectoOferta value, $Res Function(_TrayectoOferta) _then) = __$TrayectoOfertaCopyWithImpl;
@override @useResult
$Res call({
 String itinerarioId, String numeroVuelo, String origen, String destino, String salida, String llegada, String familia, Monto? total
});


@override $MontoCopyWith<$Res>? get total;

}
/// @nodoc
class __$TrayectoOfertaCopyWithImpl<$Res>
    implements _$TrayectoOfertaCopyWith<$Res> {
  __$TrayectoOfertaCopyWithImpl(this._self, this._then);

  final _TrayectoOferta _self;
  final $Res Function(_TrayectoOferta) _then;

/// Create a copy of TrayectoOferta
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itinerarioId = null,Object? numeroVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,Object? llegada = null,Object? familia = null,Object? total = freezed,}) {
  return _then(_TrayectoOferta(
itinerarioId: null == itinerarioId ? _self.itinerarioId : itinerarioId // ignore: cast_nullable_to_non_nullable
as String,numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,llegada: null == llegada ? _self.llegada : llegada // ignore: cast_nullable_to_non_nullable
as String,familia: null == familia ? _self.familia : familia // ignore: cast_nullable_to_non_nullable
as String,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Monto?,
  ));
}

/// Create a copy of TrayectoOferta
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res>? get total {
    if (_self.total == null) {
    return null;
  }

  return $MontoCopyWith<$Res>(_self.total!, (value) {
    return _then(_self.copyWith(total: value));
  });
}
}


/// @nodoc
mixin _$Composicion {

 int get adultos; int get jovenes; int get ninos; int get infantes;
/// Create a copy of Composicion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ComposicionCopyWith<Composicion> get copyWith => _$ComposicionCopyWithImpl<Composicion>(this as Composicion, _$identity);

  /// Serializes this Composicion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Composicion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Composicion&&(identical(other.adultos, _this.adultos) || other.adultos == _this.adultos)&&(identical(other.jovenes, _this.jovenes) || other.jovenes == _this.jovenes)&&(identical(other.ninos, _this.ninos) || other.ninos == _this.ninos)&&(identical(other.infantes, _this.infantes) || other.infantes == _this.infantes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Composicion;
  return Object.hash(runtimeType,_this.adultos,_this.jovenes,_this.ninos,_this.infantes);
}

@override
String toString() {
  final _this = this as Composicion;
  return 'Composicion(adultos: ${_this.adultos}, jovenes: ${_this.jovenes}, ninos: ${_this.ninos}, infantes: ${_this.infantes})';
}


}

/// @nodoc
abstract mixin class $ComposicionCopyWith<$Res>  {
  factory $ComposicionCopyWith(Composicion value, $Res Function(Composicion) _then) = _$ComposicionCopyWithImpl;
@useResult
$Res call({
 int adultos, int jovenes, int ninos, int infantes
});




}
/// @nodoc
class _$ComposicionCopyWithImpl<$Res>
    implements $ComposicionCopyWith<$Res> {
  _$ComposicionCopyWithImpl(this._self, this._then);

  final Composicion _self;
  final $Res Function(Composicion) _then;

/// Create a copy of Composicion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? adultos = null,Object? jovenes = null,Object? ninos = null,Object? infantes = null,}) {
  return _then(Composicion(
adultos: null == adultos ? _self.adultos : adultos // ignore: cast_nullable_to_non_nullable
as int,jovenes: null == jovenes ? _self.jovenes : jovenes // ignore: cast_nullable_to_non_nullable
as int,ninos: null == ninos ? _self.ninos : ninos // ignore: cast_nullable_to_non_nullable
as int,infantes: null == infantes ? _self.infantes : infantes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Composicion].
extension ComposicionPatterns on Composicion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Composicion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Composicion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Composicion value)  $default,){
final _that = this;
switch (_that) {
case _Composicion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Composicion value)?  $default,){
final _that = this;
switch (_that) {
case _Composicion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int adultos,  int jovenes,  int ninos,  int infantes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Composicion() when $default != null:
return $default(_that.adultos,_that.jovenes,_that.ninos,_that.infantes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int adultos,  int jovenes,  int ninos,  int infantes)  $default,) {final _that = this;
switch (_that) {
case _Composicion():
return $default(_that.adultos,_that.jovenes,_that.ninos,_that.infantes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int adultos,  int jovenes,  int ninos,  int infantes)?  $default,) {final _that = this;
switch (_that) {
case _Composicion() when $default != null:
return $default(_that.adultos,_that.jovenes,_that.ninos,_that.infantes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Composicion implements Composicion {
  const _Composicion({this.adultos = 0, this.jovenes = 0, this.ninos = 0, this.infantes = 0});
  factory _Composicion.fromJson(Map<String, dynamic> json) => _$ComposicionFromJson(json);

@override@JsonKey() final  int adultos;
@override@JsonKey() final  int jovenes;
@override@JsonKey() final  int ninos;
@override@JsonKey() final  int infantes;

/// Create a copy of Composicion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ComposicionCopyWith<_Composicion> get copyWith => __$ComposicionCopyWithImpl<_Composicion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ComposicionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Composicion&&(identical(other.adultos, adultos) || other.adultos == adultos)&&(identical(other.jovenes, jovenes) || other.jovenes == jovenes)&&(identical(other.ninos, ninos) || other.ninos == ninos)&&(identical(other.infantes, infantes) || other.infantes == infantes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,adultos,jovenes,ninos,infantes);
}

@override
String toString() {
    return 'Composicion(adultos: $adultos, jovenes: $jovenes, ninos: $ninos, infantes: $infantes)';
}


}

/// @nodoc
abstract mixin class _$ComposicionCopyWith<$Res> implements $ComposicionCopyWith<$Res> {
  factory _$ComposicionCopyWith(_Composicion value, $Res Function(_Composicion) _then) = __$ComposicionCopyWithImpl;
@override @useResult
$Res call({
 int adultos, int jovenes, int ninos, int infantes
});




}
/// @nodoc
class __$ComposicionCopyWithImpl<$Res>
    implements _$ComposicionCopyWith<$Res> {
  __$ComposicionCopyWithImpl(this._self, this._then);

  final _Composicion _self;
  final $Res Function(_Composicion) _then;

/// Create a copy of Composicion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? adultos = null,Object? jovenes = null,Object? ninos = null,Object? infantes = null,}) {
  return _then(_Composicion(
adultos: null == adultos ? _self.adultos : adultos // ignore: cast_nullable_to_non_nullable
as int,jovenes: null == jovenes ? _self.jovenes : jovenes // ignore: cast_nullable_to_non_nullable
as int,ninos: null == ninos ? _self.ninos : ninos // ignore: cast_nullable_to_non_nullable
as int,infantes: null == infantes ? _self.infantes : infantes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PasajeroRegistrado {

 String get id; String get tipo; String get nombres; String get apellidos; List<AsientoElegido> get asientos;
/// Create a copy of PasajeroRegistrado
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasajeroRegistradoCopyWith<PasajeroRegistrado> get copyWith => _$PasajeroRegistradoCopyWithImpl<PasajeroRegistrado>(this as PasajeroRegistrado, _$identity);

  /// Serializes this PasajeroRegistrado to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PasajeroRegistrado;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PasajeroRegistrado&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tipo, _this.tipo) || other.tipo == _this.tipo)&&(identical(other.nombres, _this.nombres) || other.nombres == _this.nombres)&&(identical(other.apellidos, _this.apellidos) || other.apellidos == _this.apellidos)&&const DeepCollectionEquality().equals(other.asientos, _this.asientos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PasajeroRegistrado;
  return Object.hash(runtimeType,_this.id,_this.tipo,_this.nombres,_this.apellidos,const DeepCollectionEquality().hash(_this.asientos));
}

@override
String toString() {
  final _this = this as PasajeroRegistrado;
  return 'PasajeroRegistrado(id: ${_this.id}, tipo: ${_this.tipo}, nombres: ${_this.nombres}, apellidos: ${_this.apellidos}, asientos: ${_this.asientos})';
}


}

/// @nodoc
abstract mixin class $PasajeroRegistradoCopyWith<$Res>  {
  factory $PasajeroRegistradoCopyWith(PasajeroRegistrado value, $Res Function(PasajeroRegistrado) _then) = _$PasajeroRegistradoCopyWithImpl;
@useResult
$Res call({
 String id, String tipo, String nombres, String apellidos, List<AsientoElegido> asientos
});




}
/// @nodoc
class _$PasajeroRegistradoCopyWithImpl<$Res>
    implements $PasajeroRegistradoCopyWith<$Res> {
  _$PasajeroRegistradoCopyWithImpl(this._self, this._then);

  final PasajeroRegistrado _self;
  final $Res Function(PasajeroRegistrado) _then;

/// Create a copy of PasajeroRegistrado
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tipo = null,Object? nombres = null,Object? apellidos = null,Object? asientos = null,}) {
  return _then(PasajeroRegistrado(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,nombres: null == nombres ? _self.nombres : nombres // ignore: cast_nullable_to_non_nullable
as String,apellidos: null == apellidos ? _self.apellidos : apellidos // ignore: cast_nullable_to_non_nullable
as String,asientos: null == asientos ? _self.asientos : asientos // ignore: cast_nullable_to_non_nullable
as List<AsientoElegido>,
  ));
}

}


/// Adds pattern-matching-related methods to [PasajeroRegistrado].
extension PasajeroRegistradoPatterns on PasajeroRegistrado {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PasajeroRegistrado value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PasajeroRegistrado() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PasajeroRegistrado value)  $default,){
final _that = this;
switch (_that) {
case _PasajeroRegistrado():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PasajeroRegistrado value)?  $default,){
final _that = this;
switch (_that) {
case _PasajeroRegistrado() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tipo,  String nombres,  String apellidos,  List<AsientoElegido> asientos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PasajeroRegistrado() when $default != null:
return $default(_that.id,_that.tipo,_that.nombres,_that.apellidos,_that.asientos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tipo,  String nombres,  String apellidos,  List<AsientoElegido> asientos)  $default,) {final _that = this;
switch (_that) {
case _PasajeroRegistrado():
return $default(_that.id,_that.tipo,_that.nombres,_that.apellidos,_that.asientos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tipo,  String nombres,  String apellidos,  List<AsientoElegido> asientos)?  $default,) {final _that = this;
switch (_that) {
case _PasajeroRegistrado() when $default != null:
return $default(_that.id,_that.tipo,_that.nombres,_that.apellidos,_that.asientos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PasajeroRegistrado implements PasajeroRegistrado {
  const _PasajeroRegistrado({required this.id, this.tipo = 'ADULT', this.nombres = '', this.apellidos = '',  List<AsientoElegido> asientos = const <AsientoElegido>[]}): _asientos = asientos;
  factory _PasajeroRegistrado.fromJson(Map<String, dynamic> json) => _$PasajeroRegistradoFromJson(json);

@override final  String id;
@override@JsonKey() final  String tipo;
@override@JsonKey() final  String nombres;
@override@JsonKey() final  String apellidos;
 final  List<AsientoElegido> _asientos;
@override@JsonKey() List<AsientoElegido> get asientos {
  if (_asientos is EqualUnmodifiableListView) return _asientos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_asientos);
}


/// Create a copy of PasajeroRegistrado
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PasajeroRegistradoCopyWith<_PasajeroRegistrado> get copyWith => __$PasajeroRegistradoCopyWithImpl<_PasajeroRegistrado>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PasajeroRegistradoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasajeroRegistrado&&(identical(other.id, id) || other.id == id)&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.nombres, nombres) || other.nombres == nombres)&&(identical(other.apellidos, apellidos) || other.apellidos == apellidos)&&const DeepCollectionEquality().equals(other.asientos, _asientos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tipo,nombres,apellidos,const DeepCollectionEquality().hash(_asientos));
}

@override
String toString() {
    return 'PasajeroRegistrado(id: $id, tipo: $tipo, nombres: $nombres, apellidos: $apellidos, asientos: $asientos)';
}


}

/// @nodoc
abstract mixin class _$PasajeroRegistradoCopyWith<$Res> implements $PasajeroRegistradoCopyWith<$Res> {
  factory _$PasajeroRegistradoCopyWith(_PasajeroRegistrado value, $Res Function(_PasajeroRegistrado) _then) = __$PasajeroRegistradoCopyWithImpl;
@override @useResult
$Res call({
 String id, String tipo, String nombres, String apellidos, List<AsientoElegido> asientos
});




}
/// @nodoc
class __$PasajeroRegistradoCopyWithImpl<$Res>
    implements _$PasajeroRegistradoCopyWith<$Res> {
  __$PasajeroRegistradoCopyWithImpl(this._self, this._then);

  final _PasajeroRegistrado _self;
  final $Res Function(_PasajeroRegistrado) _then;

/// Create a copy of PasajeroRegistrado
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tipo = null,Object? nombres = null,Object? apellidos = null,Object? asientos = null,}) {
  return _then(_PasajeroRegistrado(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,nombres: null == nombres ? _self.nombres : nombres // ignore: cast_nullable_to_non_nullable
as String,apellidos: null == apellidos ? _self.apellidos : apellidos // ignore: cast_nullable_to_non_nullable
as String,asientos: null == asientos ? _self._asientos : asientos // ignore: cast_nullable_to_non_nullable
as List<AsientoElegido>,
  ));
}


}


/// @nodoc
mixin _$OfertaView {

 String get ofertaId; String get estado; String get mercado; String get moneda; List<TrayectoOferta> get trayectos; Composicion get pasajeros; Monto? get total; Monto? get precioPendienteDeAceptar; String? get venceEn; int? get segundosRestantes; List<String> get faltantes; List<PasajeroRegistrado> get pasajerosRegistrados; List<String> get advertencias;
/// Create a copy of OfertaView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OfertaViewCopyWith<OfertaView> get copyWith => _$OfertaViewCopyWithImpl<OfertaView>(this as OfertaView, _$identity);

  /// Serializes this OfertaView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OfertaView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OfertaView&&(identical(other.ofertaId, _this.ofertaId) || other.ofertaId == _this.ofertaId)&&(identical(other.estado, _this.estado) || other.estado == _this.estado)&&(identical(other.mercado, _this.mercado) || other.mercado == _this.mercado)&&(identical(other.moneda, _this.moneda) || other.moneda == _this.moneda)&&const DeepCollectionEquality().equals(other.trayectos, _this.trayectos)&&(identical(other.pasajeros, _this.pasajeros) || other.pasajeros == _this.pasajeros)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.precioPendienteDeAceptar, _this.precioPendienteDeAceptar) || other.precioPendienteDeAceptar == _this.precioPendienteDeAceptar)&&(identical(other.venceEn, _this.venceEn) || other.venceEn == _this.venceEn)&&(identical(other.segundosRestantes, _this.segundosRestantes) || other.segundosRestantes == _this.segundosRestantes)&&const DeepCollectionEquality().equals(other.faltantes, _this.faltantes)&&const DeepCollectionEquality().equals(other.pasajerosRegistrados, _this.pasajerosRegistrados)&&const DeepCollectionEquality().equals(other.advertencias, _this.advertencias));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OfertaView;
  return Object.hash(runtimeType,_this.ofertaId,_this.estado,_this.mercado,_this.moneda,const DeepCollectionEquality().hash(_this.trayectos),_this.pasajeros,_this.total,_this.precioPendienteDeAceptar,_this.venceEn,_this.segundosRestantes,const DeepCollectionEquality().hash(_this.faltantes),const DeepCollectionEquality().hash(_this.pasajerosRegistrados),const DeepCollectionEquality().hash(_this.advertencias));
}

@override
String toString() {
  final _this = this as OfertaView;
  return 'OfertaView(ofertaId: ${_this.ofertaId}, estado: ${_this.estado}, mercado: ${_this.mercado}, moneda: ${_this.moneda}, trayectos: ${_this.trayectos}, pasajeros: ${_this.pasajeros}, total: ${_this.total}, precioPendienteDeAceptar: ${_this.precioPendienteDeAceptar}, venceEn: ${_this.venceEn}, segundosRestantes: ${_this.segundosRestantes}, faltantes: ${_this.faltantes}, pasajerosRegistrados: ${_this.pasajerosRegistrados}, advertencias: ${_this.advertencias})';
}


}

/// @nodoc
abstract mixin class $OfertaViewCopyWith<$Res>  {
  factory $OfertaViewCopyWith(OfertaView value, $Res Function(OfertaView) _then) = _$OfertaViewCopyWithImpl;
@useResult
$Res call({
 String ofertaId, String estado, String mercado, String moneda, List<TrayectoOferta> trayectos, Composicion pasajeros, Monto? total, Monto? precioPendienteDeAceptar, String? venceEn, int? segundosRestantes, List<String> faltantes, List<PasajeroRegistrado> pasajerosRegistrados, List<String> advertencias
});


$ComposicionCopyWith<$Res> get pasajeros;$MontoCopyWith<$Res>? get total;$MontoCopyWith<$Res>? get precioPendienteDeAceptar;

}
/// @nodoc
class _$OfertaViewCopyWithImpl<$Res>
    implements $OfertaViewCopyWith<$Res> {
  _$OfertaViewCopyWithImpl(this._self, this._then);

  final OfertaView _self;
  final $Res Function(OfertaView) _then;

/// Create a copy of OfertaView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ofertaId = null,Object? estado = null,Object? mercado = null,Object? moneda = null,Object? trayectos = null,Object? pasajeros = null,Object? total = freezed,Object? precioPendienteDeAceptar = freezed,Object? venceEn = freezed,Object? segundosRestantes = freezed,Object? faltantes = null,Object? pasajerosRegistrados = null,Object? advertencias = null,}) {
  return _then(OfertaView(
ofertaId: null == ofertaId ? _self.ofertaId : ofertaId // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,mercado: null == mercado ? _self.mercado : mercado // ignore: cast_nullable_to_non_nullable
as String,moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,trayectos: null == trayectos ? _self.trayectos : trayectos // ignore: cast_nullable_to_non_nullable
as List<TrayectoOferta>,pasajeros: null == pasajeros ? _self.pasajeros : pasajeros // ignore: cast_nullable_to_non_nullable
as Composicion,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Monto?,precioPendienteDeAceptar: freezed == precioPendienteDeAceptar ? _self.precioPendienteDeAceptar : precioPendienteDeAceptar // ignore: cast_nullable_to_non_nullable
as Monto?,venceEn: freezed == venceEn ? _self.venceEn : venceEn // ignore: cast_nullable_to_non_nullable
as String?,segundosRestantes: freezed == segundosRestantes ? _self.segundosRestantes : segundosRestantes // ignore: cast_nullable_to_non_nullable
as int?,faltantes: null == faltantes ? _self.faltantes : faltantes // ignore: cast_nullable_to_non_nullable
as List<String>,pasajerosRegistrados: null == pasajerosRegistrados ? _self.pasajerosRegistrados : pasajerosRegistrados // ignore: cast_nullable_to_non_nullable
as List<PasajeroRegistrado>,advertencias: null == advertencias ? _self.advertencias : advertencias // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of OfertaView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ComposicionCopyWith<$Res> get pasajeros {
  
  return $ComposicionCopyWith<$Res>(_self.pasajeros, (value) {
    return _then(_self.copyWith(pasajeros: value));
  });
}/// Create a copy of OfertaView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res>? get total {
    if (_self.total == null) {
    return null;
  }

  return $MontoCopyWith<$Res>(_self.total!, (value) {
    return _then(_self.copyWith(total: value));
  });
}/// Create a copy of OfertaView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res>? get precioPendienteDeAceptar {
    if (_self.precioPendienteDeAceptar == null) {
    return null;
  }

  return $MontoCopyWith<$Res>(_self.precioPendienteDeAceptar!, (value) {
    return _then(_self.copyWith(precioPendienteDeAceptar: value));
  });
}
}


/// Adds pattern-matching-related methods to [OfertaView].
extension OfertaViewPatterns on OfertaView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OfertaView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OfertaView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OfertaView value)  $default,){
final _that = this;
switch (_that) {
case _OfertaView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OfertaView value)?  $default,){
final _that = this;
switch (_that) {
case _OfertaView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ofertaId,  String estado,  String mercado,  String moneda,  List<TrayectoOferta> trayectos,  Composicion pasajeros,  Monto? total,  Monto? precioPendienteDeAceptar,  String? venceEn,  int? segundosRestantes,  List<String> faltantes,  List<PasajeroRegistrado> pasajerosRegistrados,  List<String> advertencias)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OfertaView() when $default != null:
return $default(_that.ofertaId,_that.estado,_that.mercado,_that.moneda,_that.trayectos,_that.pasajeros,_that.total,_that.precioPendienteDeAceptar,_that.venceEn,_that.segundosRestantes,_that.faltantes,_that.pasajerosRegistrados,_that.advertencias);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ofertaId,  String estado,  String mercado,  String moneda,  List<TrayectoOferta> trayectos,  Composicion pasajeros,  Monto? total,  Monto? precioPendienteDeAceptar,  String? venceEn,  int? segundosRestantes,  List<String> faltantes,  List<PasajeroRegistrado> pasajerosRegistrados,  List<String> advertencias)  $default,) {final _that = this;
switch (_that) {
case _OfertaView():
return $default(_that.ofertaId,_that.estado,_that.mercado,_that.moneda,_that.trayectos,_that.pasajeros,_that.total,_that.precioPendienteDeAceptar,_that.venceEn,_that.segundosRestantes,_that.faltantes,_that.pasajerosRegistrados,_that.advertencias);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ofertaId,  String estado,  String mercado,  String moneda,  List<TrayectoOferta> trayectos,  Composicion pasajeros,  Monto? total,  Monto? precioPendienteDeAceptar,  String? venceEn,  int? segundosRestantes,  List<String> faltantes,  List<PasajeroRegistrado> pasajerosRegistrados,  List<String> advertencias)?  $default,) {final _that = this;
switch (_that) {
case _OfertaView() when $default != null:
return $default(_that.ofertaId,_that.estado,_that.mercado,_that.moneda,_that.trayectos,_that.pasajeros,_that.total,_that.precioPendienteDeAceptar,_that.venceEn,_that.segundosRestantes,_that.faltantes,_that.pasajerosRegistrados,_that.advertencias);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OfertaView implements OfertaView {
  const _OfertaView({required this.ofertaId, required this.estado, this.mercado = 'ec', this.moneda = 'USD',  List<TrayectoOferta> trayectos = const <TrayectoOferta>[], this.pasajeros = const Composicion(), this.total, this.precioPendienteDeAceptar, this.venceEn, this.segundosRestantes,  List<String> faltantes = const <String>[],  List<PasajeroRegistrado> pasajerosRegistrados = const <PasajeroRegistrado>[],  List<String> advertencias = const <String>[]}): _trayectos = trayectos,_faltantes = faltantes,_pasajerosRegistrados = pasajerosRegistrados,_advertencias = advertencias;
  factory _OfertaView.fromJson(Map<String, dynamic> json) => _$OfertaViewFromJson(json);

@override final  String ofertaId;
@override final  String estado;
@override@JsonKey() final  String mercado;
@override@JsonKey() final  String moneda;
 final  List<TrayectoOferta> _trayectos;
@override@JsonKey() List<TrayectoOferta> get trayectos {
  if (_trayectos is EqualUnmodifiableListView) return _trayectos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_trayectos);
}

@override@JsonKey() final  Composicion pasajeros;
@override final  Monto? total;
@override final  Monto? precioPendienteDeAceptar;
@override final  String? venceEn;
@override final  int? segundosRestantes;
 final  List<String> _faltantes;
@override@JsonKey() List<String> get faltantes {
  if (_faltantes is EqualUnmodifiableListView) return _faltantes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_faltantes);
}

 final  List<PasajeroRegistrado> _pasajerosRegistrados;
@override@JsonKey() List<PasajeroRegistrado> get pasajerosRegistrados {
  if (_pasajerosRegistrados is EqualUnmodifiableListView) return _pasajerosRegistrados;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pasajerosRegistrados);
}

 final  List<String> _advertencias;
@override@JsonKey() List<String> get advertencias {
  if (_advertencias is EqualUnmodifiableListView) return _advertencias;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_advertencias);
}


/// Create a copy of OfertaView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OfertaViewCopyWith<_OfertaView> get copyWith => __$OfertaViewCopyWithImpl<_OfertaView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OfertaViewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OfertaView&&(identical(other.ofertaId, ofertaId) || other.ofertaId == ofertaId)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.mercado, mercado) || other.mercado == mercado)&&(identical(other.moneda, moneda) || other.moneda == moneda)&&const DeepCollectionEquality().equals(other.trayectos, _trayectos)&&(identical(other.pasajeros, pasajeros) || other.pasajeros == pasajeros)&&(identical(other.total, total) || other.total == total)&&(identical(other.precioPendienteDeAceptar, precioPendienteDeAceptar) || other.precioPendienteDeAceptar == precioPendienteDeAceptar)&&(identical(other.venceEn, venceEn) || other.venceEn == venceEn)&&(identical(other.segundosRestantes, segundosRestantes) || other.segundosRestantes == segundosRestantes)&&const DeepCollectionEquality().equals(other.faltantes, _faltantes)&&const DeepCollectionEquality().equals(other.pasajerosRegistrados, _pasajerosRegistrados)&&const DeepCollectionEquality().equals(other.advertencias, _advertencias));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ofertaId,estado,mercado,moneda,const DeepCollectionEquality().hash(_trayectos),pasajeros,total,precioPendienteDeAceptar,venceEn,segundosRestantes,const DeepCollectionEquality().hash(_faltantes),const DeepCollectionEquality().hash(_pasajerosRegistrados),const DeepCollectionEquality().hash(_advertencias));
}

@override
String toString() {
    return 'OfertaView(ofertaId: $ofertaId, estado: $estado, mercado: $mercado, moneda: $moneda, trayectos: $trayectos, pasajeros: $pasajeros, total: $total, precioPendienteDeAceptar: $precioPendienteDeAceptar, venceEn: $venceEn, segundosRestantes: $segundosRestantes, faltantes: $faltantes, pasajerosRegistrados: $pasajerosRegistrados, advertencias: $advertencias)';
}


}

/// @nodoc
abstract mixin class _$OfertaViewCopyWith<$Res> implements $OfertaViewCopyWith<$Res> {
  factory _$OfertaViewCopyWith(_OfertaView value, $Res Function(_OfertaView) _then) = __$OfertaViewCopyWithImpl;
@override @useResult
$Res call({
 String ofertaId, String estado, String mercado, String moneda, List<TrayectoOferta> trayectos, Composicion pasajeros, Monto? total, Monto? precioPendienteDeAceptar, String? venceEn, int? segundosRestantes, List<String> faltantes, List<PasajeroRegistrado> pasajerosRegistrados, List<String> advertencias
});


@override $ComposicionCopyWith<$Res> get pasajeros;@override $MontoCopyWith<$Res>? get total;@override $MontoCopyWith<$Res>? get precioPendienteDeAceptar;

}
/// @nodoc
class __$OfertaViewCopyWithImpl<$Res>
    implements _$OfertaViewCopyWith<$Res> {
  __$OfertaViewCopyWithImpl(this._self, this._then);

  final _OfertaView _self;
  final $Res Function(_OfertaView) _then;

/// Create a copy of OfertaView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ofertaId = null,Object? estado = null,Object? mercado = null,Object? moneda = null,Object? trayectos = null,Object? pasajeros = null,Object? total = freezed,Object? precioPendienteDeAceptar = freezed,Object? venceEn = freezed,Object? segundosRestantes = freezed,Object? faltantes = null,Object? pasajerosRegistrados = null,Object? advertencias = null,}) {
  return _then(_OfertaView(
ofertaId: null == ofertaId ? _self.ofertaId : ofertaId // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,mercado: null == mercado ? _self.mercado : mercado // ignore: cast_nullable_to_non_nullable
as String,moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,trayectos: null == trayectos ? _self._trayectos : trayectos // ignore: cast_nullable_to_non_nullable
as List<TrayectoOferta>,pasajeros: null == pasajeros ? _self.pasajeros : pasajeros // ignore: cast_nullable_to_non_nullable
as Composicion,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Monto?,precioPendienteDeAceptar: freezed == precioPendienteDeAceptar ? _self.precioPendienteDeAceptar : precioPendienteDeAceptar // ignore: cast_nullable_to_non_nullable
as Monto?,venceEn: freezed == venceEn ? _self.venceEn : venceEn // ignore: cast_nullable_to_non_nullable
as String?,segundosRestantes: freezed == segundosRestantes ? _self.segundosRestantes : segundosRestantes // ignore: cast_nullable_to_non_nullable
as int?,faltantes: null == faltantes ? _self._faltantes : faltantes // ignore: cast_nullable_to_non_nullable
as List<String>,pasajerosRegistrados: null == pasajerosRegistrados ? _self._pasajerosRegistrados : pasajerosRegistrados // ignore: cast_nullable_to_non_nullable
as List<PasajeroRegistrado>,advertencias: null == advertencias ? _self._advertencias : advertencias // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of OfertaView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ComposicionCopyWith<$Res> get pasajeros {
  
  return $ComposicionCopyWith<$Res>(_self.pasajeros, (value) {
    return _then(_self.copyWith(pasajeros: value));
  });
}/// Create a copy of OfertaView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res>? get total {
    if (_self.total == null) {
    return null;
  }

  return $MontoCopyWith<$Res>(_self.total!, (value) {
    return _then(_self.copyWith(total: value));
  });
}/// Create a copy of OfertaView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res>? get precioPendienteDeAceptar {
    if (_self.precioPendienteDeAceptar == null) {
    return null;
  }

  return $MontoCopyWith<$Res>(_self.precioPendienteDeAceptar!, (value) {
    return _then(_self.copyWith(precioPendienteDeAceptar: value));
  });
}
}


/// @nodoc
mixin _$RevalidacionView {

 bool get vigente; bool get cambioDePrecio; Monto get precioAnterior; Monto get precioNuevo; String? get venceEn;
/// Create a copy of RevalidacionView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RevalidacionViewCopyWith<RevalidacionView> get copyWith => _$RevalidacionViewCopyWithImpl<RevalidacionView>(this as RevalidacionView, _$identity);

  /// Serializes this RevalidacionView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RevalidacionView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RevalidacionView&&(identical(other.vigente, _this.vigente) || other.vigente == _this.vigente)&&(identical(other.cambioDePrecio, _this.cambioDePrecio) || other.cambioDePrecio == _this.cambioDePrecio)&&(identical(other.precioAnterior, _this.precioAnterior) || other.precioAnterior == _this.precioAnterior)&&(identical(other.precioNuevo, _this.precioNuevo) || other.precioNuevo == _this.precioNuevo)&&(identical(other.venceEn, _this.venceEn) || other.venceEn == _this.venceEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RevalidacionView;
  return Object.hash(runtimeType,_this.vigente,_this.cambioDePrecio,_this.precioAnterior,_this.precioNuevo,_this.venceEn);
}

@override
String toString() {
  final _this = this as RevalidacionView;
  return 'RevalidacionView(vigente: ${_this.vigente}, cambioDePrecio: ${_this.cambioDePrecio}, precioAnterior: ${_this.precioAnterior}, precioNuevo: ${_this.precioNuevo}, venceEn: ${_this.venceEn})';
}


}

/// @nodoc
abstract mixin class $RevalidacionViewCopyWith<$Res>  {
  factory $RevalidacionViewCopyWith(RevalidacionView value, $Res Function(RevalidacionView) _then) = _$RevalidacionViewCopyWithImpl;
@useResult
$Res call({
 bool vigente, bool cambioDePrecio, Monto precioAnterior, Monto precioNuevo, String? venceEn
});


$MontoCopyWith<$Res> get precioAnterior;$MontoCopyWith<$Res> get precioNuevo;

}
/// @nodoc
class _$RevalidacionViewCopyWithImpl<$Res>
    implements $RevalidacionViewCopyWith<$Res> {
  _$RevalidacionViewCopyWithImpl(this._self, this._then);

  final RevalidacionView _self;
  final $Res Function(RevalidacionView) _then;

/// Create a copy of RevalidacionView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vigente = null,Object? cambioDePrecio = null,Object? precioAnterior = null,Object? precioNuevo = null,Object? venceEn = freezed,}) {
  return _then(RevalidacionView(
vigente: null == vigente ? _self.vigente : vigente // ignore: cast_nullable_to_non_nullable
as bool,cambioDePrecio: null == cambioDePrecio ? _self.cambioDePrecio : cambioDePrecio // ignore: cast_nullable_to_non_nullable
as bool,precioAnterior: null == precioAnterior ? _self.precioAnterior : precioAnterior // ignore: cast_nullable_to_non_nullable
as Monto,precioNuevo: null == precioNuevo ? _self.precioNuevo : precioNuevo // ignore: cast_nullable_to_non_nullable
as Monto,venceEn: freezed == venceEn ? _self.venceEn : venceEn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of RevalidacionView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get precioAnterior {
  
  return $MontoCopyWith<$Res>(_self.precioAnterior, (value) {
    return _then(_self.copyWith(precioAnterior: value));
  });
}/// Create a copy of RevalidacionView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get precioNuevo {
  
  return $MontoCopyWith<$Res>(_self.precioNuevo, (value) {
    return _then(_self.copyWith(precioNuevo: value));
  });
}
}


/// Adds pattern-matching-related methods to [RevalidacionView].
extension RevalidacionViewPatterns on RevalidacionView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RevalidacionView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RevalidacionView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RevalidacionView value)  $default,){
final _that = this;
switch (_that) {
case _RevalidacionView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RevalidacionView value)?  $default,){
final _that = this;
switch (_that) {
case _RevalidacionView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool vigente,  bool cambioDePrecio,  Monto precioAnterior,  Monto precioNuevo,  String? venceEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RevalidacionView() when $default != null:
return $default(_that.vigente,_that.cambioDePrecio,_that.precioAnterior,_that.precioNuevo,_that.venceEn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool vigente,  bool cambioDePrecio,  Monto precioAnterior,  Monto precioNuevo,  String? venceEn)  $default,) {final _that = this;
switch (_that) {
case _RevalidacionView():
return $default(_that.vigente,_that.cambioDePrecio,_that.precioAnterior,_that.precioNuevo,_that.venceEn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool vigente,  bool cambioDePrecio,  Monto precioAnterior,  Monto precioNuevo,  String? venceEn)?  $default,) {final _that = this;
switch (_that) {
case _RevalidacionView() when $default != null:
return $default(_that.vigente,_that.cambioDePrecio,_that.precioAnterior,_that.precioNuevo,_that.venceEn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RevalidacionView implements RevalidacionView {
  const _RevalidacionView({this.vigente = true, this.cambioDePrecio = false, this.precioAnterior = const Monto(), this.precioNuevo = const Monto(), this.venceEn});
  factory _RevalidacionView.fromJson(Map<String, dynamic> json) => _$RevalidacionViewFromJson(json);

@override@JsonKey() final  bool vigente;
@override@JsonKey() final  bool cambioDePrecio;
@override@JsonKey() final  Monto precioAnterior;
@override@JsonKey() final  Monto precioNuevo;
@override final  String? venceEn;

/// Create a copy of RevalidacionView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RevalidacionViewCopyWith<_RevalidacionView> get copyWith => __$RevalidacionViewCopyWithImpl<_RevalidacionView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RevalidacionViewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RevalidacionView&&(identical(other.vigente, vigente) || other.vigente == vigente)&&(identical(other.cambioDePrecio, cambioDePrecio) || other.cambioDePrecio == cambioDePrecio)&&(identical(other.precioAnterior, precioAnterior) || other.precioAnterior == precioAnterior)&&(identical(other.precioNuevo, precioNuevo) || other.precioNuevo == precioNuevo)&&(identical(other.venceEn, venceEn) || other.venceEn == venceEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,vigente,cambioDePrecio,precioAnterior,precioNuevo,venceEn);
}

@override
String toString() {
    return 'RevalidacionView(vigente: $vigente, cambioDePrecio: $cambioDePrecio, precioAnterior: $precioAnterior, precioNuevo: $precioNuevo, venceEn: $venceEn)';
}


}

/// @nodoc
abstract mixin class _$RevalidacionViewCopyWith<$Res> implements $RevalidacionViewCopyWith<$Res> {
  factory _$RevalidacionViewCopyWith(_RevalidacionView value, $Res Function(_RevalidacionView) _then) = __$RevalidacionViewCopyWithImpl;
@override @useResult
$Res call({
 bool vigente, bool cambioDePrecio, Monto precioAnterior, Monto precioNuevo, String? venceEn
});


@override $MontoCopyWith<$Res> get precioAnterior;@override $MontoCopyWith<$Res> get precioNuevo;

}
/// @nodoc
class __$RevalidacionViewCopyWithImpl<$Res>
    implements _$RevalidacionViewCopyWith<$Res> {
  __$RevalidacionViewCopyWithImpl(this._self, this._then);

  final _RevalidacionView _self;
  final $Res Function(_RevalidacionView) _then;

/// Create a copy of RevalidacionView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vigente = null,Object? cambioDePrecio = null,Object? precioAnterior = null,Object? precioNuevo = null,Object? venceEn = freezed,}) {
  return _then(_RevalidacionView(
vigente: null == vigente ? _self.vigente : vigente // ignore: cast_nullable_to_non_nullable
as bool,cambioDePrecio: null == cambioDePrecio ? _self.cambioDePrecio : cambioDePrecio // ignore: cast_nullable_to_non_nullable
as bool,precioAnterior: null == precioAnterior ? _self.precioAnterior : precioAnterior // ignore: cast_nullable_to_non_nullable
as Monto,precioNuevo: null == precioNuevo ? _self.precioNuevo : precioNuevo // ignore: cast_nullable_to_non_nullable
as Monto,venceEn: freezed == venceEn ? _self.venceEn : venceEn // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of RevalidacionView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get precioAnterior {
  
  return $MontoCopyWith<$Res>(_self.precioAnterior, (value) {
    return _then(_self.copyWith(precioAnterior: value));
  });
}/// Create a copy of RevalidacionView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get precioNuevo {
  
  return $MontoCopyWith<$Res>(_self.precioNuevo, (value) {
    return _then(_self.copyWith(precioNuevo: value));
  });
}
}


/// @nodoc
mixin _$MedioPagoView {

 String get tipo; List<String> get marcas; List<int> get cuotasPermitidas;
/// Create a copy of MedioPagoView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedioPagoViewCopyWith<MedioPagoView> get copyWith => _$MedioPagoViewCopyWithImpl<MedioPagoView>(this as MedioPagoView, _$identity);

  /// Serializes this MedioPagoView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MedioPagoView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MedioPagoView&&(identical(other.tipo, _this.tipo) || other.tipo == _this.tipo)&&const DeepCollectionEquality().equals(other.marcas, _this.marcas)&&const DeepCollectionEquality().equals(other.cuotasPermitidas, _this.cuotasPermitidas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MedioPagoView;
  return Object.hash(runtimeType,_this.tipo,const DeepCollectionEquality().hash(_this.marcas),const DeepCollectionEquality().hash(_this.cuotasPermitidas));
}

@override
String toString() {
  final _this = this as MedioPagoView;
  return 'MedioPagoView(tipo: ${_this.tipo}, marcas: ${_this.marcas}, cuotasPermitidas: ${_this.cuotasPermitidas})';
}


}

/// @nodoc
abstract mixin class $MedioPagoViewCopyWith<$Res>  {
  factory $MedioPagoViewCopyWith(MedioPagoView value, $Res Function(MedioPagoView) _then) = _$MedioPagoViewCopyWithImpl;
@useResult
$Res call({
 String tipo, List<String> marcas, List<int> cuotasPermitidas
});




}
/// @nodoc
class _$MedioPagoViewCopyWithImpl<$Res>
    implements $MedioPagoViewCopyWith<$Res> {
  _$MedioPagoViewCopyWithImpl(this._self, this._then);

  final MedioPagoView _self;
  final $Res Function(MedioPagoView) _then;

/// Create a copy of MedioPagoView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tipo = null,Object? marcas = null,Object? cuotasPermitidas = null,}) {
  return _then(MedioPagoView(
tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,marcas: null == marcas ? _self.marcas : marcas // ignore: cast_nullable_to_non_nullable
as List<String>,cuotasPermitidas: null == cuotasPermitidas ? _self.cuotasPermitidas : cuotasPermitidas // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [MedioPagoView].
extension MedioPagoViewPatterns on MedioPagoView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MedioPagoView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MedioPagoView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MedioPagoView value)  $default,){
final _that = this;
switch (_that) {
case _MedioPagoView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MedioPagoView value)?  $default,){
final _that = this;
switch (_that) {
case _MedioPagoView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tipo,  List<String> marcas,  List<int> cuotasPermitidas)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MedioPagoView() when $default != null:
return $default(_that.tipo,_that.marcas,_that.cuotasPermitidas);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tipo,  List<String> marcas,  List<int> cuotasPermitidas)  $default,) {final _that = this;
switch (_that) {
case _MedioPagoView():
return $default(_that.tipo,_that.marcas,_that.cuotasPermitidas);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tipo,  List<String> marcas,  List<int> cuotasPermitidas)?  $default,) {final _that = this;
switch (_that) {
case _MedioPagoView() when $default != null:
return $default(_that.tipo,_that.marcas,_that.cuotasPermitidas);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MedioPagoView implements MedioPagoView {
  const _MedioPagoView({required this.tipo,  List<String> marcas = const <String>[],  List<int> cuotasPermitidas = const <int>[1]}): _marcas = marcas,_cuotasPermitidas = cuotasPermitidas;
  factory _MedioPagoView.fromJson(Map<String, dynamic> json) => _$MedioPagoViewFromJson(json);

@override final  String tipo;
 final  List<String> _marcas;
@override@JsonKey() List<String> get marcas {
  if (_marcas is EqualUnmodifiableListView) return _marcas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marcas);
}

 final  List<int> _cuotasPermitidas;
@override@JsonKey() List<int> get cuotasPermitidas {
  if (_cuotasPermitidas is EqualUnmodifiableListView) return _cuotasPermitidas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cuotasPermitidas);
}


/// Create a copy of MedioPagoView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedioPagoViewCopyWith<_MedioPagoView> get copyWith => __$MedioPagoViewCopyWithImpl<_MedioPagoView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MedioPagoViewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MedioPagoView&&(identical(other.tipo, tipo) || other.tipo == tipo)&&const DeepCollectionEquality().equals(other.marcas, _marcas)&&const DeepCollectionEquality().equals(other.cuotasPermitidas, _cuotasPermitidas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tipo,const DeepCollectionEquality().hash(_marcas),const DeepCollectionEquality().hash(_cuotasPermitidas));
}

@override
String toString() {
    return 'MedioPagoView(tipo: $tipo, marcas: $marcas, cuotasPermitidas: $cuotasPermitidas)';
}


}

/// @nodoc
abstract mixin class _$MedioPagoViewCopyWith<$Res> implements $MedioPagoViewCopyWith<$Res> {
  factory _$MedioPagoViewCopyWith(_MedioPagoView value, $Res Function(_MedioPagoView) _then) = __$MedioPagoViewCopyWithImpl;
@override @useResult
$Res call({
 String tipo, List<String> marcas, List<int> cuotasPermitidas
});




}
/// @nodoc
class __$MedioPagoViewCopyWithImpl<$Res>
    implements _$MedioPagoViewCopyWith<$Res> {
  __$MedioPagoViewCopyWithImpl(this._self, this._then);

  final _MedioPagoView _self;
  final $Res Function(_MedioPagoView) _then;

/// Create a copy of MedioPagoView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tipo = null,Object? marcas = null,Object? cuotasPermitidas = null,}) {
  return _then(_MedioPagoView(
tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,marcas: null == marcas ? _self._marcas : marcas // ignore: cast_nullable_to_non_nullable
as List<String>,cuotasPermitidas: null == cuotasPermitidas ? _self._cuotasPermitidas : cuotasPermitidas // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}


/// @nodoc
mixin _$AsientoMapa {

 String get seatNumber; bool get isAvailable; String? get status; List<String> get characteristics;
/// Create a copy of AsientoMapa
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AsientoMapaCopyWith<AsientoMapa> get copyWith => _$AsientoMapaCopyWithImpl<AsientoMapa>(this as AsientoMapa, _$identity);

  /// Serializes this AsientoMapa to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AsientoMapa;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AsientoMapa&&(identical(other.seatNumber, _this.seatNumber) || other.seatNumber == _this.seatNumber)&&(identical(other.isAvailable, _this.isAvailable) || other.isAvailable == _this.isAvailable)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.characteristics, _this.characteristics));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AsientoMapa;
  return Object.hash(runtimeType,_this.seatNumber,_this.isAvailable,_this.status,const DeepCollectionEquality().hash(_this.characteristics));
}

@override
String toString() {
  final _this = this as AsientoMapa;
  return 'AsientoMapa(seatNumber: ${_this.seatNumber}, isAvailable: ${_this.isAvailable}, status: ${_this.status}, characteristics: ${_this.characteristics})';
}


}

/// @nodoc
abstract mixin class $AsientoMapaCopyWith<$Res>  {
  factory $AsientoMapaCopyWith(AsientoMapa value, $Res Function(AsientoMapa) _then) = _$AsientoMapaCopyWithImpl;
@useResult
$Res call({
 String seatNumber, bool isAvailable, String? status, List<String> characteristics
});




}
/// @nodoc
class _$AsientoMapaCopyWithImpl<$Res>
    implements $AsientoMapaCopyWith<$Res> {
  _$AsientoMapaCopyWithImpl(this._self, this._then);

  final AsientoMapa _self;
  final $Res Function(AsientoMapa) _then;

/// Create a copy of AsientoMapa
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? seatNumber = null,Object? isAvailable = null,Object? status = freezed,Object? characteristics = null,}) {
  return _then(AsientoMapa(
seatNumber: null == seatNumber ? _self.seatNumber : seatNumber // ignore: cast_nullable_to_non_nullable
as String,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,characteristics: null == characteristics ? _self.characteristics : characteristics // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AsientoMapa].
extension AsientoMapaPatterns on AsientoMapa {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AsientoMapa value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AsientoMapa() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AsientoMapa value)  $default,){
final _that = this;
switch (_that) {
case _AsientoMapa():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AsientoMapa value)?  $default,){
final _that = this;
switch (_that) {
case _AsientoMapa() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String seatNumber,  bool isAvailable,  String? status,  List<String> characteristics)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AsientoMapa() when $default != null:
return $default(_that.seatNumber,_that.isAvailable,_that.status,_that.characteristics);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String seatNumber,  bool isAvailable,  String? status,  List<String> characteristics)  $default,) {final _that = this;
switch (_that) {
case _AsientoMapa():
return $default(_that.seatNumber,_that.isAvailable,_that.status,_that.characteristics);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String seatNumber,  bool isAvailable,  String? status,  List<String> characteristics)?  $default,) {final _that = this;
switch (_that) {
case _AsientoMapa() when $default != null:
return $default(_that.seatNumber,_that.isAvailable,_that.status,_that.characteristics);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AsientoMapa implements AsientoMapa {
  const _AsientoMapa({required this.seatNumber, this.isAvailable = true, this.status,  List<String> characteristics = const <String>[]}): _characteristics = characteristics;
  factory _AsientoMapa.fromJson(Map<String, dynamic> json) => _$AsientoMapaFromJson(json);

@override final  String seatNumber;
@override@JsonKey() final  bool isAvailable;
@override final  String? status;
 final  List<String> _characteristics;
@override@JsonKey() List<String> get characteristics {
  if (_characteristics is EqualUnmodifiableListView) return _characteristics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_characteristics);
}


/// Create a copy of AsientoMapa
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AsientoMapaCopyWith<_AsientoMapa> get copyWith => __$AsientoMapaCopyWithImpl<_AsientoMapa>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AsientoMapaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AsientoMapa&&(identical(other.seatNumber, seatNumber) || other.seatNumber == seatNumber)&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.characteristics, _characteristics));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,seatNumber,isAvailable,status,const DeepCollectionEquality().hash(_characteristics));
}

@override
String toString() {
    return 'AsientoMapa(seatNumber: $seatNumber, isAvailable: $isAvailable, status: $status, characteristics: $characteristics)';
}


}

/// @nodoc
abstract mixin class _$AsientoMapaCopyWith<$Res> implements $AsientoMapaCopyWith<$Res> {
  factory _$AsientoMapaCopyWith(_AsientoMapa value, $Res Function(_AsientoMapa) _then) = __$AsientoMapaCopyWithImpl;
@override @useResult
$Res call({
 String seatNumber, bool isAvailable, String? status, List<String> characteristics
});




}
/// @nodoc
class __$AsientoMapaCopyWithImpl<$Res>
    implements _$AsientoMapaCopyWith<$Res> {
  __$AsientoMapaCopyWithImpl(this._self, this._then);

  final _AsientoMapa _self;
  final $Res Function(_AsientoMapa) _then;

/// Create a copy of AsientoMapa
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? seatNumber = null,Object? isAvailable = null,Object? status = freezed,Object? characteristics = null,}) {
  return _then(_AsientoMapa(
seatNumber: null == seatNumber ? _self.seatNumber : seatNumber // ignore: cast_nullable_to_non_nullable
as String,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,characteristics: null == characteristics ? _self._characteristics : characteristics // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$FilaAsientos {

 int get rowNumber; List<AsientoMapa> get seats;
/// Create a copy of FilaAsientos
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilaAsientosCopyWith<FilaAsientos> get copyWith => _$FilaAsientosCopyWithImpl<FilaAsientos>(this as FilaAsientos, _$identity);

  /// Serializes this FilaAsientos to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FilaAsientos;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilaAsientos&&(identical(other.rowNumber, _this.rowNumber) || other.rowNumber == _this.rowNumber)&&const DeepCollectionEquality().equals(other.seats, _this.seats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FilaAsientos;
  return Object.hash(runtimeType,_this.rowNumber,const DeepCollectionEquality().hash(_this.seats));
}

@override
String toString() {
  final _this = this as FilaAsientos;
  return 'FilaAsientos(rowNumber: ${_this.rowNumber}, seats: ${_this.seats})';
}


}

/// @nodoc
abstract mixin class $FilaAsientosCopyWith<$Res>  {
  factory $FilaAsientosCopyWith(FilaAsientos value, $Res Function(FilaAsientos) _then) = _$FilaAsientosCopyWithImpl;
@useResult
$Res call({
 int rowNumber, List<AsientoMapa> seats
});




}
/// @nodoc
class _$FilaAsientosCopyWithImpl<$Res>
    implements $FilaAsientosCopyWith<$Res> {
  _$FilaAsientosCopyWithImpl(this._self, this._then);

  final FilaAsientos _self;
  final $Res Function(FilaAsientos) _then;

/// Create a copy of FilaAsientos
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rowNumber = null,Object? seats = null,}) {
  return _then(FilaAsientos(
rowNumber: null == rowNumber ? _self.rowNumber : rowNumber // ignore: cast_nullable_to_non_nullable
as int,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as List<AsientoMapa>,
  ));
}

}


/// Adds pattern-matching-related methods to [FilaAsientos].
extension FilaAsientosPatterns on FilaAsientos {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FilaAsientos value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FilaAsientos() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FilaAsientos value)  $default,){
final _that = this;
switch (_that) {
case _FilaAsientos():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FilaAsientos value)?  $default,){
final _that = this;
switch (_that) {
case _FilaAsientos() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int rowNumber,  List<AsientoMapa> seats)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FilaAsientos() when $default != null:
return $default(_that.rowNumber,_that.seats);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int rowNumber,  List<AsientoMapa> seats)  $default,) {final _that = this;
switch (_that) {
case _FilaAsientos():
return $default(_that.rowNumber,_that.seats);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int rowNumber,  List<AsientoMapa> seats)?  $default,) {final _that = this;
switch (_that) {
case _FilaAsientos() when $default != null:
return $default(_that.rowNumber,_that.seats);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FilaAsientos implements FilaAsientos {
  const _FilaAsientos({required this.rowNumber,  List<AsientoMapa> seats = const <AsientoMapa>[]}): _seats = seats;
  factory _FilaAsientos.fromJson(Map<String, dynamic> json) => _$FilaAsientosFromJson(json);

@override final  int rowNumber;
 final  List<AsientoMapa> _seats;
@override@JsonKey() List<AsientoMapa> get seats {
  if (_seats is EqualUnmodifiableListView) return _seats;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seats);
}


/// Create a copy of FilaAsientos
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FilaAsientosCopyWith<_FilaAsientos> get copyWith => __$FilaAsientosCopyWithImpl<_FilaAsientos>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FilaAsientosToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FilaAsientos&&(identical(other.rowNumber, rowNumber) || other.rowNumber == rowNumber)&&const DeepCollectionEquality().equals(other.seats, _seats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,rowNumber,const DeepCollectionEquality().hash(_seats));
}

@override
String toString() {
    return 'FilaAsientos(rowNumber: $rowNumber, seats: $seats)';
}


}

/// @nodoc
abstract mixin class _$FilaAsientosCopyWith<$Res> implements $FilaAsientosCopyWith<$Res> {
  factory _$FilaAsientosCopyWith(_FilaAsientos value, $Res Function(_FilaAsientos) _then) = __$FilaAsientosCopyWithImpl;
@override @useResult
$Res call({
 int rowNumber, List<AsientoMapa> seats
});




}
/// @nodoc
class __$FilaAsientosCopyWithImpl<$Res>
    implements _$FilaAsientosCopyWith<$Res> {
  __$FilaAsientosCopyWithImpl(this._self, this._then);

  final _FilaAsientos _self;
  final $Res Function(_FilaAsientos) _then;

/// Create a copy of FilaAsientos
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rowNumber = null,Object? seats = null,}) {
  return _then(_FilaAsientos(
rowNumber: null == rowNumber ? _self.rowNumber : rowNumber // ignore: cast_nullable_to_non_nullable
as int,seats: null == seats ? _self._seats : seats // ignore: cast_nullable_to_non_nullable
as List<AsientoMapa>,
  ));
}


}


/// @nodoc
mixin _$MapaAsientos {

 String get trayectoId; String get numeroVuelo; List<FilaAsientos> get filas;
/// Create a copy of MapaAsientos
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapaAsientosCopyWith<MapaAsientos> get copyWith => _$MapaAsientosCopyWithImpl<MapaAsientos>(this as MapaAsientos, _$identity);

  /// Serializes this MapaAsientos to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapaAsientos;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapaAsientos&&(identical(other.trayectoId, _this.trayectoId) || other.trayectoId == _this.trayectoId)&&(identical(other.numeroVuelo, _this.numeroVuelo) || other.numeroVuelo == _this.numeroVuelo)&&const DeepCollectionEquality().equals(other.filas, _this.filas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapaAsientos;
  return Object.hash(runtimeType,_this.trayectoId,_this.numeroVuelo,const DeepCollectionEquality().hash(_this.filas));
}

@override
String toString() {
  final _this = this as MapaAsientos;
  return 'MapaAsientos(trayectoId: ${_this.trayectoId}, numeroVuelo: ${_this.numeroVuelo}, filas: ${_this.filas})';
}


}

/// @nodoc
abstract mixin class $MapaAsientosCopyWith<$Res>  {
  factory $MapaAsientosCopyWith(MapaAsientos value, $Res Function(MapaAsientos) _then) = _$MapaAsientosCopyWithImpl;
@useResult
$Res call({
 String trayectoId, String numeroVuelo, List<FilaAsientos> filas
});




}
/// @nodoc
class _$MapaAsientosCopyWithImpl<$Res>
    implements $MapaAsientosCopyWith<$Res> {
  _$MapaAsientosCopyWithImpl(this._self, this._then);

  final MapaAsientos _self;
  final $Res Function(MapaAsientos) _then;

/// Create a copy of MapaAsientos
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trayectoId = null,Object? numeroVuelo = null,Object? filas = null,}) {
  return _then(MapaAsientos(
trayectoId: null == trayectoId ? _self.trayectoId : trayectoId // ignore: cast_nullable_to_non_nullable
as String,numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,filas: null == filas ? _self.filas : filas // ignore: cast_nullable_to_non_nullable
as List<FilaAsientos>,
  ));
}

}


/// Adds pattern-matching-related methods to [MapaAsientos].
extension MapaAsientosPatterns on MapaAsientos {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapaAsientos value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapaAsientos() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapaAsientos value)  $default,){
final _that = this;
switch (_that) {
case _MapaAsientos():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapaAsientos value)?  $default,){
final _that = this;
switch (_that) {
case _MapaAsientos() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String trayectoId,  String numeroVuelo,  List<FilaAsientos> filas)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapaAsientos() when $default != null:
return $default(_that.trayectoId,_that.numeroVuelo,_that.filas);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String trayectoId,  String numeroVuelo,  List<FilaAsientos> filas)  $default,) {final _that = this;
switch (_that) {
case _MapaAsientos():
return $default(_that.trayectoId,_that.numeroVuelo,_that.filas);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String trayectoId,  String numeroVuelo,  List<FilaAsientos> filas)?  $default,) {final _that = this;
switch (_that) {
case _MapaAsientos() when $default != null:
return $default(_that.trayectoId,_that.numeroVuelo,_that.filas);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MapaAsientos implements MapaAsientos {
  const _MapaAsientos({required this.trayectoId, this.numeroVuelo = '',  List<FilaAsientos> filas = const <FilaAsientos>[]}): _filas = filas;
  factory _MapaAsientos.fromJson(Map<String, dynamic> json) => _$MapaAsientosFromJson(json);

@override final  String trayectoId;
@override@JsonKey() final  String numeroVuelo;
 final  List<FilaAsientos> _filas;
@override@JsonKey() List<FilaAsientos> get filas {
  if (_filas is EqualUnmodifiableListView) return _filas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_filas);
}


/// Create a copy of MapaAsientos
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapaAsientosCopyWith<_MapaAsientos> get copyWith => __$MapaAsientosCopyWithImpl<_MapaAsientos>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapaAsientosToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapaAsientos&&(identical(other.trayectoId, trayectoId) || other.trayectoId == trayectoId)&&(identical(other.numeroVuelo, numeroVuelo) || other.numeroVuelo == numeroVuelo)&&const DeepCollectionEquality().equals(other.filas, _filas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,trayectoId,numeroVuelo,const DeepCollectionEquality().hash(_filas));
}

@override
String toString() {
    return 'MapaAsientos(trayectoId: $trayectoId, numeroVuelo: $numeroVuelo, filas: $filas)';
}


}

/// @nodoc
abstract mixin class _$MapaAsientosCopyWith<$Res> implements $MapaAsientosCopyWith<$Res> {
  factory _$MapaAsientosCopyWith(_MapaAsientos value, $Res Function(_MapaAsientos) _then) = __$MapaAsientosCopyWithImpl;
@override @useResult
$Res call({
 String trayectoId, String numeroVuelo, List<FilaAsientos> filas
});




}
/// @nodoc
class __$MapaAsientosCopyWithImpl<$Res>
    implements _$MapaAsientosCopyWith<$Res> {
  __$MapaAsientosCopyWithImpl(this._self, this._then);

  final _MapaAsientos _self;
  final $Res Function(_MapaAsientos) _then;

/// Create a copy of MapaAsientos
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trayectoId = null,Object? numeroVuelo = null,Object? filas = null,}) {
  return _then(_MapaAsientos(
trayectoId: null == trayectoId ? _self.trayectoId : trayectoId // ignore: cast_nullable_to_non_nullable
as String,numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,filas: null == filas ? _self._filas : filas // ignore: cast_nullable_to_non_nullable
as List<FilaAsientos>,
  ));
}


}


/// @nodoc
mixin _$TextoLegal {

 String get version; String? get url;
/// Create a copy of TextoLegal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TextoLegalCopyWith<TextoLegal> get copyWith => _$TextoLegalCopyWithImpl<TextoLegal>(this as TextoLegal, _$identity);

  /// Serializes this TextoLegal to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TextoLegal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TextoLegal&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.url, _this.url) || other.url == _this.url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TextoLegal;
  return Object.hash(runtimeType,_this.version,_this.url);
}

@override
String toString() {
  final _this = this as TextoLegal;
  return 'TextoLegal(version: ${_this.version}, url: ${_this.url})';
}


}

/// @nodoc
abstract mixin class $TextoLegalCopyWith<$Res>  {
  factory $TextoLegalCopyWith(TextoLegal value, $Res Function(TextoLegal) _then) = _$TextoLegalCopyWithImpl;
@useResult
$Res call({
 String version, String? url
});




}
/// @nodoc
class _$TextoLegalCopyWithImpl<$Res>
    implements $TextoLegalCopyWith<$Res> {
  _$TextoLegalCopyWithImpl(this._self, this._then);

  final TextoLegal _self;
  final $Res Function(TextoLegal) _then;

/// Create a copy of TextoLegal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? url = freezed,}) {
  return _then(TextoLegal(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TextoLegal].
extension TextoLegalPatterns on TextoLegal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TextoLegal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TextoLegal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TextoLegal value)  $default,){
final _that = this;
switch (_that) {
case _TextoLegal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TextoLegal value)?  $default,){
final _that = this;
switch (_that) {
case _TextoLegal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String version,  String? url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TextoLegal() when $default != null:
return $default(_that.version,_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String version,  String? url)  $default,) {final _that = this;
switch (_that) {
case _TextoLegal():
return $default(_that.version,_that.url);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String version,  String? url)?  $default,) {final _that = this;
switch (_that) {
case _TextoLegal() when $default != null:
return $default(_that.version,_that.url);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TextoLegal implements TextoLegal {
  const _TextoLegal({required this.version, this.url});
  factory _TextoLegal.fromJson(Map<String, dynamic> json) => _$TextoLegalFromJson(json);

@override final  String version;
@override final  String? url;

/// Create a copy of TextoLegal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TextoLegalCopyWith<_TextoLegal> get copyWith => __$TextoLegalCopyWithImpl<_TextoLegal>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TextoLegalToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TextoLegal&&(identical(other.version, version) || other.version == version)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,url);
}

@override
String toString() {
    return 'TextoLegal(version: $version, url: $url)';
}


}

/// @nodoc
abstract mixin class _$TextoLegalCopyWith<$Res> implements $TextoLegalCopyWith<$Res> {
  factory _$TextoLegalCopyWith(_TextoLegal value, $Res Function(_TextoLegal) _then) = __$TextoLegalCopyWithImpl;
@override @useResult
$Res call({
 String version, String? url
});




}
/// @nodoc
class __$TextoLegalCopyWithImpl<$Res>
    implements _$TextoLegalCopyWith<$Res> {
  __$TextoLegalCopyWithImpl(this._self, this._then);

  final _TextoLegal _self;
  final $Res Function(_TextoLegal) _then;

/// Create a copy of TextoLegal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? url = freezed,}) {
  return _then(_TextoLegal(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TextosLegales {

 TextoLegal? get terminos; TextoLegal? get condicionesTransporte;
/// Create a copy of TextosLegales
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TextosLegalesCopyWith<TextosLegales> get copyWith => _$TextosLegalesCopyWithImpl<TextosLegales>(this as TextosLegales, _$identity);

  /// Serializes this TextosLegales to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TextosLegales;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TextosLegales&&(identical(other.terminos, _this.terminos) || other.terminos == _this.terminos)&&(identical(other.condicionesTransporte, _this.condicionesTransporte) || other.condicionesTransporte == _this.condicionesTransporte));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TextosLegales;
  return Object.hash(runtimeType,_this.terminos,_this.condicionesTransporte);
}

@override
String toString() {
  final _this = this as TextosLegales;
  return 'TextosLegales(terminos: ${_this.terminos}, condicionesTransporte: ${_this.condicionesTransporte})';
}


}

/// @nodoc
abstract mixin class $TextosLegalesCopyWith<$Res>  {
  factory $TextosLegalesCopyWith(TextosLegales value, $Res Function(TextosLegales) _then) = _$TextosLegalesCopyWithImpl;
@useResult
$Res call({
 TextoLegal? terminos, TextoLegal? condicionesTransporte
});


$TextoLegalCopyWith<$Res>? get terminos;$TextoLegalCopyWith<$Res>? get condicionesTransporte;

}
/// @nodoc
class _$TextosLegalesCopyWithImpl<$Res>
    implements $TextosLegalesCopyWith<$Res> {
  _$TextosLegalesCopyWithImpl(this._self, this._then);

  final TextosLegales _self;
  final $Res Function(TextosLegales) _then;

/// Create a copy of TextosLegales
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? terminos = freezed,Object? condicionesTransporte = freezed,}) {
  return _then(TextosLegales(
terminos: freezed == terminos ? _self.terminos : terminos // ignore: cast_nullable_to_non_nullable
as TextoLegal?,condicionesTransporte: freezed == condicionesTransporte ? _self.condicionesTransporte : condicionesTransporte // ignore: cast_nullable_to_non_nullable
as TextoLegal?,
  ));
}
/// Create a copy of TextosLegales
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TextoLegalCopyWith<$Res>? get terminos {
    if (_self.terminos == null) {
    return null;
  }

  return $TextoLegalCopyWith<$Res>(_self.terminos!, (value) {
    return _then(_self.copyWith(terminos: value));
  });
}/// Create a copy of TextosLegales
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TextoLegalCopyWith<$Res>? get condicionesTransporte {
    if (_self.condicionesTransporte == null) {
    return null;
  }

  return $TextoLegalCopyWith<$Res>(_self.condicionesTransporte!, (value) {
    return _then(_self.copyWith(condicionesTransporte: value));
  });
}
}


/// Adds pattern-matching-related methods to [TextosLegales].
extension TextosLegalesPatterns on TextosLegales {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TextosLegales value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TextosLegales() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TextosLegales value)  $default,){
final _that = this;
switch (_that) {
case _TextosLegales():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TextosLegales value)?  $default,){
final _that = this;
switch (_that) {
case _TextosLegales() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TextoLegal? terminos,  TextoLegal? condicionesTransporte)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TextosLegales() when $default != null:
return $default(_that.terminos,_that.condicionesTransporte);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TextoLegal? terminos,  TextoLegal? condicionesTransporte)  $default,) {final _that = this;
switch (_that) {
case _TextosLegales():
return $default(_that.terminos,_that.condicionesTransporte);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TextoLegal? terminos,  TextoLegal? condicionesTransporte)?  $default,) {final _that = this;
switch (_that) {
case _TextosLegales() when $default != null:
return $default(_that.terminos,_that.condicionesTransporte);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TextosLegales implements TextosLegales {
  const _TextosLegales({this.terminos, this.condicionesTransporte});
  factory _TextosLegales.fromJson(Map<String, dynamic> json) => _$TextosLegalesFromJson(json);

@override final  TextoLegal? terminos;
@override final  TextoLegal? condicionesTransporte;

/// Create a copy of TextosLegales
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TextosLegalesCopyWith<_TextosLegales> get copyWith => __$TextosLegalesCopyWithImpl<_TextosLegales>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TextosLegalesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TextosLegales&&(identical(other.terminos, terminos) || other.terminos == terminos)&&(identical(other.condicionesTransporte, condicionesTransporte) || other.condicionesTransporte == condicionesTransporte));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,terminos,condicionesTransporte);
}

@override
String toString() {
    return 'TextosLegales(terminos: $terminos, condicionesTransporte: $condicionesTransporte)';
}


}

/// @nodoc
abstract mixin class _$TextosLegalesCopyWith<$Res> implements $TextosLegalesCopyWith<$Res> {
  factory _$TextosLegalesCopyWith(_TextosLegales value, $Res Function(_TextosLegales) _then) = __$TextosLegalesCopyWithImpl;
@override @useResult
$Res call({
 TextoLegal? terminos, TextoLegal? condicionesTransporte
});


@override $TextoLegalCopyWith<$Res>? get terminos;@override $TextoLegalCopyWith<$Res>? get condicionesTransporte;

}
/// @nodoc
class __$TextosLegalesCopyWithImpl<$Res>
    implements _$TextosLegalesCopyWith<$Res> {
  __$TextosLegalesCopyWithImpl(this._self, this._then);

  final _TextosLegales _self;
  final $Res Function(_TextosLegales) _then;

/// Create a copy of TextosLegales
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? terminos = freezed,Object? condicionesTransporte = freezed,}) {
  return _then(_TextosLegales(
terminos: freezed == terminos ? _self.terminos : terminos // ignore: cast_nullable_to_non_nullable
as TextoLegal?,condicionesTransporte: freezed == condicionesTransporte ? _self.condicionesTransporte : condicionesTransporte // ignore: cast_nullable_to_non_nullable
as TextoLegal?,
  ));
}

/// Create a copy of TextosLegales
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TextoLegalCopyWith<$Res>? get terminos {
    if (_self.terminos == null) {
    return null;
  }

  return $TextoLegalCopyWith<$Res>(_self.terminos!, (value) {
    return _then(_self.copyWith(terminos: value));
  });
}/// Create a copy of TextosLegales
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TextoLegalCopyWith<$Res>? get condicionesTransporte {
    if (_self.condicionesTransporte == null) {
    return null;
  }

  return $TextoLegalCopyWith<$Res>(_self.condicionesTransporte!, (value) {
    return _then(_self.copyWith(condicionesTransporte: value));
  });
}
}


/// @nodoc
mixin _$IdentificacionFiscal {

 String get tipo; String get etiqueta; String get patron;
/// Create a copy of IdentificacionFiscal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IdentificacionFiscalCopyWith<IdentificacionFiscal> get copyWith => _$IdentificacionFiscalCopyWithImpl<IdentificacionFiscal>(this as IdentificacionFiscal, _$identity);

  /// Serializes this IdentificacionFiscal to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as IdentificacionFiscal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IdentificacionFiscal&&(identical(other.tipo, _this.tipo) || other.tipo == _this.tipo)&&(identical(other.etiqueta, _this.etiqueta) || other.etiqueta == _this.etiqueta)&&(identical(other.patron, _this.patron) || other.patron == _this.patron));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as IdentificacionFiscal;
  return Object.hash(runtimeType,_this.tipo,_this.etiqueta,_this.patron);
}

@override
String toString() {
  final _this = this as IdentificacionFiscal;
  return 'IdentificacionFiscal(tipo: ${_this.tipo}, etiqueta: ${_this.etiqueta}, patron: ${_this.patron})';
}


}

/// @nodoc
abstract mixin class $IdentificacionFiscalCopyWith<$Res>  {
  factory $IdentificacionFiscalCopyWith(IdentificacionFiscal value, $Res Function(IdentificacionFiscal) _then) = _$IdentificacionFiscalCopyWithImpl;
@useResult
$Res call({
 String tipo, String etiqueta, String patron
});




}
/// @nodoc
class _$IdentificacionFiscalCopyWithImpl<$Res>
    implements $IdentificacionFiscalCopyWith<$Res> {
  _$IdentificacionFiscalCopyWithImpl(this._self, this._then);

  final IdentificacionFiscal _self;
  final $Res Function(IdentificacionFiscal) _then;

/// Create a copy of IdentificacionFiscal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tipo = null,Object? etiqueta = null,Object? patron = null,}) {
  return _then(IdentificacionFiscal(
tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,etiqueta: null == etiqueta ? _self.etiqueta : etiqueta // ignore: cast_nullable_to_non_nullable
as String,patron: null == patron ? _self.patron : patron // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [IdentificacionFiscal].
extension IdentificacionFiscalPatterns on IdentificacionFiscal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IdentificacionFiscal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IdentificacionFiscal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IdentificacionFiscal value)  $default,){
final _that = this;
switch (_that) {
case _IdentificacionFiscal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IdentificacionFiscal value)?  $default,){
final _that = this;
switch (_that) {
case _IdentificacionFiscal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tipo,  String etiqueta,  String patron)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IdentificacionFiscal() when $default != null:
return $default(_that.tipo,_that.etiqueta,_that.patron);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tipo,  String etiqueta,  String patron)  $default,) {final _that = this;
switch (_that) {
case _IdentificacionFiscal():
return $default(_that.tipo,_that.etiqueta,_that.patron);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tipo,  String etiqueta,  String patron)?  $default,) {final _that = this;
switch (_that) {
case _IdentificacionFiscal() when $default != null:
return $default(_that.tipo,_that.etiqueta,_that.patron);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _IdentificacionFiscal implements IdentificacionFiscal {
  const _IdentificacionFiscal({required this.tipo, this.etiqueta = '', this.patron = ''});
  factory _IdentificacionFiscal.fromJson(Map<String, dynamic> json) => _$IdentificacionFiscalFromJson(json);

@override final  String tipo;
@override@JsonKey() final  String etiqueta;
@override@JsonKey() final  String patron;

/// Create a copy of IdentificacionFiscal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IdentificacionFiscalCopyWith<_IdentificacionFiscal> get copyWith => __$IdentificacionFiscalCopyWithImpl<_IdentificacionFiscal>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IdentificacionFiscalToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IdentificacionFiscal&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.etiqueta, etiqueta) || other.etiqueta == etiqueta)&&(identical(other.patron, patron) || other.patron == patron));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tipo,etiqueta,patron);
}

@override
String toString() {
    return 'IdentificacionFiscal(tipo: $tipo, etiqueta: $etiqueta, patron: $patron)';
}


}

/// @nodoc
abstract mixin class _$IdentificacionFiscalCopyWith<$Res> implements $IdentificacionFiscalCopyWith<$Res> {
  factory _$IdentificacionFiscalCopyWith(_IdentificacionFiscal value, $Res Function(_IdentificacionFiscal) _then) = __$IdentificacionFiscalCopyWithImpl;
@override @useResult
$Res call({
 String tipo, String etiqueta, String patron
});




}
/// @nodoc
class __$IdentificacionFiscalCopyWithImpl<$Res>
    implements _$IdentificacionFiscalCopyWith<$Res> {
  __$IdentificacionFiscalCopyWithImpl(this._self, this._then);

  final _IdentificacionFiscal _self;
  final $Res Function(_IdentificacionFiscal) _then;

/// Create a copy of IdentificacionFiscal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tipo = null,Object? etiqueta = null,Object? patron = null,}) {
  return _then(_IdentificacionFiscal(
tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,etiqueta: null == etiqueta ? _self.etiqueta : etiqueta // ignore: cast_nullable_to_non_nullable
as String,patron: null == patron ? _self.patron : patron // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MercadoView {

 String get codigo; String get pais; String get nombre; TextosLegales get textosLegales; List<IdentificacionFiscal> get identificacionesFiscales;
/// Create a copy of MercadoView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MercadoViewCopyWith<MercadoView> get copyWith => _$MercadoViewCopyWithImpl<MercadoView>(this as MercadoView, _$identity);

  /// Serializes this MercadoView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MercadoView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MercadoView&&(identical(other.codigo, _this.codigo) || other.codigo == _this.codigo)&&(identical(other.pais, _this.pais) || other.pais == _this.pais)&&(identical(other.nombre, _this.nombre) || other.nombre == _this.nombre)&&(identical(other.textosLegales, _this.textosLegales) || other.textosLegales == _this.textosLegales)&&const DeepCollectionEquality().equals(other.identificacionesFiscales, _this.identificacionesFiscales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MercadoView;
  return Object.hash(runtimeType,_this.codigo,_this.pais,_this.nombre,_this.textosLegales,const DeepCollectionEquality().hash(_this.identificacionesFiscales));
}

@override
String toString() {
  final _this = this as MercadoView;
  return 'MercadoView(codigo: ${_this.codigo}, pais: ${_this.pais}, nombre: ${_this.nombre}, textosLegales: ${_this.textosLegales}, identificacionesFiscales: ${_this.identificacionesFiscales})';
}


}

/// @nodoc
abstract mixin class $MercadoViewCopyWith<$Res>  {
  factory $MercadoViewCopyWith(MercadoView value, $Res Function(MercadoView) _then) = _$MercadoViewCopyWithImpl;
@useResult
$Res call({
 String codigo, String pais, String nombre, TextosLegales textosLegales, List<IdentificacionFiscal> identificacionesFiscales
});


$TextosLegalesCopyWith<$Res> get textosLegales;

}
/// @nodoc
class _$MercadoViewCopyWithImpl<$Res>
    implements $MercadoViewCopyWith<$Res> {
  _$MercadoViewCopyWithImpl(this._self, this._then);

  final MercadoView _self;
  final $Res Function(MercadoView) _then;

/// Create a copy of MercadoView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? codigo = null,Object? pais = null,Object? nombre = null,Object? textosLegales = null,Object? identificacionesFiscales = null,}) {
  return _then(MercadoView(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,pais: null == pais ? _self.pais : pais // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,textosLegales: null == textosLegales ? _self.textosLegales : textosLegales // ignore: cast_nullable_to_non_nullable
as TextosLegales,identificacionesFiscales: null == identificacionesFiscales ? _self.identificacionesFiscales : identificacionesFiscales // ignore: cast_nullable_to_non_nullable
as List<IdentificacionFiscal>,
  ));
}
/// Create a copy of MercadoView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TextosLegalesCopyWith<$Res> get textosLegales {
  
  return $TextosLegalesCopyWith<$Res>(_self.textosLegales, (value) {
    return _then(_self.copyWith(textosLegales: value));
  });
}
}


/// Adds pattern-matching-related methods to [MercadoView].
extension MercadoViewPatterns on MercadoView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MercadoView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MercadoView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MercadoView value)  $default,){
final _that = this;
switch (_that) {
case _MercadoView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MercadoView value)?  $default,){
final _that = this;
switch (_that) {
case _MercadoView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String codigo,  String pais,  String nombre,  TextosLegales textosLegales,  List<IdentificacionFiscal> identificacionesFiscales)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MercadoView() when $default != null:
return $default(_that.codigo,_that.pais,_that.nombre,_that.textosLegales,_that.identificacionesFiscales);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String codigo,  String pais,  String nombre,  TextosLegales textosLegales,  List<IdentificacionFiscal> identificacionesFiscales)  $default,) {final _that = this;
switch (_that) {
case _MercadoView():
return $default(_that.codigo,_that.pais,_that.nombre,_that.textosLegales,_that.identificacionesFiscales);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String codigo,  String pais,  String nombre,  TextosLegales textosLegales,  List<IdentificacionFiscal> identificacionesFiscales)?  $default,) {final _that = this;
switch (_that) {
case _MercadoView() when $default != null:
return $default(_that.codigo,_that.pais,_that.nombre,_that.textosLegales,_that.identificacionesFiscales);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MercadoView implements MercadoView {
  const _MercadoView({required this.codigo, this.pais = 'EC', this.nombre = '', this.textosLegales = const TextosLegales(),  List<IdentificacionFiscal> identificacionesFiscales = const <IdentificacionFiscal>[]}): _identificacionesFiscales = identificacionesFiscales;
  factory _MercadoView.fromJson(Map<String, dynamic> json) => _$MercadoViewFromJson(json);

@override final  String codigo;
@override@JsonKey() final  String pais;
@override@JsonKey() final  String nombre;
@override@JsonKey() final  TextosLegales textosLegales;
 final  List<IdentificacionFiscal> _identificacionesFiscales;
@override@JsonKey() List<IdentificacionFiscal> get identificacionesFiscales {
  if (_identificacionesFiscales is EqualUnmodifiableListView) return _identificacionesFiscales;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_identificacionesFiscales);
}


/// Create a copy of MercadoView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MercadoViewCopyWith<_MercadoView> get copyWith => __$MercadoViewCopyWithImpl<_MercadoView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MercadoViewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MercadoView&&(identical(other.codigo, codigo) || other.codigo == codigo)&&(identical(other.pais, pais) || other.pais == pais)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.textosLegales, textosLegales) || other.textosLegales == textosLegales)&&const DeepCollectionEquality().equals(other.identificacionesFiscales, _identificacionesFiscales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,codigo,pais,nombre,textosLegales,const DeepCollectionEquality().hash(_identificacionesFiscales));
}

@override
String toString() {
    return 'MercadoView(codigo: $codigo, pais: $pais, nombre: $nombre, textosLegales: $textosLegales, identificacionesFiscales: $identificacionesFiscales)';
}


}

/// @nodoc
abstract mixin class _$MercadoViewCopyWith<$Res> implements $MercadoViewCopyWith<$Res> {
  factory _$MercadoViewCopyWith(_MercadoView value, $Res Function(_MercadoView) _then) = __$MercadoViewCopyWithImpl;
@override @useResult
$Res call({
 String codigo, String pais, String nombre, TextosLegales textosLegales, List<IdentificacionFiscal> identificacionesFiscales
});


@override $TextosLegalesCopyWith<$Res> get textosLegales;

}
/// @nodoc
class __$MercadoViewCopyWithImpl<$Res>
    implements _$MercadoViewCopyWith<$Res> {
  __$MercadoViewCopyWithImpl(this._self, this._then);

  final _MercadoView _self;
  final $Res Function(_MercadoView) _then;

/// Create a copy of MercadoView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? codigo = null,Object? pais = null,Object? nombre = null,Object? textosLegales = null,Object? identificacionesFiscales = null,}) {
  return _then(_MercadoView(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,pais: null == pais ? _self.pais : pais // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,textosLegales: null == textosLegales ? _self.textosLegales : textosLegales // ignore: cast_nullable_to_non_nullable
as TextosLegales,identificacionesFiscales: null == identificacionesFiscales ? _self._identificacionesFiscales : identificacionesFiscales // ignore: cast_nullable_to_non_nullable
as List<IdentificacionFiscal>,
  ));
}

/// Create a copy of MercadoView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TextosLegalesCopyWith<$Res> get textosLegales {
  
  return $TextosLegalesCopyWith<$Res>(_self.textosLegales, (value) {
    return _then(_self.copyWith(textosLegales: value));
  });
}
}

// dart format on
