// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OperadorRef {

 String get codigo; String get nombre;
/// Create a copy of OperadorRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OperadorRefCopyWith<OperadorRef> get copyWith => _$OperadorRefCopyWithImpl<OperadorRef>(this as OperadorRef, _$identity);

  /// Serializes this OperadorRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OperadorRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OperadorRef&&(identical(other.codigo, _this.codigo) || other.codigo == _this.codigo)&&(identical(other.nombre, _this.nombre) || other.nombre == _this.nombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OperadorRef;
  return Object.hash(runtimeType,_this.codigo,_this.nombre);
}

@override
String toString() {
  final _this = this as OperadorRef;
  return 'OperadorRef(codigo: ${_this.codigo}, nombre: ${_this.nombre})';
}


}

/// @nodoc
abstract mixin class $OperadorRefCopyWith<$Res>  {
  factory $OperadorRefCopyWith(OperadorRef value, $Res Function(OperadorRef) _then) = _$OperadorRefCopyWithImpl;
@useResult
$Res call({
 String codigo, String nombre
});




}
/// @nodoc
class _$OperadorRefCopyWithImpl<$Res>
    implements $OperadorRefCopyWith<$Res> {
  _$OperadorRefCopyWithImpl(this._self, this._then);

  final OperadorRef _self;
  final $Res Function(OperadorRef) _then;

/// Create a copy of OperadorRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? codigo = null,Object? nombre = null,}) {
  return _then(OperadorRef(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OperadorRef].
extension OperadorRefPatterns on OperadorRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OperadorRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OperadorRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OperadorRef value)  $default,){
final _that = this;
switch (_that) {
case _OperadorRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OperadorRef value)?  $default,){
final _that = this;
switch (_that) {
case _OperadorRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String codigo,  String nombre)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OperadorRef() when $default != null:
return $default(_that.codigo,_that.nombre);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String codigo,  String nombre)  $default,) {final _that = this;
switch (_that) {
case _OperadorRef():
return $default(_that.codigo,_that.nombre);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String codigo,  String nombre)?  $default,) {final _that = this;
switch (_that) {
case _OperadorRef() when $default != null:
return $default(_that.codigo,_that.nombre);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OperadorRef implements OperadorRef {
  const _OperadorRef({this.codigo = '', this.nombre = ''});
  factory _OperadorRef.fromJson(Map<String, dynamic> json) => _$OperadorRefFromJson(json);

@override@JsonKey() final  String codigo;
@override@JsonKey() final  String nombre;

/// Create a copy of OperadorRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OperadorRefCopyWith<_OperadorRef> get copyWith => __$OperadorRefCopyWithImpl<_OperadorRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OperadorRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OperadorRef&&(identical(other.codigo, codigo) || other.codigo == codigo)&&(identical(other.nombre, nombre) || other.nombre == nombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,codigo,nombre);
}

@override
String toString() {
    return 'OperadorRef(codigo: $codigo, nombre: $nombre)';
}


}

/// @nodoc
abstract mixin class _$OperadorRefCopyWith<$Res> implements $OperadorRefCopyWith<$Res> {
  factory _$OperadorRefCopyWith(_OperadorRef value, $Res Function(_OperadorRef) _then) = __$OperadorRefCopyWithImpl;
@override @useResult
$Res call({
 String codigo, String nombre
});




}
/// @nodoc
class __$OperadorRefCopyWithImpl<$Res>
    implements _$OperadorRefCopyWith<$Res> {
  __$OperadorRefCopyWithImpl(this._self, this._then);

  final _OperadorRef _self;
  final $Res Function(_OperadorRef) _then;

/// Create a copy of OperadorRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? codigo = null,Object? nombre = null,}) {
  return _then(_OperadorRef(
codigo: null == codigo ? _self.codigo : codigo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AeropuertoRef {

 String get iata; String get ciudad; String get nombre;
/// Create a copy of AeropuertoRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AeropuertoRefCopyWith<AeropuertoRef> get copyWith => _$AeropuertoRefCopyWithImpl<AeropuertoRef>(this as AeropuertoRef, _$identity);

  /// Serializes this AeropuertoRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AeropuertoRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AeropuertoRef&&(identical(other.iata, _this.iata) || other.iata == _this.iata)&&(identical(other.ciudad, _this.ciudad) || other.ciudad == _this.ciudad)&&(identical(other.nombre, _this.nombre) || other.nombre == _this.nombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AeropuertoRef;
  return Object.hash(runtimeType,_this.iata,_this.ciudad,_this.nombre);
}

@override
String toString() {
  final _this = this as AeropuertoRef;
  return 'AeropuertoRef(iata: ${_this.iata}, ciudad: ${_this.ciudad}, nombre: ${_this.nombre})';
}


}

/// @nodoc
abstract mixin class $AeropuertoRefCopyWith<$Res>  {
  factory $AeropuertoRefCopyWith(AeropuertoRef value, $Res Function(AeropuertoRef) _then) = _$AeropuertoRefCopyWithImpl;
@useResult
$Res call({
 String iata, String ciudad, String nombre
});




}
/// @nodoc
class _$AeropuertoRefCopyWithImpl<$Res>
    implements $AeropuertoRefCopyWith<$Res> {
  _$AeropuertoRefCopyWithImpl(this._self, this._then);

  final AeropuertoRef _self;
  final $Res Function(AeropuertoRef) _then;

/// Create a copy of AeropuertoRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? iata = null,Object? ciudad = null,Object? nombre = null,}) {
  return _then(AeropuertoRef(
iata: null == iata ? _self.iata : iata // ignore: cast_nullable_to_non_nullable
as String,ciudad: null == ciudad ? _self.ciudad : ciudad // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AeropuertoRef].
extension AeropuertoRefPatterns on AeropuertoRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AeropuertoRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AeropuertoRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AeropuertoRef value)  $default,){
final _that = this;
switch (_that) {
case _AeropuertoRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AeropuertoRef value)?  $default,){
final _that = this;
switch (_that) {
case _AeropuertoRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String iata,  String ciudad,  String nombre)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AeropuertoRef() when $default != null:
return $default(_that.iata,_that.ciudad,_that.nombre);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String iata,  String ciudad,  String nombre)  $default,) {final _that = this;
switch (_that) {
case _AeropuertoRef():
return $default(_that.iata,_that.ciudad,_that.nombre);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String iata,  String ciudad,  String nombre)?  $default,) {final _that = this;
switch (_that) {
case _AeropuertoRef() when $default != null:
return $default(_that.iata,_that.ciudad,_that.nombre);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AeropuertoRef implements AeropuertoRef {
  const _AeropuertoRef({required this.iata, this.ciudad = '', this.nombre = ''});
  factory _AeropuertoRef.fromJson(Map<String, dynamic> json) => _$AeropuertoRefFromJson(json);

@override final  String iata;
@override@JsonKey() final  String ciudad;
@override@JsonKey() final  String nombre;

/// Create a copy of AeropuertoRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AeropuertoRefCopyWith<_AeropuertoRef> get copyWith => __$AeropuertoRefCopyWithImpl<_AeropuertoRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AeropuertoRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AeropuertoRef&&(identical(other.iata, iata) || other.iata == iata)&&(identical(other.ciudad, ciudad) || other.ciudad == ciudad)&&(identical(other.nombre, nombre) || other.nombre == nombre));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,iata,ciudad,nombre);
}

@override
String toString() {
    return 'AeropuertoRef(iata: $iata, ciudad: $ciudad, nombre: $nombre)';
}


}

/// @nodoc
abstract mixin class _$AeropuertoRefCopyWith<$Res> implements $AeropuertoRefCopyWith<$Res> {
  factory _$AeropuertoRefCopyWith(_AeropuertoRef value, $Res Function(_AeropuertoRef) _then) = __$AeropuertoRefCopyWithImpl;
@override @useResult
$Res call({
 String iata, String ciudad, String nombre
});




}
/// @nodoc
class __$AeropuertoRefCopyWithImpl<$Res>
    implements _$AeropuertoRefCopyWith<$Res> {
  __$AeropuertoRefCopyWithImpl(this._self, this._then);

  final _AeropuertoRef _self;
  final $Res Function(_AeropuertoRef) _then;

/// Create a copy of AeropuertoRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? iata = null,Object? ciudad = null,Object? nombre = null,}) {
  return _then(_AeropuertoRef(
iata: null == iata ? _self.iata : iata // ignore: cast_nullable_to_non_nullable
as String,ciudad: null == ciudad ? _self.ciudad : ciudad // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Itinerario {

 String get itinerarioId; String get numeroVuelo; AeropuertoRef get origen; AeropuertoRef get destino; String get salida; String get llegada; OperadorRef? get operador; int get duracionMinutos; int get escalas; bool get cruceDeDia; Monto? get precioDesde; String get familiaDesde; List<String> get distintivos; bool get ultimosAsientos; bool get agotado;
/// Create a copy of Itinerario
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItinerarioCopyWith<Itinerario> get copyWith => _$ItinerarioCopyWithImpl<Itinerario>(this as Itinerario, _$identity);

  /// Serializes this Itinerario to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Itinerario;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Itinerario&&(identical(other.itinerarioId, _this.itinerarioId) || other.itinerarioId == _this.itinerarioId)&&(identical(other.numeroVuelo, _this.numeroVuelo) || other.numeroVuelo == _this.numeroVuelo)&&(identical(other.origen, _this.origen) || other.origen == _this.origen)&&(identical(other.destino, _this.destino) || other.destino == _this.destino)&&(identical(other.salida, _this.salida) || other.salida == _this.salida)&&(identical(other.llegada, _this.llegada) || other.llegada == _this.llegada)&&(identical(other.operador, _this.operador) || other.operador == _this.operador)&&(identical(other.duracionMinutos, _this.duracionMinutos) || other.duracionMinutos == _this.duracionMinutos)&&(identical(other.escalas, _this.escalas) || other.escalas == _this.escalas)&&(identical(other.cruceDeDia, _this.cruceDeDia) || other.cruceDeDia == _this.cruceDeDia)&&(identical(other.precioDesde, _this.precioDesde) || other.precioDesde == _this.precioDesde)&&(identical(other.familiaDesde, _this.familiaDesde) || other.familiaDesde == _this.familiaDesde)&&const DeepCollectionEquality().equals(other.distintivos, _this.distintivos)&&(identical(other.ultimosAsientos, _this.ultimosAsientos) || other.ultimosAsientos == _this.ultimosAsientos)&&(identical(other.agotado, _this.agotado) || other.agotado == _this.agotado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Itinerario;
  return Object.hash(runtimeType,_this.itinerarioId,_this.numeroVuelo,_this.origen,_this.destino,_this.salida,_this.llegada,_this.operador,_this.duracionMinutos,_this.escalas,_this.cruceDeDia,_this.precioDesde,_this.familiaDesde,const DeepCollectionEquality().hash(_this.distintivos),_this.ultimosAsientos,_this.agotado);
}

@override
String toString() {
  final _this = this as Itinerario;
  return 'Itinerario(itinerarioId: ${_this.itinerarioId}, numeroVuelo: ${_this.numeroVuelo}, origen: ${_this.origen}, destino: ${_this.destino}, salida: ${_this.salida}, llegada: ${_this.llegada}, operador: ${_this.operador}, duracionMinutos: ${_this.duracionMinutos}, escalas: ${_this.escalas}, cruceDeDia: ${_this.cruceDeDia}, precioDesde: ${_this.precioDesde}, familiaDesde: ${_this.familiaDesde}, distintivos: ${_this.distintivos}, ultimosAsientos: ${_this.ultimosAsientos}, agotado: ${_this.agotado})';
}


}

/// @nodoc
abstract mixin class $ItinerarioCopyWith<$Res>  {
  factory $ItinerarioCopyWith(Itinerario value, $Res Function(Itinerario) _then) = _$ItinerarioCopyWithImpl;
@useResult
$Res call({
 String itinerarioId, String numeroVuelo, AeropuertoRef origen, AeropuertoRef destino, String salida, String llegada, OperadorRef? operador, int duracionMinutos, int escalas, bool cruceDeDia, Monto? precioDesde, String familiaDesde, List<String> distintivos, bool ultimosAsientos, bool agotado
});


$AeropuertoRefCopyWith<$Res> get origen;$AeropuertoRefCopyWith<$Res> get destino;$OperadorRefCopyWith<$Res>? get operador;$MontoCopyWith<$Res>? get precioDesde;

}
/// @nodoc
class _$ItinerarioCopyWithImpl<$Res>
    implements $ItinerarioCopyWith<$Res> {
  _$ItinerarioCopyWithImpl(this._self, this._then);

  final Itinerario _self;
  final $Res Function(Itinerario) _then;

/// Create a copy of Itinerario
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itinerarioId = null,Object? numeroVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,Object? llegada = null,Object? operador = freezed,Object? duracionMinutos = null,Object? escalas = null,Object? cruceDeDia = null,Object? precioDesde = freezed,Object? familiaDesde = null,Object? distintivos = null,Object? ultimosAsientos = null,Object? agotado = null,}) {
  return _then(Itinerario(
itinerarioId: null == itinerarioId ? _self.itinerarioId : itinerarioId // ignore: cast_nullable_to_non_nullable
as String,numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as AeropuertoRef,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as AeropuertoRef,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,llegada: null == llegada ? _self.llegada : llegada // ignore: cast_nullable_to_non_nullable
as String,operador: freezed == operador ? _self.operador : operador // ignore: cast_nullable_to_non_nullable
as OperadorRef?,duracionMinutos: null == duracionMinutos ? _self.duracionMinutos : duracionMinutos // ignore: cast_nullable_to_non_nullable
as int,escalas: null == escalas ? _self.escalas : escalas // ignore: cast_nullable_to_non_nullable
as int,cruceDeDia: null == cruceDeDia ? _self.cruceDeDia : cruceDeDia // ignore: cast_nullable_to_non_nullable
as bool,precioDesde: freezed == precioDesde ? _self.precioDesde : precioDesde // ignore: cast_nullable_to_non_nullable
as Monto?,familiaDesde: null == familiaDesde ? _self.familiaDesde : familiaDesde // ignore: cast_nullable_to_non_nullable
as String,distintivos: null == distintivos ? _self.distintivos : distintivos // ignore: cast_nullable_to_non_nullable
as List<String>,ultimosAsientos: null == ultimosAsientos ? _self.ultimosAsientos : ultimosAsientos // ignore: cast_nullable_to_non_nullable
as bool,agotado: null == agotado ? _self.agotado : agotado // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Itinerario
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AeropuertoRefCopyWith<$Res> get origen {
  
  return $AeropuertoRefCopyWith<$Res>(_self.origen, (value) {
    return _then(_self.copyWith(origen: value));
  });
}/// Create a copy of Itinerario
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AeropuertoRefCopyWith<$Res> get destino {
  
  return $AeropuertoRefCopyWith<$Res>(_self.destino, (value) {
    return _then(_self.copyWith(destino: value));
  });
}/// Create a copy of Itinerario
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
}/// Create a copy of Itinerario
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res>? get precioDesde {
    if (_self.precioDesde == null) {
    return null;
  }

  return $MontoCopyWith<$Res>(_self.precioDesde!, (value) {
    return _then(_self.copyWith(precioDesde: value));
  });
}
}


/// Adds pattern-matching-related methods to [Itinerario].
extension ItinerarioPatterns on Itinerario {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Itinerario value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Itinerario() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Itinerario value)  $default,){
final _that = this;
switch (_that) {
case _Itinerario():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Itinerario value)?  $default,){
final _that = this;
switch (_that) {
case _Itinerario() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itinerarioId,  String numeroVuelo,  AeropuertoRef origen,  AeropuertoRef destino,  String salida,  String llegada,  OperadorRef? operador,  int duracionMinutos,  int escalas,  bool cruceDeDia,  Monto? precioDesde,  String familiaDesde,  List<String> distintivos,  bool ultimosAsientos,  bool agotado)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Itinerario() when $default != null:
return $default(_that.itinerarioId,_that.numeroVuelo,_that.origen,_that.destino,_that.salida,_that.llegada,_that.operador,_that.duracionMinutos,_that.escalas,_that.cruceDeDia,_that.precioDesde,_that.familiaDesde,_that.distintivos,_that.ultimosAsientos,_that.agotado);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itinerarioId,  String numeroVuelo,  AeropuertoRef origen,  AeropuertoRef destino,  String salida,  String llegada,  OperadorRef? operador,  int duracionMinutos,  int escalas,  bool cruceDeDia,  Monto? precioDesde,  String familiaDesde,  List<String> distintivos,  bool ultimosAsientos,  bool agotado)  $default,) {final _that = this;
switch (_that) {
case _Itinerario():
return $default(_that.itinerarioId,_that.numeroVuelo,_that.origen,_that.destino,_that.salida,_that.llegada,_that.operador,_that.duracionMinutos,_that.escalas,_that.cruceDeDia,_that.precioDesde,_that.familiaDesde,_that.distintivos,_that.ultimosAsientos,_that.agotado);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itinerarioId,  String numeroVuelo,  AeropuertoRef origen,  AeropuertoRef destino,  String salida,  String llegada,  OperadorRef? operador,  int duracionMinutos,  int escalas,  bool cruceDeDia,  Monto? precioDesde,  String familiaDesde,  List<String> distintivos,  bool ultimosAsientos,  bool agotado)?  $default,) {final _that = this;
switch (_that) {
case _Itinerario() when $default != null:
return $default(_that.itinerarioId,_that.numeroVuelo,_that.origen,_that.destino,_that.salida,_that.llegada,_that.operador,_that.duracionMinutos,_that.escalas,_that.cruceDeDia,_that.precioDesde,_that.familiaDesde,_that.distintivos,_that.ultimosAsientos,_that.agotado);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Itinerario implements Itinerario {
  const _Itinerario({required this.itinerarioId, required this.numeroVuelo, required this.origen, required this.destino, required this.salida, required this.llegada, this.operador, this.duracionMinutos = 0, this.escalas = 0, this.cruceDeDia = false, this.precioDesde, this.familiaDesde = '',  List<String> distintivos = const <String>[], this.ultimosAsientos = false, this.agotado = false}): _distintivos = distintivos;
  factory _Itinerario.fromJson(Map<String, dynamic> json) => _$ItinerarioFromJson(json);

@override final  String itinerarioId;
@override final  String numeroVuelo;
@override final  AeropuertoRef origen;
@override final  AeropuertoRef destino;
@override final  String salida;
@override final  String llegada;
@override final  OperadorRef? operador;
@override@JsonKey() final  int duracionMinutos;
@override@JsonKey() final  int escalas;
@override@JsonKey() final  bool cruceDeDia;
@override final  Monto? precioDesde;
@override@JsonKey() final  String familiaDesde;
 final  List<String> _distintivos;
@override@JsonKey() List<String> get distintivos {
  if (_distintivos is EqualUnmodifiableListView) return _distintivos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_distintivos);
}

@override@JsonKey() final  bool ultimosAsientos;
@override@JsonKey() final  bool agotado;

/// Create a copy of Itinerario
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItinerarioCopyWith<_Itinerario> get copyWith => __$ItinerarioCopyWithImpl<_Itinerario>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItinerarioToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Itinerario&&(identical(other.itinerarioId, itinerarioId) || other.itinerarioId == itinerarioId)&&(identical(other.numeroVuelo, numeroVuelo) || other.numeroVuelo == numeroVuelo)&&(identical(other.origen, origen) || other.origen == origen)&&(identical(other.destino, destino) || other.destino == destino)&&(identical(other.salida, salida) || other.salida == salida)&&(identical(other.llegada, llegada) || other.llegada == llegada)&&(identical(other.operador, operador) || other.operador == operador)&&(identical(other.duracionMinutos, duracionMinutos) || other.duracionMinutos == duracionMinutos)&&(identical(other.escalas, escalas) || other.escalas == escalas)&&(identical(other.cruceDeDia, cruceDeDia) || other.cruceDeDia == cruceDeDia)&&(identical(other.precioDesde, precioDesde) || other.precioDesde == precioDesde)&&(identical(other.familiaDesde, familiaDesde) || other.familiaDesde == familiaDesde)&&const DeepCollectionEquality().equals(other.distintivos, _distintivos)&&(identical(other.ultimosAsientos, ultimosAsientos) || other.ultimosAsientos == ultimosAsientos)&&(identical(other.agotado, agotado) || other.agotado == agotado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,itinerarioId,numeroVuelo,origen,destino,salida,llegada,operador,duracionMinutos,escalas,cruceDeDia,precioDesde,familiaDesde,const DeepCollectionEquality().hash(_distintivos),ultimosAsientos,agotado);
}

@override
String toString() {
    return 'Itinerario(itinerarioId: $itinerarioId, numeroVuelo: $numeroVuelo, origen: $origen, destino: $destino, salida: $salida, llegada: $llegada, operador: $operador, duracionMinutos: $duracionMinutos, escalas: $escalas, cruceDeDia: $cruceDeDia, precioDesde: $precioDesde, familiaDesde: $familiaDesde, distintivos: $distintivos, ultimosAsientos: $ultimosAsientos, agotado: $agotado)';
}


}

/// @nodoc
abstract mixin class _$ItinerarioCopyWith<$Res> implements $ItinerarioCopyWith<$Res> {
  factory _$ItinerarioCopyWith(_Itinerario value, $Res Function(_Itinerario) _then) = __$ItinerarioCopyWithImpl;
@override @useResult
$Res call({
 String itinerarioId, String numeroVuelo, AeropuertoRef origen, AeropuertoRef destino, String salida, String llegada, OperadorRef? operador, int duracionMinutos, int escalas, bool cruceDeDia, Monto? precioDesde, String familiaDesde, List<String> distintivos, bool ultimosAsientos, bool agotado
});


@override $AeropuertoRefCopyWith<$Res> get origen;@override $AeropuertoRefCopyWith<$Res> get destino;@override $OperadorRefCopyWith<$Res>? get operador;@override $MontoCopyWith<$Res>? get precioDesde;

}
/// @nodoc
class __$ItinerarioCopyWithImpl<$Res>
    implements _$ItinerarioCopyWith<$Res> {
  __$ItinerarioCopyWithImpl(this._self, this._then);

  final _Itinerario _self;
  final $Res Function(_Itinerario) _then;

/// Create a copy of Itinerario
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itinerarioId = null,Object? numeroVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,Object? llegada = null,Object? operador = freezed,Object? duracionMinutos = null,Object? escalas = null,Object? cruceDeDia = null,Object? precioDesde = freezed,Object? familiaDesde = null,Object? distintivos = null,Object? ultimosAsientos = null,Object? agotado = null,}) {
  return _then(_Itinerario(
itinerarioId: null == itinerarioId ? _self.itinerarioId : itinerarioId // ignore: cast_nullable_to_non_nullable
as String,numeroVuelo: null == numeroVuelo ? _self.numeroVuelo : numeroVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as AeropuertoRef,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as AeropuertoRef,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,llegada: null == llegada ? _self.llegada : llegada // ignore: cast_nullable_to_non_nullable
as String,operador: freezed == operador ? _self.operador : operador // ignore: cast_nullable_to_non_nullable
as OperadorRef?,duracionMinutos: null == duracionMinutos ? _self.duracionMinutos : duracionMinutos // ignore: cast_nullable_to_non_nullable
as int,escalas: null == escalas ? _self.escalas : escalas // ignore: cast_nullable_to_non_nullable
as int,cruceDeDia: null == cruceDeDia ? _self.cruceDeDia : cruceDeDia // ignore: cast_nullable_to_non_nullable
as bool,precioDesde: freezed == precioDesde ? _self.precioDesde : precioDesde // ignore: cast_nullable_to_non_nullable
as Monto?,familiaDesde: null == familiaDesde ? _self.familiaDesde : familiaDesde // ignore: cast_nullable_to_non_nullable
as String,distintivos: null == distintivos ? _self._distintivos : distintivos // ignore: cast_nullable_to_non_nullable
as List<String>,ultimosAsientos: null == ultimosAsientos ? _self.ultimosAsientos : ultimosAsientos // ignore: cast_nullable_to_non_nullable
as bool,agotado: null == agotado ? _self.agotado : agotado // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Itinerario
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AeropuertoRefCopyWith<$Res> get origen {
  
  return $AeropuertoRefCopyWith<$Res>(_self.origen, (value) {
    return _then(_self.copyWith(origen: value));
  });
}/// Create a copy of Itinerario
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AeropuertoRefCopyWith<$Res> get destino {
  
  return $AeropuertoRefCopyWith<$Res>(_self.destino, (value) {
    return _then(_self.copyWith(destino: value));
  });
}/// Create a copy of Itinerario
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
}/// Create a copy of Itinerario
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res>? get precioDesde {
    if (_self.precioDesde == null) {
    return null;
  }

  return $MontoCopyWith<$Res>(_self.precioDesde!, (value) {
    return _then(_self.copyWith(precioDesde: value));
  });
}
}


/// @nodoc
mixin _$FechaAlternativa {

 String get fecha; Monto get precioDesde;
/// Create a copy of FechaAlternativa
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FechaAlternativaCopyWith<FechaAlternativa> get copyWith => _$FechaAlternativaCopyWithImpl<FechaAlternativa>(this as FechaAlternativa, _$identity);

  /// Serializes this FechaAlternativa to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FechaAlternativa;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FechaAlternativa&&(identical(other.fecha, _this.fecha) || other.fecha == _this.fecha)&&(identical(other.precioDesde, _this.precioDesde) || other.precioDesde == _this.precioDesde));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FechaAlternativa;
  return Object.hash(runtimeType,_this.fecha,_this.precioDesde);
}

@override
String toString() {
  final _this = this as FechaAlternativa;
  return 'FechaAlternativa(fecha: ${_this.fecha}, precioDesde: ${_this.precioDesde})';
}


}

/// @nodoc
abstract mixin class $FechaAlternativaCopyWith<$Res>  {
  factory $FechaAlternativaCopyWith(FechaAlternativa value, $Res Function(FechaAlternativa) _then) = _$FechaAlternativaCopyWithImpl;
@useResult
$Res call({
 String fecha, Monto precioDesde
});


$MontoCopyWith<$Res> get precioDesde;

}
/// @nodoc
class _$FechaAlternativaCopyWithImpl<$Res>
    implements $FechaAlternativaCopyWith<$Res> {
  _$FechaAlternativaCopyWithImpl(this._self, this._then);

  final FechaAlternativa _self;
  final $Res Function(FechaAlternativa) _then;

/// Create a copy of FechaAlternativa
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fecha = null,Object? precioDesde = null,}) {
  return _then(FechaAlternativa(
fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,precioDesde: null == precioDesde ? _self.precioDesde : precioDesde // ignore: cast_nullable_to_non_nullable
as Monto,
  ));
}
/// Create a copy of FechaAlternativa
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get precioDesde {
  
  return $MontoCopyWith<$Res>(_self.precioDesde, (value) {
    return _then(_self.copyWith(precioDesde: value));
  });
}
}


