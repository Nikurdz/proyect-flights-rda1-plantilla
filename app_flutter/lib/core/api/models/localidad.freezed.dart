// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'localidad.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Localidad {

 String get iata; String get ciudad; String get nombre; String get pais; String get paisNombre; String get zonaHoraria;
/// Create a copy of Localidad
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LocalidadCopyWith<Localidad> get copyWith => _$LocalidadCopyWithImpl<Localidad>(this as Localidad, _$identity);

  /// Serializes this Localidad to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Localidad;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Localidad&&(identical(other.iata, _this.iata) || other.iata == _this.iata)&&(identical(other.ciudad, _this.ciudad) || other.ciudad == _this.ciudad)&&(identical(other.nombre, _this.nombre) || other.nombre == _this.nombre)&&(identical(other.pais, _this.pais) || other.pais == _this.pais)&&(identical(other.paisNombre, _this.paisNombre) || other.paisNombre == _this.paisNombre)&&(identical(other.zonaHoraria, _this.zonaHoraria) || other.zonaHoraria == _this.zonaHoraria));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Localidad;
  return Object.hash(runtimeType,_this.iata,_this.ciudad,_this.nombre,_this.pais,_this.paisNombre,_this.zonaHoraria);
}

@override
String toString() {
  final _this = this as Localidad;
  return 'Localidad(iata: ${_this.iata}, ciudad: ${_this.ciudad}, nombre: ${_this.nombre}, pais: ${_this.pais}, paisNombre: ${_this.paisNombre}, zonaHoraria: ${_this.zonaHoraria})';
}


}

/// @nodoc
abstract mixin class $LocalidadCopyWith<$Res>  {
  factory $LocalidadCopyWith(Localidad value, $Res Function(Localidad) _then) = _$LocalidadCopyWithImpl;
@useResult
$Res call({
 String iata, String ciudad, String nombre, String pais, String paisNombre, String zonaHoraria
});




}
/// @nodoc
class _$LocalidadCopyWithImpl<$Res>
    implements $LocalidadCopyWith<$Res> {
  _$LocalidadCopyWithImpl(this._self, this._then);

  final Localidad _self;
  final $Res Function(Localidad) _then;

/// Create a copy of Localidad
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? iata = null,Object? ciudad = null,Object? nombre = null,Object? pais = null,Object? paisNombre = null,Object? zonaHoraria = null,}) {
  return _then(Localidad(
iata: null == iata ? _self.iata : iata // ignore: cast_nullable_to_non_nullable
as String,ciudad: null == ciudad ? _self.ciudad : ciudad // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,pais: null == pais ? _self.pais : pais // ignore: cast_nullable_to_non_nullable
as String,paisNombre: null == paisNombre ? _self.paisNombre : paisNombre // ignore: cast_nullable_to_non_nullable
as String,zonaHoraria: null == zonaHoraria ? _self.zonaHoraria : zonaHoraria // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Localidad].
extension LocalidadPatterns on Localidad {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Localidad value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Localidad() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Localidad value)  $default,){
final _that = this;
switch (_that) {
case _Localidad():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Localidad value)?  $default,){
final _that = this;
switch (_that) {
case _Localidad() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String iata,  String ciudad,  String nombre,  String pais,  String paisNombre,  String zonaHoraria)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Localidad() when $default != null:
return $default(_that.iata,_that.ciudad,_that.nombre,_that.pais,_that.paisNombre,_that.zonaHoraria);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String iata,  String ciudad,  String nombre,  String pais,  String paisNombre,  String zonaHoraria)  $default,) {final _that = this;
switch (_that) {
case _Localidad():
return $default(_that.iata,_that.ciudad,_that.nombre,_that.pais,_that.paisNombre,_that.zonaHoraria);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String iata,  String ciudad,  String nombre,  String pais,  String paisNombre,  String zonaHoraria)?  $default,) {final _that = this;
switch (_that) {
case _Localidad() when $default != null:
return $default(_that.iata,_that.ciudad,_that.nombre,_that.pais,_that.paisNombre,_that.zonaHoraria);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Localidad implements Localidad {
  const _Localidad({required this.iata, required this.ciudad, required this.nombre, required this.pais, required this.paisNombre, required this.zonaHoraria});
  factory _Localidad.fromJson(Map<String, dynamic> json) => _$LocalidadFromJson(json);

@override final  String iata;
@override final  String ciudad;
@override final  String nombre;
@override final  String pais;
@override final  String paisNombre;
@override final  String zonaHoraria;

/// Create a copy of Localidad
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LocalidadCopyWith<_Localidad> get copyWith => __$LocalidadCopyWithImpl<_Localidad>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LocalidadToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Localidad&&(identical(other.iata, iata) || other.iata == iata)&&(identical(other.ciudad, ciudad) || other.ciudad == ciudad)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.pais, pais) || other.pais == pais)&&(identical(other.paisNombre, paisNombre) || other.paisNombre == paisNombre)&&(identical(other.zonaHoraria, zonaHoraria) || other.zonaHoraria == zonaHoraria));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,iata,ciudad,nombre,pais,paisNombre,zonaHoraria);
}

@override
String toString() {
    return 'Localidad(iata: $iata, ciudad: $ciudad, nombre: $nombre, pais: $pais, paisNombre: $paisNombre, zonaHoraria: $zonaHoraria)';
}


}

/// @nodoc
abstract mixin class _$LocalidadCopyWith<$Res> implements $LocalidadCopyWith<$Res> {
  factory _$LocalidadCopyWith(_Localidad value, $Res Function(_Localidad) _then) = __$LocalidadCopyWithImpl;
@override @useResult
$Res call({
 String iata, String ciudad, String nombre, String pais, String paisNombre, String zonaHoraria
});




}
/// @nodoc
class __$LocalidadCopyWithImpl<$Res>
    implements _$LocalidadCopyWith<$Res> {
  __$LocalidadCopyWithImpl(this._self, this._then);

  final _Localidad _self;
  final $Res Function(_Localidad) _then;

/// Create a copy of Localidad
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? iata = null,Object? ciudad = null,Object? nombre = null,Object? pais = null,Object? paisNombre = null,Object? zonaHoraria = null,}) {
  return _then(_Localidad(
iata: null == iata ? _self.iata : iata // ignore: cast_nullable_to_non_nullable
as String,ciudad: null == ciudad ? _self.ciudad : ciudad // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,pais: null == pais ? _self.pais : pais // ignore: cast_nullable_to_non_nullable
as String,paisNombre: null == paisNombre ? _self.paisNombre : paisNombre // ignore: cast_nullable_to_non_nullable
as String,zonaHoraria: null == zonaHoraria ? _self.zonaHoraria : zonaHoraria // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