/// Adds pattern-matching-related methods to [FechaAlternativa].
extension FechaAlternativaPatterns on FechaAlternativa {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FechaAlternativa value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FechaAlternativa() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FechaAlternativa value)  $default,){
final _that = this;
switch (_that) {
case _FechaAlternativa():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FechaAlternativa value)?  $default,){
final _that = this;
switch (_that) {
case _FechaAlternativa() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fecha,  Monto precioDesde)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FechaAlternativa() when $default != null:
return $default(_that.fecha,_that.precioDesde);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fecha,  Monto precioDesde)  $default,) {final _that = this;
switch (_that) {
case _FechaAlternativa():
return $default(_that.fecha,_that.precioDesde);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fecha,  Monto precioDesde)?  $default,) {final _that = this;
switch (_that) {
case _FechaAlternativa() when $default != null:
return $default(_that.fecha,_that.precioDesde);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FechaAlternativa implements FechaAlternativa {
  const _FechaAlternativa({required this.fecha, required this.precioDesde});
  factory _FechaAlternativa.fromJson(Map<String, dynamic> json) => _$FechaAlternativaFromJson(json);

@override final  String fecha;
@override final  Monto precioDesde;

/// Create a copy of FechaAlternativa
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FechaAlternativaCopyWith<_FechaAlternativa> get copyWith => __$FechaAlternativaCopyWithImpl<_FechaAlternativa>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FechaAlternativaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FechaAlternativa&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.precioDesde, precioDesde) || other.precioDesde == precioDesde));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fecha,precioDesde);
}

@override
String toString() {
    return 'FechaAlternativa(fecha: $fecha, precioDesde: $precioDesde)';
}


}

/// @nodoc
abstract mixin class _$FechaAlternativaCopyWith<$Res> implements $FechaAlternativaCopyWith<$Res> {
  factory _$FechaAlternativaCopyWith(_FechaAlternativa value, $Res Function(_FechaAlternativa) _then) = __$FechaAlternativaCopyWithImpl;
@override @useResult
$Res call({
 String fecha, Monto precioDesde
});


@override $MontoCopyWith<$Res> get precioDesde;

}
/// @nodoc
class __$FechaAlternativaCopyWithImpl<$Res>
    implements _$FechaAlternativaCopyWith<$Res> {
  __$FechaAlternativaCopyWithImpl(this._self, this._then);

  final _FechaAlternativa _self;
  final $Res Function(_FechaAlternativa) _then;

/// Create a copy of FechaAlternativa
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fecha = null,Object? precioDesde = null,}) {
  return _then(_FechaAlternativa(
fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,precioDesde: null == precioDesde ? _self.precioDesde : precioDesde // ignore: cast_nullable_to_non_nullable
as Monto,
  ));
}

/// Create a copy of FechaAlternativa
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get precioDesde {
  
  return $MontoCopyWith<$Res>(_self.precioDesde, (value) {
    return _then(_self.copyWith(precioDesde: value));
  });
}
}


/// @nodoc
mixin _$TrayectoDisponible {

 String get sentido; String get fecha; String? get origen; String? get destino; List<Itinerario> get itinerarios; List<FechaAlternativa> get fechasAlternativas;
/// Create a copy of TrayectoDisponible
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrayectoDisponibleCopyWith<TrayectoDisponible> get copyWith => _$TrayectoDisponibleCopyWithImpl<TrayectoDisponible>(this as TrayectoDisponible, _$identity);

  /// Serializes this TrayectoDisponible to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TrayectoDisponible;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrayectoDisponible&&(identical(other.sentido, _this.sentido) || other.sentido == _this.sentido)&&(identical(other.fecha, _this.fecha) || other.fecha == _this.fecha)&&(identical(other.origen, _this.origen) || other.origen == _this.origen)&&(identical(other.destino, _this.destino) || other.destino == _this.destino)&&const DeepCollectionEquality().equals(other.itinerarios, _this.itinerarios)&&const DeepCollectionEquality().equals(other.fechasAlternativas, _this.fechasAlternativas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TrayectoDisponible;
  return Object.hash(runtimeType,_this.sentido,_this.fecha,_this.origen,_this.destino,const DeepCollectionEquality().hash(_this.itinerarios),const DeepCollectionEquality().hash(_this.fechasAlternativas));
}

@override
String toString() {
  final _this = this as TrayectoDisponible;
  return 'TrayectoDisponible(sentido: ${_this.sentido}, fecha: ${_this.fecha}, origen: ${_this.origen}, destino: ${_this.destino}, itinerarios: ${_this.itinerarios}, fechasAlternativas: ${_this.fechasAlternativas})';
}


}

/// @nodoc
abstract mixin class $TrayectoDisponibleCopyWith<$Res>  {
  factory $TrayectoDisponibleCopyWith(TrayectoDisponible value, $Res Function(TrayectoDisponible) _then) = _$TrayectoDisponibleCopyWithImpl;
@useResult
$Res call({
 String sentido, String fecha, String? origen, String? destino, List<Itinerario> itinerarios, List<FechaAlternativa> fechasAlternativas
});




}
/// @nodoc
class _$TrayectoDisponibleCopyWithImpl<$Res>
    implements $TrayectoDisponibleCopyWith<$Res> {
  _$TrayectoDisponibleCopyWithImpl(this._self, this._then);

  final TrayectoDisponible _self;
  final $Res Function(TrayectoDisponible) _then;

/// Create a copy of TrayectoDisponible
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sentido = null,Object? fecha = null,Object? origen = freezed,Object? destino = freezed,Object? itinerarios = null,Object? fechasAlternativas = null,}) {
  return _then(TrayectoDisponible(
sentido: null == sentido ? _self.sentido : sentido // ignore: cast_nullable_to_non_nullable
as String,fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,origen: freezed == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String?,destino: freezed == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String?,itinerarios: null == itinerarios ? _self.itinerarios : itinerarios // ignore: cast_nullable_to_non_nullable
as List<Itinerario>,fechasAlternativas: null == fechasAlternativas ? _self.fechasAlternativas : fechasAlternativas // ignore: cast_nullable_to_non_nullable
as List<FechaAlternativa>,
  ));
}

}


/// Adds pattern-matching-related methods to [TrayectoDisponible].
extension TrayectoDisponiblePatterns on TrayectoDisponible {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TrayectoDisponible value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TrayectoDisponible() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TrayectoDisponible value)  $default,){
final _that = this;
switch (_that) {
case _TrayectoDisponible():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TrayectoDisponible value)?  $default,){
final _that = this;
switch (_that) {
case _TrayectoDisponible() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sentido,  String fecha,  String? origen,  String? destino,  List<Itinerario> itinerarios,  List<FechaAlternativa> fechasAlternativas)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TrayectoDisponible() when $default != null:
return $default(_that.sentido,_that.fecha,_that.origen,_that.destino,_that.itinerarios,_that.fechasAlternativas);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sentido,  String fecha,  String? origen,  String? destino,  List<Itinerario> itinerarios,  List<FechaAlternativa> fechasAlternativas)  $default,) {final _that = this;
switch (_that) {
case _TrayectoDisponible():
return $default(_that.sentido,_that.fecha,_that.origen,_that.destino,_that.itinerarios,_that.fechasAlternativas);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sentido,  String fecha,  String? origen,  String? destino,  List<Itinerario> itinerarios,  List<FechaAlternativa> fechasAlternativas)?  $default,) {final _that = this;
switch (_that) {
case _TrayectoDisponible() when $default != null:
return $default(_that.sentido,_that.fecha,_that.origen,_that.destino,_that.itinerarios,_that.fechasAlternativas);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TrayectoDisponible implements TrayectoDisponible {
  const _TrayectoDisponible({required this.sentido, required this.fecha, this.origen, this.destino,  List<Itinerario> itinerarios = const <Itinerario>[],  List<FechaAlternativa> fechasAlternativas = const <FechaAlternativa>[]}): _itinerarios = itinerarios,_fechasAlternativas = fechasAlternativas;
  factory _TrayectoDisponible.fromJson(Map<String, dynamic> json) => _$TrayectoDisponibleFromJson(json);

@override final  String sentido;
@override final  String fecha;
@override final  String? origen;
@override final  String? destino;
 final  List<Itinerario> _itinerarios;
@override@JsonKey() List<Itinerario> get itinerarios {
  if (_itinerarios is EqualUnmodifiableListView) return _itinerarios;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_itinerarios);
}

 final  List<FechaAlternativa> _fechasAlternativas;
@override@JsonKey() List<FechaAlternativa> get fechasAlternativas {
  if (_fechasAlternativas is EqualUnmodifiableListView) return _fechasAlternativas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fechasAlternativas);
}


/// Create a copy of TrayectoDisponible
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrayectoDisponibleCopyWith<_TrayectoDisponible> get copyWith => __$TrayectoDisponibleCopyWithImpl<_TrayectoDisponible>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TrayectoDisponibleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TrayectoDisponible&&(identical(other.sentido, sentido) || other.sentido == sentido)&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.origen, origen) || other.origen == origen)&&(identical(other.destino, destino) || other.destino == destino)&&const DeepCollectionEquality().equals(other.itinerarios, _itinerarios)&&const DeepCollectionEquality().equals(other.fechasAlternativas, _fechasAlternativas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sentido,fecha,origen,destino,const DeepCollectionEquality().hash(_itinerarios),const DeepCollectionEquality().hash(_fechasAlternativas));
}

@override
String toString() {
    return 'TrayectoDisponible(sentido: $sentido, fecha: $fecha, origen: $origen, destino: $destino, itinerarios: $itinerarios, fechasAlternativas: $fechasAlternativas)';
}


}

/// @nodoc
abstract mixin class _$TrayectoDisponibleCopyWith<$Res> implements $TrayectoDisponibleCopyWith<$Res> {
  factory _$TrayectoDisponibleCopyWith(_TrayectoDisponible value, $Res Function(_TrayectoDisponible) _then) = __$TrayectoDisponibleCopyWithImpl;
@override @useResult
$Res call({
 String sentido, String fecha, String? origen, String? destino, List<Itinerario> itinerarios, List<FechaAlternativa> fechasAlternativas
});




}
/// @nodoc
class __$TrayectoDisponibleCopyWithImpl<$Res>
    implements _$TrayectoDisponibleCopyWith<$Res> {
  __$TrayectoDisponibleCopyWithImpl(this._self, this._then);

  final _TrayectoDisponible _self;
  final $Res Function(_TrayectoDisponible) _then;

/// Create a copy of TrayectoDisponible
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sentido = null,Object? fecha = null,Object? origen = freezed,Object? destino = freezed,Object? itinerarios = null,Object? fechasAlternativas = null,}) {
  return _then(_TrayectoDisponible(
sentido: null == sentido ? _self.sentido : sentido // ignore: cast_nullable_to_non_nullable
as String,fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,origen: freezed == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String?,destino: freezed == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String?,itinerarios: null == itinerarios ? _self._itinerarios : itinerarios // ignore: cast_nullable_to_non_nullable
as List<Itinerario>,fechasAlternativas: null == fechasAlternativas ? _self._fechasAlternativas : fechasAlternativas // ignore: cast_nullable_to_non_nullable
as List<FechaAlternativa>,
  ));
}


}


/// @nodoc
mixin _$DisponibilidadView {

 String get mercado; String get moneda; List<TrayectoDisponible> get trayectos; bool get sinDisponibilidad;
/// Create a copy of DisponibilidadView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DisponibilidadViewCopyWith<DisponibilidadView> get copyWith => _$DisponibilidadViewCopyWithImpl<DisponibilidadView>(this as DisponibilidadView, _$identity);

  /// Serializes this DisponibilidadView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DisponibilidadView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DisponibilidadView&&(identical(other.mercado, _this.mercado) || other.mercado == _this.mercado)&&(identical(other.moneda, _this.moneda) || other.moneda == _this.moneda)&&const DeepCollectionEquality().equals(other.trayectos, _this.trayectos)&&(identical(other.sinDisponibilidad, _this.sinDisponibilidad) || other.sinDisponibilidad == _this.sinDisponibilidad));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DisponibilidadView;
  return Object.hash(runtimeType,_this.mercado,_this.moneda,const DeepCollectionEquality().hash(_this.trayectos),_this.sinDisponibilidad);
}

@override
String toString() {
  final _this = this as DisponibilidadView;
  return 'DisponibilidadView(mercado: ${_this.mercado}, moneda: ${_this.moneda}, trayectos: ${_this.trayectos}, sinDisponibilidad: ${_this.sinDisponibilidad})';
}


}

/// @nodoc
abstract mixin class $DisponibilidadViewCopyWith<$Res>  {
  factory $DisponibilidadViewCopyWith(DisponibilidadView value, $Res Function(DisponibilidadView) _then) = _$DisponibilidadViewCopyWithImpl;
@useResult
$Res call({
 String mercado, String moneda, List<TrayectoDisponible> trayectos, bool sinDisponibilidad
});




}
/// @nodoc
class _$DisponibilidadViewCopyWithImpl<$Res>
    implements $DisponibilidadViewCopyWith<$Res> {
  _$DisponibilidadViewCopyWithImpl(this._self, this._then);

  final DisponibilidadView _self;
  final $Res Function(DisponibilidadView) _then;

/// Create a copy of DisponibilidadView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mercado = null,Object? moneda = null,Object? trayectos = null,Object? sinDisponibilidad = null,}) {
  return _then(DisponibilidadView(
mercado: null == mercado ? _self.mercado : mercado // ignore: cast_nullable_to_non_nullable
as String,moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,trayectos: null == trayectos ? _self.trayectos : trayectos // ignore: cast_nullable_to_non_nullable
as List<TrayectoDisponible>,sinDisponibilidad: null == sinDisponibilidad ? _self.sinDisponibilidad : sinDisponibilidad // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DisponibilidadView].
extension DisponibilidadViewPatterns on DisponibilidadView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DisponibilidadView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DisponibilidadView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DisponibilidadView value)  $default,){
final _that = this;
switch (_that) {
case _DisponibilidadView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DisponibilidadView value)?  $default,){
final _that = this;
switch (_that) {
case _DisponibilidadView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mercado,  String moneda,  List<TrayectoDisponible> trayectos,  bool sinDisponibilidad)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DisponibilidadView() when $default != null:
return $default(_that.mercado,_that.moneda,_that.trayectos,_that.sinDisponibilidad);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mercado,  String moneda,  List<TrayectoDisponible> trayectos,  bool sinDisponibilidad)  $default,) {final _that = this;
switch (_that) {
case _DisponibilidadView():
return $default(_that.mercado,_that.moneda,_that.trayectos,_that.sinDisponibilidad);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mercado,  String moneda,  List<TrayectoDisponible> trayectos,  bool sinDisponibilidad)?  $default,) {final _that = this;
switch (_that) {
case _DisponibilidadView() when $default != null:
return $default(_that.mercado,_that.moneda,_that.trayectos,_that.sinDisponibilidad);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DisponibilidadView implements DisponibilidadView {
  const _DisponibilidadView({this.mercado = 'ec', this.moneda = 'USD',  List<TrayectoDisponible> trayectos = const <TrayectoDisponible>[], this.sinDisponibilidad = false}): _trayectos = trayectos;
  factory _DisponibilidadView.fromJson(Map<String, dynamic> json) => _$DisponibilidadViewFromJson(json);

@override@JsonKey() final  String mercado;
@override@JsonKey() final  String moneda;
 final  List<TrayectoDisponible> _trayectos;
@override@JsonKey() List<TrayectoDisponible> get trayectos {
  if (_trayectos is EqualUnmodifiableListView) return _trayectos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_trayectos);
}

@override@JsonKey() final  bool sinDisponibilidad;

/// Create a copy of DisponibilidadView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DisponibilidadViewCopyWith<_DisponibilidadView> get copyWith => __$DisponibilidadViewCopyWithImpl<_DisponibilidadView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DisponibilidadViewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DisponibilidadView&&(identical(other.mercado, mercado) || other.mercado == mercado)&&(identical(other.moneda, moneda) || other.moneda == moneda)&&const DeepCollectionEquality().equals(other.trayectos, _trayectos)&&(identical(other.sinDisponibilidad, sinDisponibilidad) || other.sinDisponibilidad == sinDisponibilidad));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mercado,moneda,const DeepCollectionEquality().hash(_trayectos),sinDisponibilidad);
}

@override
String toString() {
    return 'DisponibilidadView(mercado: $mercado, moneda: $moneda, trayectos: $trayectos, sinDisponibilidad: $sinDisponibilidad)';
}


}

/// @nodoc
abstract mixin class _$DisponibilidadViewCopyWith<$Res> implements $DisponibilidadViewCopyWith<$Res> {
  factory _$DisponibilidadViewCopyWith(_DisponibilidadView value, $Res Function(_DisponibilidadView) _then) = __$DisponibilidadViewCopyWithImpl;
@override @useResult
$Res call({
 String mercado, String moneda, List<TrayectoDisponible> trayectos, bool sinDisponibilidad
});




}
/// @nodoc
class __$DisponibilidadViewCopyWithImpl<$Res>
    implements _$DisponibilidadViewCopyWith<$Res> {
  __$DisponibilidadViewCopyWithImpl(this._self, this._then);

  final _DisponibilidadView _self;
  final $Res Function(_DisponibilidadView) _then;

/// Create a copy of DisponibilidadView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mercado = null,Object? moneda = null,Object? trayectos = null,Object? sinDisponibilidad = null,}) {
  return _then(_DisponibilidadView(
mercado: null == mercado ? _self.mercado : mercado // ignore: cast_nullable_to_non_nullable
as String,moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,trayectos: null == trayectos ? _self._trayectos : trayectos // ignore: cast_nullable_to_non_nullable
as List<TrayectoDisponible>,sinDisponibilidad: null == sinDisponibilidad ? _self.sinDisponibilidad : sinDisponibilidad // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
