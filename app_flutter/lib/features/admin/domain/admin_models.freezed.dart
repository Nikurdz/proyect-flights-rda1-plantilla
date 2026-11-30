// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PagoAdmin {

 String get marca; String? get ultimos4; int get cuotas;
/// Create a copy of PagoAdmin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PagoAdminCopyWith<PagoAdmin> get copyWith => _$PagoAdminCopyWithImpl<PagoAdmin>(this as PagoAdmin, _$identity);

  /// Serializes this PagoAdmin to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PagoAdmin;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PagoAdmin&&(identical(other.marca, _this.marca) || other.marca == _this.marca)&&(identical(other.ultimos4, _this.ultimos4) || other.ultimos4 == _this.ultimos4)&&(identical(other.cuotas, _this.cuotas) || other.cuotas == _this.cuotas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PagoAdmin;
  return Object.hash(runtimeType,_this.marca,_this.ultimos4,_this.cuotas);
}

@override
String toString() {
  final _this = this as PagoAdmin;
  return 'PagoAdmin(marca: ${_this.marca}, ultimos4: ${_this.ultimos4}, cuotas: ${_this.cuotas})';
}


}

/// @nodoc
abstract mixin class $PagoAdminCopyWith<$Res>  {
  factory $PagoAdminCopyWith(PagoAdmin value, $Res Function(PagoAdmin) _then) = _$PagoAdminCopyWithImpl;
@useResult
$Res call({
 String marca, String? ultimos4, int cuotas
});




}
/// @nodoc
class _$PagoAdminCopyWithImpl<$Res>
    implements $PagoAdminCopyWith<$Res> {
  _$PagoAdminCopyWithImpl(this._self, this._then);

  final PagoAdmin _self;
  final $Res Function(PagoAdmin) _then;

/// Create a copy of PagoAdmin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? marca = null,Object? ultimos4 = freezed,Object? cuotas = null,}) {
  return _then(PagoAdmin(
marca: null == marca ? _self.marca : marca // ignore: cast_nullable_to_non_nullable
as String,ultimos4: freezed == ultimos4 ? _self.ultimos4 : ultimos4 // ignore: cast_nullable_to_non_nullable
as String?,cuotas: null == cuotas ? _self.cuotas : cuotas // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PagoAdmin].
extension PagoAdminPatterns on PagoAdmin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PagoAdmin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PagoAdmin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PagoAdmin value)  $default,){
final _that = this;
switch (_that) {
case _PagoAdmin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PagoAdmin value)?  $default,){
final _that = this;
switch (_that) {
case _PagoAdmin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String marca,  String? ultimos4,  int cuotas)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PagoAdmin() when $default != null:
return $default(_that.marca,_that.ultimos4,_that.cuotas);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String marca,  String? ultimos4,  int cuotas)  $default,) {final _that = this;
switch (_that) {
case _PagoAdmin():
return $default(_that.marca,_that.ultimos4,_that.cuotas);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String marca,  String? ultimos4,  int cuotas)?  $default,) {final _that = this;
switch (_that) {
case _PagoAdmin() when $default != null:
return $default(_that.marca,_that.ultimos4,_that.cuotas);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PagoAdmin implements PagoAdmin {
  const _PagoAdmin({this.marca = '', this.ultimos4, this.cuotas = 1});
  factory _PagoAdmin.fromJson(Map<String, dynamic> json) => _$PagoAdminFromJson(json);

@override@JsonKey() final  String marca;
@override final  String? ultimos4;
@override@JsonKey() final  int cuotas;

/// Create a copy of PagoAdmin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PagoAdminCopyWith<_PagoAdmin> get copyWith => __$PagoAdminCopyWithImpl<_PagoAdmin>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PagoAdminToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PagoAdmin&&(identical(other.marca, marca) || other.marca == marca)&&(identical(other.ultimos4, ultimos4) || other.ultimos4 == ultimos4)&&(identical(other.cuotas, cuotas) || other.cuotas == cuotas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,marca,ultimos4,cuotas);
}

@override
String toString() {
    return 'PagoAdmin(marca: $marca, ultimos4: $ultimos4, cuotas: $cuotas)';
}


}

/// @nodoc
abstract mixin class _$PagoAdminCopyWith<$Res> implements $PagoAdminCopyWith<$Res> {
  factory _$PagoAdminCopyWith(_PagoAdmin value, $Res Function(_PagoAdmin) _then) = __$PagoAdminCopyWithImpl;
@override @useResult
$Res call({
 String marca, String? ultimos4, int cuotas
});




}
/// @nodoc
class __$PagoAdminCopyWithImpl<$Res>
    implements _$PagoAdminCopyWith<$Res> {
  __$PagoAdminCopyWithImpl(this._self, this._then);

  final _PagoAdmin _self;
  final $Res Function(_PagoAdmin) _then;

/// Create a copy of PagoAdmin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? marca = null,Object? ultimos4 = freezed,Object? cuotas = null,}) {
  return _then(_PagoAdmin(
marca: null == marca ? _self.marca : marca // ignore: cast_nullable_to_non_nullable
as String,ultimos4: freezed == ultimos4 ? _self.ultimos4 : ultimos4 // ignore: cast_nullable_to_non_nullable
as String?,cuotas: null == cuotas ? _self.cuotas : cuotas // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$HistorialOrden {

 String get estado; String get en; String? get motivo;
/// Create a copy of HistorialOrden
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistorialOrdenCopyWith<HistorialOrden> get copyWith => _$HistorialOrdenCopyWithImpl<HistorialOrden>(this as HistorialOrden, _$identity);

  /// Serializes this HistorialOrden to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HistorialOrden;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistorialOrden&&(identical(other.estado, _this.estado) || other.estado == _this.estado)&&(identical(other.en, _this.en) || other.en == _this.en)&&(identical(other.motivo, _this.motivo) || other.motivo == _this.motivo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HistorialOrden;
  return Object.hash(runtimeType,_this.estado,_this.en,_this.motivo);
}

@override
String toString() {
  final _this = this as HistorialOrden;
  return 'HistorialOrden(estado: ${_this.estado}, en: ${_this.en}, motivo: ${_this.motivo})';
}


}

/// @nodoc
abstract mixin class $HistorialOrdenCopyWith<$Res>  {
  factory $HistorialOrdenCopyWith(HistorialOrden value, $Res Function(HistorialOrden) _then) = _$HistorialOrdenCopyWithImpl;
@useResult
$Res call({
 String estado, String en, String? motivo
});




}
/// @nodoc
class _$HistorialOrdenCopyWithImpl<$Res>
    implements $HistorialOrdenCopyWith<$Res> {
  _$HistorialOrdenCopyWithImpl(this._self, this._then);

  final HistorialOrden _self;
  final $Res Function(HistorialOrden) _then;

/// Create a copy of HistorialOrden
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? estado = null,Object? en = null,Object? motivo = freezed,}) {
  return _then(HistorialOrden(
estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,motivo: freezed == motivo ? _self.motivo : motivo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HistorialOrden].
extension HistorialOrdenPatterns on HistorialOrden {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistorialOrden value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistorialOrden() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistorialOrden value)  $default,){
final _that = this;
switch (_that) {
case _HistorialOrden():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistorialOrden value)?  $default,){
final _that = this;
switch (_that) {
case _HistorialOrden() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String estado,  String en,  String? motivo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistorialOrden() when $default != null:
return $default(_that.estado,_that.en,_that.motivo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String estado,  String en,  String? motivo)  $default,) {final _that = this;
switch (_that) {
case _HistorialOrden():
return $default(_that.estado,_that.en,_that.motivo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String estado,  String en,  String? motivo)?  $default,) {final _that = this;
switch (_that) {
case _HistorialOrden() when $default != null:
return $default(_that.estado,_that.en,_that.motivo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HistorialOrden implements HistorialOrden {
  const _HistorialOrden({required this.estado, required this.en, this.motivo});
  factory _HistorialOrden.fromJson(Map<String, dynamic> json) => _$HistorialOrdenFromJson(json);

@override final  String estado;
@override final  String en;
@override final  String? motivo;

/// Create a copy of HistorialOrden
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistorialOrdenCopyWith<_HistorialOrden> get copyWith => __$HistorialOrdenCopyWithImpl<_HistorialOrden>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HistorialOrdenToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistorialOrden&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.en, en) || other.en == en)&&(identical(other.motivo, motivo) || other.motivo == motivo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,estado,en,motivo);
}

@override
String toString() {
    return 'HistorialOrden(estado: $estado, en: $en, motivo: $motivo)';
}


}

/// @nodoc
abstract mixin class _$HistorialOrdenCopyWith<$Res> implements $HistorialOrdenCopyWith<$Res> {
  factory _$HistorialOrdenCopyWith(_HistorialOrden value, $Res Function(_HistorialOrden) _then) = __$HistorialOrdenCopyWithImpl;
@override @useResult
$Res call({
 String estado, String en, String? motivo
});




}
/// @nodoc
class __$HistorialOrdenCopyWithImpl<$Res>
    implements _$HistorialOrdenCopyWith<$Res> {
  __$HistorialOrdenCopyWithImpl(this._self, this._then);

  final _HistorialOrden _self;
  final $Res Function(_HistorialOrden) _then;

/// Create a copy of HistorialOrden
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? estado = null,Object? en = null,Object? motivo = freezed,}) {
  return _then(_HistorialOrden(
estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,motivo: freezed == motivo ? _self.motivo : motivo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AdminVuelo {

 String get vueloId; String get codigoVuelo; String get origen; String get destino; String get salida; String get aerolinea; String get llegada; int get duracionMinutos; double get precioBaseUsd; int get asientosDisponibles; int get capacidadTotal; int get asientosReservados; String? get estado; String? get puertaSalida; String? get salidaEstimada; int? get retrasoMinutos;
/// Create a copy of AdminVuelo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminVueloCopyWith<AdminVuelo> get copyWith => _$AdminVueloCopyWithImpl<AdminVuelo>(this as AdminVuelo, _$identity);

  /// Serializes this AdminVuelo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminVuelo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminVuelo&&(identical(other.vueloId, _this.vueloId) || other.vueloId == _this.vueloId)&&(identical(other.codigoVuelo, _this.codigoVuelo) || other.codigoVuelo == _this.codigoVuelo)&&(identical(other.origen, _this.origen) || other.origen == _this.origen)&&(identical(other.destino, _this.destino) || other.destino == _this.destino)&&(identical(other.salida, _this.salida) || other.salida == _this.salida)&&(identical(other.aerolinea, _this.aerolinea) || other.aerolinea == _this.aerolinea)&&(identical(other.llegada, _this.llegada) || other.llegada == _this.llegada)&&(identical(other.duracionMinutos, _this.duracionMinutos) || other.duracionMinutos == _this.duracionMinutos)&&(identical(other.precioBaseUsd, _this.precioBaseUsd) || other.precioBaseUsd == _this.precioBaseUsd)&&(identical(other.asientosDisponibles, _this.asientosDisponibles) || other.asientosDisponibles == _this.asientosDisponibles)&&(identical(other.capacidadTotal, _this.capacidadTotal) || other.capacidadTotal == _this.capacidadTotal)&&(identical(other.asientosReservados, _this.asientosReservados) || other.asientosReservados == _this.asientosReservados)&&(identical(other.estado, _this.estado) || other.estado == _this.estado)&&(identical(other.puertaSalida, _this.puertaSalida) || other.puertaSalida == _this.puertaSalida)&&(identical(other.salidaEstimada, _this.salidaEstimada) || other.salidaEstimada == _this.salidaEstimada)&&(identical(other.retrasoMinutos, _this.retrasoMinutos) || other.retrasoMinutos == _this.retrasoMinutos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminVuelo;
  return Object.hash(runtimeType,_this.vueloId,_this.codigoVuelo,_this.origen,_this.destino,_this.salida,_this.aerolinea,_this.llegada,_this.duracionMinutos,_this.precioBaseUsd,_this.asientosDisponibles,_this.capacidadTotal,_this.asientosReservados,_this.estado,_this.puertaSalida,_this.salidaEstimada,_this.retrasoMinutos);
}

@override
String toString() {
  final _this = this as AdminVuelo;
  return 'AdminVuelo(vueloId: ${_this.vueloId}, codigoVuelo: ${_this.codigoVuelo}, origen: ${_this.origen}, destino: ${_this.destino}, salida: ${_this.salida}, aerolinea: ${_this.aerolinea}, llegada: ${_this.llegada}, duracionMinutos: ${_this.duracionMinutos}, precioBaseUsd: ${_this.precioBaseUsd}, asientosDisponibles: ${_this.asientosDisponibles}, capacidadTotal: ${_this.capacidadTotal}, asientosReservados: ${_this.asientosReservados}, estado: ${_this.estado}, puertaSalida: ${_this.puertaSalida}, salidaEstimada: ${_this.salidaEstimada}, retrasoMinutos: ${_this.retrasoMinutos})';
}


}

/// @nodoc
abstract mixin class $AdminVueloCopyWith<$Res>  {
  factory $AdminVueloCopyWith(AdminVuelo value, $Res Function(AdminVuelo) _then) = _$AdminVueloCopyWithImpl;
@useResult
$Res call({
 String vueloId, String codigoVuelo, String origen, String destino, String salida, String aerolinea, String llegada, int duracionMinutos, double precioBaseUsd, int asientosDisponibles, int capacidadTotal, int asientosReservados, String? estado, String? puertaSalida, String? salidaEstimada, int? retrasoMinutos
});




}
/// @nodoc
class _$AdminVueloCopyWithImpl<$Res>
    implements $AdminVueloCopyWith<$Res> {
  _$AdminVueloCopyWithImpl(this._self, this._then);

  final AdminVuelo _self;
  final $Res Function(AdminVuelo) _then;

/// Create a copy of AdminVuelo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vueloId = null,Object? codigoVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,Object? aerolinea = null,Object? llegada = null,Object? duracionMinutos = null,Object? precioBaseUsd = null,Object? asientosDisponibles = null,Object? capacidadTotal = null,Object? asientosReservados = null,Object? estado = freezed,Object? puertaSalida = freezed,Object? salidaEstimada = freezed,Object? retrasoMinutos = freezed,}) {
  return _then(AdminVuelo(
vueloId: null == vueloId ? _self.vueloId : vueloId // ignore: cast_nullable_to_non_nullable
as String,codigoVuelo: null == codigoVuelo ? _self.codigoVuelo : codigoVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,aerolinea: null == aerolinea ? _self.aerolinea : aerolinea // ignore: cast_nullable_to_non_nullable
as String,llegada: null == llegada ? _self.llegada : llegada // ignore: cast_nullable_to_non_nullable
as String,duracionMinutos: null == duracionMinutos ? _self.duracionMinutos : duracionMinutos // ignore: cast_nullable_to_non_nullable
as int,precioBaseUsd: null == precioBaseUsd ? _self.precioBaseUsd : precioBaseUsd // ignore: cast_nullable_to_non_nullable
as double,asientosDisponibles: null == asientosDisponibles ? _self.asientosDisponibles : asientosDisponibles // ignore: cast_nullable_to_non_nullable
as int,capacidadTotal: null == capacidadTotal ? _self.capacidadTotal : capacidadTotal // ignore: cast_nullable_to_non_nullable
as int,asientosReservados: null == asientosReservados ? _self.asientosReservados : asientosReservados // ignore: cast_nullable_to_non_nullable
as int,estado: freezed == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String?,puertaSalida: freezed == puertaSalida ? _self.puertaSalida : puertaSalida // ignore: cast_nullable_to_non_nullable
as String?,salidaEstimada: freezed == salidaEstimada ? _self.salidaEstimada : salidaEstimada // ignore: cast_nullable_to_non_nullable
as String?,retrasoMinutos: freezed == retrasoMinutos ? _self.retrasoMinutos : retrasoMinutos // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminVuelo].
extension AdminVueloPatterns on AdminVuelo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminVuelo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminVuelo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminVuelo value)  $default,){
final _that = this;
switch (_that) {
case _AdminVuelo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminVuelo value)?  $default,){
final _that = this;
switch (_that) {
case _AdminVuelo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String vueloId,  String codigoVuelo,  String origen,  String destino,  String salida,  String aerolinea,  String llegada,  int duracionMinutos,  double precioBaseUsd,  int asientosDisponibles,  int capacidadTotal,  int asientosReservados,  String? estado,  String? puertaSalida,  String? salidaEstimada,  int? retrasoMinutos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminVuelo() when $default != null:
return $default(_that.vueloId,_that.codigoVuelo,_that.origen,_that.destino,_that.salida,_that.aerolinea,_that.llegada,_that.duracionMinutos,_that.precioBaseUsd,_that.asientosDisponibles,_that.capacidadTotal,_that.asientosReservados,_that.estado,_that.puertaSalida,_that.salidaEstimada,_that.retrasoMinutos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String vueloId,  String codigoVuelo,  String origen,  String destino,  String salida,  String aerolinea,  String llegada,  int duracionMinutos,  double precioBaseUsd,  int asientosDisponibles,  int capacidadTotal,  int asientosReservados,  String? estado,  String? puertaSalida,  String? salidaEstimada,  int? retrasoMinutos)  $default,) {final _that = this;
switch (_that) {
case _AdminVuelo():
return $default(_that.vueloId,_that.codigoVuelo,_that.origen,_that.destino,_that.salida,_that.aerolinea,_that.llegada,_that.duracionMinutos,_that.precioBaseUsd,_that.asientosDisponibles,_that.capacidadTotal,_that.asientosReservados,_that.estado,_that.puertaSalida,_that.salidaEstimada,_that.retrasoMinutos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String vueloId,  String codigoVuelo,  String origen,  String destino,  String salida,  String aerolinea,  String llegada,  int duracionMinutos,  double precioBaseUsd,  int asientosDisponibles,  int capacidadTotal,  int asientosReservados,  String? estado,  String? puertaSalida,  String? salidaEstimada,  int? retrasoMinutos)?  $default,) {final _that = this;
switch (_that) {
case _AdminVuelo() when $default != null:
return $default(_that.vueloId,_that.codigoVuelo,_that.origen,_that.destino,_that.salida,_that.aerolinea,_that.llegada,_that.duracionMinutos,_that.precioBaseUsd,_that.asientosDisponibles,_that.capacidadTotal,_that.asientosReservados,_that.estado,_that.puertaSalida,_that.salidaEstimada,_that.retrasoMinutos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminVuelo implements AdminVuelo {
  const _AdminVuelo({required this.vueloId, required this.codigoVuelo, required this.origen, required this.destino, required this.salida, this.aerolinea = '', this.llegada = '', this.duracionMinutos = 0, this.precioBaseUsd = 0, this.asientosDisponibles = 0, this.capacidadTotal = 0, this.asientosReservados = 0, this.estado, this.puertaSalida, this.salidaEstimada, this.retrasoMinutos});
  factory _AdminVuelo.fromJson(Map<String, dynamic> json) => _$AdminVueloFromJson(json);

@override final  String vueloId;
@override final  String codigoVuelo;
@override final  String origen;
@override final  String destino;
@override final  String salida;
@override@JsonKey() final  String aerolinea;
@override@JsonKey() final  String llegada;
@override@JsonKey() final  int duracionMinutos;
@override@JsonKey() final  double precioBaseUsd;
@override@JsonKey() final  int asientosDisponibles;
@override@JsonKey() final  int capacidadTotal;
@override@JsonKey() final  int asientosReservados;
@override final  String? estado;
@override final  String? puertaSalida;
@override final  String? salidaEstimada;
@override final  int? retrasoMinutos;

/// Create a copy of AdminVuelo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminVueloCopyWith<_AdminVuelo> get copyWith => __$AdminVueloCopyWithImpl<_AdminVuelo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminVueloToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminVuelo&&(identical(other.vueloId, vueloId) || other.vueloId == vueloId)&&(identical(other.codigoVuelo, codigoVuelo) || other.codigoVuelo == codigoVuelo)&&(identical(other.origen, origen) || other.origen == origen)&&(identical(other.destino, destino) || other.destino == destino)&&(identical(other.salida, salida) || other.salida == salida)&&(identical(other.aerolinea, aerolinea) || other.aerolinea == aerolinea)&&(identical(other.llegada, llegada) || other.llegada == llegada)&&(identical(other.duracionMinutos, duracionMinutos) || other.duracionMinutos == duracionMinutos)&&(identical(other.precioBaseUsd, precioBaseUsd) || other.precioBaseUsd == precioBaseUsd)&&(identical(other.asientosDisponibles, asientosDisponibles) || other.asientosDisponibles == asientosDisponibles)&&(identical(other.capacidadTotal, capacidadTotal) || other.capacidadTotal == capacidadTotal)&&(identical(other.asientosReservados, asientosReservados) || other.asientosReservados == asientosReservados)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.puertaSalida, puertaSalida) || other.puertaSalida == puertaSalida)&&(identical(other.salidaEstimada, salidaEstimada) || other.salidaEstimada == salidaEstimada)&&(identical(other.retrasoMinutos, retrasoMinutos) || other.retrasoMinutos == retrasoMinutos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,vueloId,codigoVuelo,origen,destino,salida,aerolinea,llegada,duracionMinutos,precioBaseUsd,asientosDisponibles,capacidadTotal,asientosReservados,estado,puertaSalida,salidaEstimada,retrasoMinutos);
}

@override
String toString() {
    return 'AdminVuelo(vueloId: $vueloId, codigoVuelo: $codigoVuelo, origen: $origen, destino: $destino, salida: $salida, aerolinea: $aerolinea, llegada: $llegada, duracionMinutos: $duracionMinutos, precioBaseUsd: $precioBaseUsd, asientosDisponibles: $asientosDisponibles, capacidadTotal: $capacidadTotal, asientosReservados: $asientosReservados, estado: $estado, puertaSalida: $puertaSalida, salidaEstimada: $salidaEstimada, retrasoMinutos: $retrasoMinutos)';
}


}

/// @nodoc
abstract mixin class _$AdminVueloCopyWith<$Res> implements $AdminVueloCopyWith<$Res> {
  factory _$AdminVueloCopyWith(_AdminVuelo value, $Res Function(_AdminVuelo) _then) = __$AdminVueloCopyWithImpl;
@override @useResult
$Res call({
 String vueloId, String codigoVuelo, String origen, String destino, String salida, String aerolinea, String llegada, int duracionMinutos, double precioBaseUsd, int asientosDisponibles, int capacidadTotal, int asientosReservados, String? estado, String? puertaSalida, String? salidaEstimada, int? retrasoMinutos
});




}
/// @nodoc
class __$AdminVueloCopyWithImpl<$Res>
    implements _$AdminVueloCopyWith<$Res> {
  __$AdminVueloCopyWithImpl(this._self, this._then);

  final _AdminVuelo _self;
  final $Res Function(_AdminVuelo) _then;

/// Create a copy of AdminVuelo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vueloId = null,Object? codigoVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,Object? aerolinea = null,Object? llegada = null,Object? duracionMinutos = null,Object? precioBaseUsd = null,Object? asientosDisponibles = null,Object? capacidadTotal = null,Object? asientosReservados = null,Object? estado = freezed,Object? puertaSalida = freezed,Object? salidaEstimada = freezed,Object? retrasoMinutos = freezed,}) {
  return _then(_AdminVuelo(
vueloId: null == vueloId ? _self.vueloId : vueloId // ignore: cast_nullable_to_non_nullable
as String,codigoVuelo: null == codigoVuelo ? _self.codigoVuelo : codigoVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,aerolinea: null == aerolinea ? _self.aerolinea : aerolinea // ignore: cast_nullable_to_non_nullable
as String,llegada: null == llegada ? _self.llegada : llegada // ignore: cast_nullable_to_non_nullable
as String,duracionMinutos: null == duracionMinutos ? _self.duracionMinutos : duracionMinutos // ignore: cast_nullable_to_non_nullable
as int,precioBaseUsd: null == precioBaseUsd ? _self.precioBaseUsd : precioBaseUsd // ignore: cast_nullable_to_non_nullable
as double,asientosDisponibles: null == asientosDisponibles ? _self.asientosDisponibles : asientosDisponibles // ignore: cast_nullable_to_non_nullable
as int,capacidadTotal: null == capacidadTotal ? _self.capacidadTotal : capacidadTotal // ignore: cast_nullable_to_non_nullable
as int,asientosReservados: null == asientosReservados ? _self.asientosReservados : asientosReservados // ignore: cast_nullable_to_non_nullable
as int,estado: freezed == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String?,puertaSalida: freezed == puertaSalida ? _self.puertaSalida : puertaSalida // ignore: cast_nullable_to_non_nullable
as String?,salidaEstimada: freezed == salidaEstimada ? _self.salidaEstimada : salidaEstimada // ignore: cast_nullable_to_non_nullable
as String?,retrasoMinutos: freezed == retrasoMinutos ? _self.retrasoMinutos : retrasoMinutos // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$AsientoReservado {

 String get asiento; String get pnr; String? get numeroOrden;
/// Create a copy of AsientoReservado
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AsientoReservadoCopyWith<AsientoReservado> get copyWith => _$AsientoReservadoCopyWithImpl<AsientoReservado>(this as AsientoReservado, _$identity);

  /// Serializes this AsientoReservado to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AsientoReservado;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AsientoReservado&&(identical(other.asiento, _this.asiento) || other.asiento == _this.asiento)&&(identical(other.pnr, _this.pnr) || other.pnr == _this.pnr)&&(identical(other.numeroOrden, _this.numeroOrden) || other.numeroOrden == _this.numeroOrden));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AsientoReservado;
  return Object.hash(runtimeType,_this.asiento,_this.pnr,_this.numeroOrden);
}

@override
String toString() {
  final _this = this as AsientoReservado;
  return 'AsientoReservado(asiento: ${_this.asiento}, pnr: ${_this.pnr}, numeroOrden: ${_this.numeroOrden})';
}


}

/// @nodoc
abstract mixin class $AsientoReservadoCopyWith<$Res>  {
  factory $AsientoReservadoCopyWith(AsientoReservado value, $Res Function(AsientoReservado) _then) = _$AsientoReservadoCopyWithImpl;
@useResult
$Res call({
 String asiento, String pnr, String? numeroOrden
});




}
/// @nodoc
class _$AsientoReservadoCopyWithImpl<$Res>
    implements $AsientoReservadoCopyWith<$Res> {
  _$AsientoReservadoCopyWithImpl(this._self, this._then);

  final AsientoReservado _self;
  final $Res Function(AsientoReservado) _then;

/// Create a copy of AsientoReservado
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? asiento = null,Object? pnr = null,Object? numeroOrden = freezed,}) {
  return _then(AsientoReservado(
asiento: null == asiento ? _self.asiento : asiento // ignore: cast_nullable_to_non_nullable
as String,pnr: null == pnr ? _self.pnr : pnr // ignore: cast_nullable_to_non_nullable
as String,numeroOrden: freezed == numeroOrden ? _self.numeroOrden : numeroOrden // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AsientoReservado].
extension AsientoReservadoPatterns on AsientoReservado {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AsientoReservado value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AsientoReservado() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AsientoReservado value)  $default,){
final _that = this;
switch (_that) {
case _AsientoReservado():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AsientoReservado value)?  $default,){
final _that = this;
switch (_that) {
case _AsientoReservado() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String asiento,  String pnr,  String? numeroOrden)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AsientoReservado() when $default != null:
return $default(_that.asiento,_that.pnr,_that.numeroOrden);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String asiento,  String pnr,  String? numeroOrden)  $default,) {final _that = this;
switch (_that) {
case _AsientoReservado():
return $default(_that.asiento,_that.pnr,_that.numeroOrden);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String asiento,  String pnr,  String? numeroOrden)?  $default,) {final _that = this;
switch (_that) {
case _AsientoReservado() when $default != null:
return $default(_that.asiento,_that.pnr,_that.numeroOrden);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AsientoReservado implements AsientoReservado {
  const _AsientoReservado({required this.asiento, this.pnr = '', this.numeroOrden});
  factory _AsientoReservado.fromJson(Map<String, dynamic> json) => _$AsientoReservadoFromJson(json);

@override final  String asiento;
@override@JsonKey() final  String pnr;
@override final  String? numeroOrden;

/// Create a copy of AsientoReservado
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AsientoReservadoCopyWith<_AsientoReservado> get copyWith => __$AsientoReservadoCopyWithImpl<_AsientoReservado>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AsientoReservadoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AsientoReservado&&(identical(other.asiento, asiento) || other.asiento == asiento)&&(identical(other.pnr, pnr) || other.pnr == pnr)&&(identical(other.numeroOrden, numeroOrden) || other.numeroOrden == numeroOrden));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,asiento,pnr,numeroOrden);
}

@override
String toString() {
    return 'AsientoReservado(asiento: $asiento, pnr: $pnr, numeroOrden: $numeroOrden)';
}


}

/// @nodoc
abstract mixin class _$AsientoReservadoCopyWith<$Res> implements $AsientoReservadoCopyWith<$Res> {
  factory _$AsientoReservadoCopyWith(_AsientoReservado value, $Res Function(_AsientoReservado) _then) = __$AsientoReservadoCopyWithImpl;
@override @useResult
$Res call({
 String asiento, String pnr, String? numeroOrden
});




}
/// @nodoc
class __$AsientoReservadoCopyWithImpl<$Res>
    implements _$AsientoReservadoCopyWith<$Res> {
  __$AsientoReservadoCopyWithImpl(this._self, this._then);

  final _AsientoReservado _self;
  final $Res Function(_AsientoReservado) _then;

/// Create a copy of AsientoReservado
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? asiento = null,Object? pnr = null,Object? numeroOrden = freezed,}) {
  return _then(_AsientoReservado(
asiento: null == asiento ? _self.asiento : asiento // ignore: cast_nullable_to_non_nullable
as String,pnr: null == pnr ? _self.pnr : pnr // ignore: cast_nullable_to_non_nullable
as String,numeroOrden: freezed == numeroOrden ? _self.numeroOrden : numeroOrden // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AccionVuelo {

 int get reservasAfectadas; String? get estado;
/// Create a copy of AccionVuelo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccionVueloCopyWith<AccionVuelo> get copyWith => _$AccionVueloCopyWithImpl<AccionVuelo>(this as AccionVuelo, _$identity);

  /// Serializes this AccionVuelo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AccionVuelo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccionVuelo&&(identical(other.reservasAfectadas, _this.reservasAfectadas) || other.reservasAfectadas == _this.reservasAfectadas)&&(identical(other.estado, _this.estado) || other.estado == _this.estado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AccionVuelo;
  return Object.hash(runtimeType,_this.reservasAfectadas,_this.estado);
}

@override
String toString() {
  final _this = this as AccionVuelo;
  return 'AccionVuelo(reservasAfectadas: ${_this.reservasAfectadas}, estado: ${_this.estado})';
}


}

/// @nodoc
abstract mixin class $AccionVueloCopyWith<$Res>  {
  factory $AccionVueloCopyWith(AccionVuelo value, $Res Function(AccionVuelo) _then) = _$AccionVueloCopyWithImpl;
@useResult
$Res call({
 int reservasAfectadas, String? estado
});




}
/// @nodoc
class _$AccionVueloCopyWithImpl<$Res>
    implements $AccionVueloCopyWith<$Res> {
  _$AccionVueloCopyWithImpl(this._self, this._then);

  final AccionVuelo _self;
  final $Res Function(AccionVuelo) _then;

/// Create a copy of AccionVuelo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reservasAfectadas = null,Object? estado = freezed,}) {
  return _then(AccionVuelo(
reservasAfectadas: null == reservasAfectadas ? _self.reservasAfectadas : reservasAfectadas // ignore: cast_nullable_to_non_nullable
as int,estado: freezed == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AccionVuelo].
extension AccionVueloPatterns on AccionVuelo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccionVuelo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccionVuelo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccionVuelo value)  $default,){
final _that = this;
switch (_that) {
case _AccionVuelo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccionVuelo value)?  $default,){
final _that = this;
switch (_that) {
case _AccionVuelo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int reservasAfectadas,  String? estado)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccionVuelo() when $default != null:
return $default(_that.reservasAfectadas,_that.estado);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int reservasAfectadas,  String? estado)  $default,) {final _that = this;
switch (_that) {
case _AccionVuelo():
return $default(_that.reservasAfectadas,_that.estado);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int reservasAfectadas,  String? estado)?  $default,) {final _that = this;
switch (_that) {
case _AccionVuelo() when $default != null:
return $default(_that.reservasAfectadas,_that.estado);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AccionVuelo implements AccionVuelo {
  const _AccionVuelo({this.reservasAfectadas = 0, this.estado});
  factory _AccionVuelo.fromJson(Map<String, dynamic> json) => _$AccionVueloFromJson(json);

@override@JsonKey() final  int reservasAfectadas;
@override final  String? estado;

/// Create a copy of AccionVuelo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccionVueloCopyWith<_AccionVuelo> get copyWith => __$AccionVueloCopyWithImpl<_AccionVuelo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AccionVueloToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccionVuelo&&(identical(other.reservasAfectadas, reservasAfectadas) || other.reservasAfectadas == reservasAfectadas)&&(identical(other.estado, estado) || other.estado == estado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reservasAfectadas,estado);
}

@override
String toString() {
    return 'AccionVuelo(reservasAfectadas: $reservasAfectadas, estado: $estado)';
}


}

/// @nodoc
abstract mixin class _$AccionVueloCopyWith<$Res> implements $AccionVueloCopyWith<$Res> {
  factory _$AccionVueloCopyWith(_AccionVuelo value, $Res Function(_AccionVuelo) _then) = __$AccionVueloCopyWithImpl;
@override @useResult
$Res call({
 int reservasAfectadas, String? estado
});




}
/// @nodoc
class __$AccionVueloCopyWithImpl<$Res>
    implements _$AccionVueloCopyWith<$Res> {
  __$AccionVueloCopyWithImpl(this._self, this._then);

  final _AccionVuelo _self;
  final $Res Function(_AccionVuelo) _then;

/// Create a copy of AccionVuelo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reservasAfectadas = null,Object? estado = freezed,}) {
  return _then(_AccionVuelo(
reservasAfectadas: null == reservasAfectadas ? _self.reservasAfectadas : reservasAfectadas // ignore: cast_nullable_to_non_nullable
as int,estado: freezed == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CambioEstadoVuelo {

 String get previousStatus; int get affectedBookings;
/// Create a copy of CambioEstadoVuelo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CambioEstadoVueloCopyWith<CambioEstadoVuelo> get copyWith => _$CambioEstadoVueloCopyWithImpl<CambioEstadoVuelo>(this as CambioEstadoVuelo, _$identity);

  /// Serializes this CambioEstadoVuelo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CambioEstadoVuelo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CambioEstadoVuelo&&(identical(other.previousStatus, _this.previousStatus) || other.previousStatus == _this.previousStatus)&&(identical(other.affectedBookings, _this.affectedBookings) || other.affectedBookings == _this.affectedBookings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CambioEstadoVuelo;
  return Object.hash(runtimeType,_this.previousStatus,_this.affectedBookings);
}

@override
String toString() {
  final _this = this as CambioEstadoVuelo;
  return 'CambioEstadoVuelo(previousStatus: ${_this.previousStatus}, affectedBookings: ${_this.affectedBookings})';
}


}

/// @nodoc
abstract mixin class $CambioEstadoVueloCopyWith<$Res>  {
  factory $CambioEstadoVueloCopyWith(CambioEstadoVuelo value, $Res Function(CambioEstadoVuelo) _then) = _$CambioEstadoVueloCopyWithImpl;
@useResult
$Res call({
 String previousStatus, int affectedBookings
});




}
/// @nodoc
class _$CambioEstadoVueloCopyWithImpl<$Res>
    implements $CambioEstadoVueloCopyWith<$Res> {
  _$CambioEstadoVueloCopyWithImpl(this._self, this._then);

  final CambioEstadoVuelo _self;
  final $Res Function(CambioEstadoVuelo) _then;

/// Create a copy of CambioEstadoVuelo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? previousStatus = null,Object? affectedBookings = null,}) {
  return _then(CambioEstadoVuelo(
previousStatus: null == previousStatus ? _self.previousStatus : previousStatus // ignore: cast_nullable_to_non_nullable
as String,affectedBookings: null == affectedBookings ? _self.affectedBookings : affectedBookings // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CambioEstadoVuelo].
extension CambioEstadoVueloPatterns on CambioEstadoVuelo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CambioEstadoVuelo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CambioEstadoVuelo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CambioEstadoVuelo value)  $default,){
final _that = this;
switch (_that) {
case _CambioEstadoVuelo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CambioEstadoVuelo value)?  $default,){
final _that = this;
switch (_that) {
case _CambioEstadoVuelo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String previousStatus,  int affectedBookings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CambioEstadoVuelo() when $default != null:
return $default(_that.previousStatus,_that.affectedBookings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String previousStatus,  int affectedBookings)  $default,) {final _that = this;
switch (_that) {
case _CambioEstadoVuelo():
return $default(_that.previousStatus,_that.affectedBookings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String previousStatus,  int affectedBookings)?  $default,) {final _that = this;
switch (_that) {
case _CambioEstadoVuelo() when $default != null:
return $default(_that.previousStatus,_that.affectedBookings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CambioEstadoVuelo implements CambioEstadoVuelo {
  const _CambioEstadoVuelo({this.previousStatus = '', this.affectedBookings = 0});
  factory _CambioEstadoVuelo.fromJson(Map<String, dynamic> json) => _$CambioEstadoVueloFromJson(json);

@override@JsonKey() final  String previousStatus;
@override@JsonKey() final  int affectedBookings;

/// Create a copy of CambioEstadoVuelo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CambioEstadoVueloCopyWith<_CambioEstadoVuelo> get copyWith => __$CambioEstadoVueloCopyWithImpl<_CambioEstadoVuelo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CambioEstadoVueloToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CambioEstadoVuelo&&(identical(other.previousStatus, previousStatus) || other.previousStatus == previousStatus)&&(identical(other.affectedBookings, affectedBookings) || other.affectedBookings == affectedBookings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,previousStatus,affectedBookings);
}

@override
String toString() {
    return 'CambioEstadoVuelo(previousStatus: $previousStatus, affectedBookings: $affectedBookings)';
}


}

/// @nodoc
abstract mixin class _$CambioEstadoVueloCopyWith<$Res> implements $CambioEstadoVueloCopyWith<$Res> {
  factory _$CambioEstadoVueloCopyWith(_CambioEstadoVuelo value, $Res Function(_CambioEstadoVuelo) _then) = __$CambioEstadoVueloCopyWithImpl;
@override @useResult
$Res call({
 String previousStatus, int affectedBookings
});




}
/// @nodoc
class __$CambioEstadoVueloCopyWithImpl<$Res>
    implements _$CambioEstadoVueloCopyWith<$Res> {
  __$CambioEstadoVueloCopyWithImpl(this._self, this._then);

  final _CambioEstadoVuelo _self;
  final $Res Function(_CambioEstadoVuelo) _then;

/// Create a copy of CambioEstadoVuelo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? previousStatus = null,Object? affectedBookings = null,}) {
  return _then(_CambioEstadoVuelo(
previousStatus: null == previousStatus ? _self.previousStatus : previousStatus // ignore: cast_nullable_to_non_nullable
as String,affectedBookings: null == affectedBookings ? _self.affectedBookings : affectedBookings // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$AdminAeropuerto {

 String get iata; String get ciudad; String get nombre; String get pais; String get paisNombre; String get zonaHoraria; int get vuelos;
/// Create a copy of AdminAeropuerto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminAeropuertoCopyWith<AdminAeropuerto> get copyWith => _$AdminAeropuertoCopyWithImpl<AdminAeropuerto>(this as AdminAeropuerto, _$identity);

  /// Serializes this AdminAeropuerto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminAeropuerto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminAeropuerto&&(identical(other.iata, _this.iata) || other.iata == _this.iata)&&(identical(other.ciudad, _this.ciudad) || other.ciudad == _this.ciudad)&&(identical(other.nombre, _this.nombre) || other.nombre == _this.nombre)&&(identical(other.pais, _this.pais) || other.pais == _this.pais)&&(identical(other.paisNombre, _this.paisNombre) || other.paisNombre == _this.paisNombre)&&(identical(other.zonaHoraria, _this.zonaHoraria) || other.zonaHoraria == _this.zonaHoraria)&&(identical(other.vuelos, _this.vuelos) || other.vuelos == _this.vuelos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminAeropuerto;
  return Object.hash(runtimeType,_this.iata,_this.ciudad,_this.nombre,_this.pais,_this.paisNombre,_this.zonaHoraria,_this.vuelos);
}

@override
String toString() {
  final _this = this as AdminAeropuerto;
  return 'AdminAeropuerto(iata: ${_this.iata}, ciudad: ${_this.ciudad}, nombre: ${_this.nombre}, pais: ${_this.pais}, paisNombre: ${_this.paisNombre}, zonaHoraria: ${_this.zonaHoraria}, vuelos: ${_this.vuelos})';
}


}

/// @nodoc
abstract mixin class $AdminAeropuertoCopyWith<$Res>  {
  factory $AdminAeropuertoCopyWith(AdminAeropuerto value, $Res Function(AdminAeropuerto) _then) = _$AdminAeropuertoCopyWithImpl;
@useResult
$Res call({
 String iata, String ciudad, String nombre, String pais, String paisNombre, String zonaHoraria, int vuelos
});




}
/// @nodoc
class _$AdminAeropuertoCopyWithImpl<$Res>
    implements $AdminAeropuertoCopyWith<$Res> {
  _$AdminAeropuertoCopyWithImpl(this._self, this._then);

  final AdminAeropuerto _self;
  final $Res Function(AdminAeropuerto) _then;

/// Create a copy of AdminAeropuerto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? iata = null,Object? ciudad = null,Object? nombre = null,Object? pais = null,Object? paisNombre = null,Object? zonaHoraria = null,Object? vuelos = null,}) {
  return _then(AdminAeropuerto(
iata: null == iata ? _self.iata : iata // ignore: cast_nullable_to_non_nullable
as String,ciudad: null == ciudad ? _self.ciudad : ciudad // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,pais: null == pais ? _self.pais : pais // ignore: cast_nullable_to_non_nullable
as String,paisNombre: null == paisNombre ? _self.paisNombre : paisNombre // ignore: cast_nullable_to_non_nullable
as String,zonaHoraria: null == zonaHoraria ? _self.zonaHoraria : zonaHoraria // ignore: cast_nullable_to_non_nullable
as String,vuelos: null == vuelos ? _self.vuelos : vuelos // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminAeropuerto].
extension AdminAeropuertoPatterns on AdminAeropuerto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminAeropuerto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminAeropuerto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminAeropuerto value)  $default,){
final _that = this;
switch (_that) {
case _AdminAeropuerto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminAeropuerto value)?  $default,){
final _that = this;
switch (_that) {
case _AdminAeropuerto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String iata,  String ciudad,  String nombre,  String pais,  String paisNombre,  String zonaHoraria,  int vuelos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminAeropuerto() when $default != null:
return $default(_that.iata,_that.ciudad,_that.nombre,_that.pais,_that.paisNombre,_that.zonaHoraria,_that.vuelos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String iata,  String ciudad,  String nombre,  String pais,  String paisNombre,  String zonaHoraria,  int vuelos)  $default,) {final _that = this;
switch (_that) {
case _AdminAeropuerto():
return $default(_that.iata,_that.ciudad,_that.nombre,_that.pais,_that.paisNombre,_that.zonaHoraria,_that.vuelos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String iata,  String ciudad,  String nombre,  String pais,  String paisNombre,  String zonaHoraria,  int vuelos)?  $default,) {final _that = this;
switch (_that) {
case _AdminAeropuerto() when $default != null:
return $default(_that.iata,_that.ciudad,_that.nombre,_that.pais,_that.paisNombre,_that.zonaHoraria,_that.vuelos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminAeropuerto implements AdminAeropuerto {
  const _AdminAeropuerto({required this.iata, this.ciudad = '', this.nombre = '', this.pais = '', this.paisNombre = '', this.zonaHoraria = '', this.vuelos = 0});
  factory _AdminAeropuerto.fromJson(Map<String, dynamic> json) => _$AdminAeropuertoFromJson(json);

@override final  String iata;
@override@JsonKey() final  String ciudad;
@override@JsonKey() final  String nombre;
@override@JsonKey() final  String pais;
@override@JsonKey() final  String paisNombre;
@override@JsonKey() final  String zonaHoraria;
@override@JsonKey() final  int vuelos;

/// Create a copy of AdminAeropuerto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminAeropuertoCopyWith<_AdminAeropuerto> get copyWith => __$AdminAeropuertoCopyWithImpl<_AdminAeropuerto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminAeropuertoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminAeropuerto&&(identical(other.iata, iata) || other.iata == iata)&&(identical(other.ciudad, ciudad) || other.ciudad == ciudad)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.pais, pais) || other.pais == pais)&&(identical(other.paisNombre, paisNombre) || other.paisNombre == paisNombre)&&(identical(other.zonaHoraria, zonaHoraria) || other.zonaHoraria == zonaHoraria)&&(identical(other.vuelos, vuelos) || other.vuelos == vuelos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,iata,ciudad,nombre,pais,paisNombre,zonaHoraria,vuelos);
}

@override
String toString() {
    return 'AdminAeropuerto(iata: $iata, ciudad: $ciudad, nombre: $nombre, pais: $pais, paisNombre: $paisNombre, zonaHoraria: $zonaHoraria, vuelos: $vuelos)';
}


}

/// @nodoc
abstract mixin class _$AdminAeropuertoCopyWith<$Res> implements $AdminAeropuertoCopyWith<$Res> {
  factory _$AdminAeropuertoCopyWith(_AdminAeropuerto value, $Res Function(_AdminAeropuerto) _then) = __$AdminAeropuertoCopyWithImpl;
@override @useResult
$Res call({
 String iata, String ciudad, String nombre, String pais, String paisNombre, String zonaHoraria, int vuelos
});




}
/// @nodoc
class __$AdminAeropuertoCopyWithImpl<$Res>
    implements _$AdminAeropuertoCopyWith<$Res> {
  __$AdminAeropuertoCopyWithImpl(this._self, this._then);

  final _AdminAeropuerto _self;
  final $Res Function(_AdminAeropuerto) _then;

/// Create a copy of AdminAeropuerto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? iata = null,Object? ciudad = null,Object? nombre = null,Object? pais = null,Object? paisNombre = null,Object? zonaHoraria = null,Object? vuelos = null,}) {
  return _then(_AdminAeropuerto(
iata: null == iata ? _self.iata : iata // ignore: cast_nullable_to_non_nullable
as String,ciudad: null == ciudad ? _self.ciudad : ciudad // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,pais: null == pais ? _self.pais : pais // ignore: cast_nullable_to_non_nullable
as String,paisNombre: null == paisNombre ? _self.paisNombre : paisNombre // ignore: cast_nullable_to_non_nullable
as String,zonaHoraria: null == zonaHoraria ? _self.zonaHoraria : zonaHoraria // ignore: cast_nullable_to_non_nullable
as String,vuelos: null == vuelos ? _self.vuelos : vuelos // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ReservaVuelo {

 String get vueloId; String get codigoVuelo; String get origen; String get destino; String get salida; String get estado;
/// Create a copy of ReservaVuelo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaVueloCopyWith<ReservaVuelo> get copyWith => _$ReservaVueloCopyWithImpl<ReservaVuelo>(this as ReservaVuelo, _$identity);

  /// Serializes this ReservaVuelo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReservaVuelo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservaVuelo&&(identical(other.vueloId, _this.vueloId) || other.vueloId == _this.vueloId)&&(identical(other.codigoVuelo, _this.codigoVuelo) || other.codigoVuelo == _this.codigoVuelo)&&(identical(other.origen, _this.origen) || other.origen == _this.origen)&&(identical(other.destino, _this.destino) || other.destino == _this.destino)&&(identical(other.salida, _this.salida) || other.salida == _this.salida)&&(identical(other.estado, _this.estado) || other.estado == _this.estado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReservaVuelo;
  return Object.hash(runtimeType,_this.vueloId,_this.codigoVuelo,_this.origen,_this.destino,_this.salida,_this.estado);
}

@override
String toString() {
  final _this = this as ReservaVuelo;
  return 'ReservaVuelo(vueloId: ${_this.vueloId}, codigoVuelo: ${_this.codigoVuelo}, origen: ${_this.origen}, destino: ${_this.destino}, salida: ${_this.salida}, estado: ${_this.estado})';
}


}

/// @nodoc
abstract mixin class $ReservaVueloCopyWith<$Res>  {
  factory $ReservaVueloCopyWith(ReservaVuelo value, $Res Function(ReservaVuelo) _then) = _$ReservaVueloCopyWithImpl;
@useResult
$Res call({
 String vueloId, String codigoVuelo, String origen, String destino, String salida, String estado
});




}
/// @nodoc
class _$ReservaVueloCopyWithImpl<$Res>
    implements $ReservaVueloCopyWith<$Res> {
  _$ReservaVueloCopyWithImpl(this._self, this._then);

  final ReservaVuelo _self;
  final $Res Function(ReservaVuelo) _then;

/// Create a copy of ReservaVuelo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vueloId = null,Object? codigoVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,Object? estado = null,}) {
  return _then(ReservaVuelo(
vueloId: null == vueloId ? _self.vueloId : vueloId // ignore: cast_nullable_to_non_nullable
as String,codigoVuelo: null == codigoVuelo ? _self.codigoVuelo : codigoVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReservaVuelo].
extension ReservaVueloPatterns on ReservaVuelo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservaVuelo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservaVuelo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservaVuelo value)  $default,){
final _that = this;
switch (_that) {
case _ReservaVuelo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservaVuelo value)?  $default,){
final _that = this;
switch (_that) {
case _ReservaVuelo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String vueloId,  String codigoVuelo,  String origen,  String destino,  String salida,  String estado)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservaVuelo() when $default != null:
return $default(_that.vueloId,_that.codigoVuelo,_that.origen,_that.destino,_that.salida,_that.estado);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String vueloId,  String codigoVuelo,  String origen,  String destino,  String salida,  String estado)  $default,) {final _that = this;
switch (_that) {
case _ReservaVuelo():
return $default(_that.vueloId,_that.codigoVuelo,_that.origen,_that.destino,_that.salida,_that.estado);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String vueloId,  String codigoVuelo,  String origen,  String destino,  String salida,  String estado)?  $default,) {final _that = this;
switch (_that) {
case _ReservaVuelo() when $default != null:
return $default(_that.vueloId,_that.codigoVuelo,_that.origen,_that.destino,_that.salida,_that.estado);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservaVuelo implements ReservaVuelo {
  const _ReservaVuelo({required this.vueloId, required this.codigoVuelo, required this.origen, required this.destino, required this.salida, this.estado = ''});
  factory _ReservaVuelo.fromJson(Map<String, dynamic> json) => _$ReservaVueloFromJson(json);

@override final  String vueloId;
@override final  String codigoVuelo;
@override final  String origen;
@override final  String destino;
@override final  String salida;
@override@JsonKey() final  String estado;

/// Create a copy of ReservaVuelo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaVueloCopyWith<_ReservaVuelo> get copyWith => __$ReservaVueloCopyWithImpl<_ReservaVuelo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaVueloToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservaVuelo&&(identical(other.vueloId, vueloId) || other.vueloId == vueloId)&&(identical(other.codigoVuelo, codigoVuelo) || other.codigoVuelo == codigoVuelo)&&(identical(other.origen, origen) || other.origen == origen)&&(identical(other.destino, destino) || other.destino == destino)&&(identical(other.salida, salida) || other.salida == salida)&&(identical(other.estado, estado) || other.estado == estado));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,vueloId,codigoVuelo,origen,destino,salida,estado);
}

@override
String toString() {
    return 'ReservaVuelo(vueloId: $vueloId, codigoVuelo: $codigoVuelo, origen: $origen, destino: $destino, salida: $salida, estado: $estado)';
}


}

/// @nodoc
abstract mixin class _$ReservaVueloCopyWith<$Res> implements $ReservaVueloCopyWith<$Res> {
  factory _$ReservaVueloCopyWith(_ReservaVuelo value, $Res Function(_ReservaVuelo) _then) = __$ReservaVueloCopyWithImpl;
@override @useResult
$Res call({
 String vueloId, String codigoVuelo, String origen, String destino, String salida, String estado
});




}
/// @nodoc
class __$ReservaVueloCopyWithImpl<$Res>
    implements _$ReservaVueloCopyWith<$Res> {
  __$ReservaVueloCopyWithImpl(this._self, this._then);

  final _ReservaVuelo _self;
  final $Res Function(_ReservaVuelo) _then;

/// Create a copy of ReservaVuelo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vueloId = null,Object? codigoVuelo = null,Object? origen = null,Object? destino = null,Object? salida = null,Object? estado = null,}) {
  return _then(_ReservaVuelo(
vueloId: null == vueloId ? _self.vueloId : vueloId // ignore: cast_nullable_to_non_nullable
as String,codigoVuelo: null == codigoVuelo ? _self.codigoVuelo : codigoVuelo // ignore: cast_nullable_to_non_nullable
as String,origen: null == origen ? _self.origen : origen // ignore: cast_nullable_to_non_nullable
as String,destino: null == destino ? _self.destino : destino // ignore: cast_nullable_to_non_nullable
as String,salida: null == salida ? _self.salida : salida // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReservaAsiento {

 String get vueloId; String get asiento;
/// Create a copy of ReservaAsiento
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaAsientoCopyWith<ReservaAsiento> get copyWith => _$ReservaAsientoCopyWithImpl<ReservaAsiento>(this as ReservaAsiento, _$identity);

  /// Serializes this ReservaAsiento to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReservaAsiento;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservaAsiento&&(identical(other.vueloId, _this.vueloId) || other.vueloId == _this.vueloId)&&(identical(other.asiento, _this.asiento) || other.asiento == _this.asiento));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReservaAsiento;
  return Object.hash(runtimeType,_this.vueloId,_this.asiento);
}

@override
String toString() {
  final _this = this as ReservaAsiento;
  return 'ReservaAsiento(vueloId: ${_this.vueloId}, asiento: ${_this.asiento})';
}


}

/// @nodoc
abstract mixin class $ReservaAsientoCopyWith<$Res>  {
  factory $ReservaAsientoCopyWith(ReservaAsiento value, $Res Function(ReservaAsiento) _then) = _$ReservaAsientoCopyWithImpl;
@useResult
$Res call({
 String vueloId, String asiento
});




}
/// @nodoc
class _$ReservaAsientoCopyWithImpl<$Res>
    implements $ReservaAsientoCopyWith<$Res> {
  _$ReservaAsientoCopyWithImpl(this._self, this._then);

  final ReservaAsiento _self;
  final $Res Function(ReservaAsiento) _then;

/// Create a copy of ReservaAsiento
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vueloId = null,Object? asiento = null,}) {
  return _then(ReservaAsiento(
vueloId: null == vueloId ? _self.vueloId : vueloId // ignore: cast_nullable_to_non_nullable
as String,asiento: null == asiento ? _self.asiento : asiento // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReservaAsiento].
extension ReservaAsientoPatterns on ReservaAsiento {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservaAsiento value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservaAsiento() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservaAsiento value)  $default,){
final _that = this;
switch (_that) {
case _ReservaAsiento():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservaAsiento value)?  $default,){
final _that = this;
switch (_that) {
case _ReservaAsiento() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String vueloId,  String asiento)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservaAsiento() when $default != null:
return $default(_that.vueloId,_that.asiento);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String vueloId,  String asiento)  $default,) {final _that = this;
switch (_that) {
case _ReservaAsiento():
return $default(_that.vueloId,_that.asiento);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String vueloId,  String asiento)?  $default,) {final _that = this;
switch (_that) {
case _ReservaAsiento() when $default != null:
return $default(_that.vueloId,_that.asiento);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservaAsiento implements ReservaAsiento {
  const _ReservaAsiento({required this.vueloId, required this.asiento});
  factory _ReservaAsiento.fromJson(Map<String, dynamic> json) => _$ReservaAsientoFromJson(json);

@override final  String vueloId;
@override final  String asiento;

/// Create a copy of ReservaAsiento
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaAsientoCopyWith<_ReservaAsiento> get copyWith => __$ReservaAsientoCopyWithImpl<_ReservaAsiento>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaAsientoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservaAsiento&&(identical(other.vueloId, vueloId) || other.vueloId == vueloId)&&(identical(other.asiento, asiento) || other.asiento == asiento));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,vueloId,asiento);
}

@override
String toString() {
    return 'ReservaAsiento(vueloId: $vueloId, asiento: $asiento)';
}


}

/// @nodoc
abstract mixin class _$ReservaAsientoCopyWith<$Res> implements $ReservaAsientoCopyWith<$Res> {
  factory _$ReservaAsientoCopyWith(_ReservaAsiento value, $Res Function(_ReservaAsiento) _then) = __$ReservaAsientoCopyWithImpl;
@override @useResult
$Res call({
 String vueloId, String asiento
});




}
/// @nodoc
class __$ReservaAsientoCopyWithImpl<$Res>
    implements _$ReservaAsientoCopyWith<$Res> {
  __$ReservaAsientoCopyWithImpl(this._self, this._then);

  final _ReservaAsiento _self;
  final $Res Function(_ReservaAsiento) _then;

/// Create a copy of ReservaAsiento
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vueloId = null,Object? asiento = null,}) {
  return _then(_ReservaAsiento(
vueloId: null == vueloId ? _self.vueloId : vueloId // ignore: cast_nullable_to_non_nullable
as String,asiento: null == asiento ? _self.asiento : asiento // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReservaPasajero {

 String get passengerId; String get travellerId; String get nombre; String get tipoDocumento; String get documento; List<ReservaAsiento> get asientos; bool get checkIn;
/// Create a copy of ReservaPasajero
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaPasajeroCopyWith<ReservaPasajero> get copyWith => _$ReservaPasajeroCopyWithImpl<ReservaPasajero>(this as ReservaPasajero, _$identity);

  /// Serializes this ReservaPasajero to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReservaPasajero;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservaPasajero&&(identical(other.passengerId, _this.passengerId) || other.passengerId == _this.passengerId)&&(identical(other.travellerId, _this.travellerId) || other.travellerId == _this.travellerId)&&(identical(other.nombre, _this.nombre) || other.nombre == _this.nombre)&&(identical(other.tipoDocumento, _this.tipoDocumento) || other.tipoDocumento == _this.tipoDocumento)&&(identical(other.documento, _this.documento) || other.documento == _this.documento)&&const DeepCollectionEquality().equals(other.asientos, _this.asientos)&&(identical(other.checkIn, _this.checkIn) || other.checkIn == _this.checkIn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReservaPasajero;
  return Object.hash(runtimeType,_this.passengerId,_this.travellerId,_this.nombre,_this.tipoDocumento,_this.documento,const DeepCollectionEquality().hash(_this.asientos),_this.checkIn);
}

@override
String toString() {
  final _this = this as ReservaPasajero;
  return 'ReservaPasajero(passengerId: ${_this.passengerId}, travellerId: ${_this.travellerId}, nombre: ${_this.nombre}, tipoDocumento: ${_this.tipoDocumento}, documento: ${_this.documento}, asientos: ${_this.asientos}, checkIn: ${_this.checkIn})';
}


}

/// @nodoc
abstract mixin class $ReservaPasajeroCopyWith<$Res>  {
  factory $ReservaPasajeroCopyWith(ReservaPasajero value, $Res Function(ReservaPasajero) _then) = _$ReservaPasajeroCopyWithImpl;
@useResult
$Res call({
 String passengerId, String travellerId, String nombre, String tipoDocumento, String documento, List<ReservaAsiento> asientos, bool checkIn
});




}
/// @nodoc
class _$ReservaPasajeroCopyWithImpl<$Res>
    implements $ReservaPasajeroCopyWith<$Res> {
  _$ReservaPasajeroCopyWithImpl(this._self, this._then);

  final ReservaPasajero _self;
  final $Res Function(ReservaPasajero) _then;

/// Create a copy of ReservaPasajero
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? passengerId = null,Object? travellerId = null,Object? nombre = null,Object? tipoDocumento = null,Object? documento = null,Object? asientos = null,Object? checkIn = null,}) {
  return _then(ReservaPasajero(
passengerId: null == passengerId ? _self.passengerId : passengerId // ignore: cast_nullable_to_non_nullable
as String,travellerId: null == travellerId ? _self.travellerId : travellerId // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,tipoDocumento: null == tipoDocumento ? _self.tipoDocumento : tipoDocumento // ignore: cast_nullable_to_non_nullable
as String,documento: null == documento ? _self.documento : documento // ignore: cast_nullable_to_non_nullable
as String,asientos: null == asientos ? _self.asientos : asientos // ignore: cast_nullable_to_non_nullable
as List<ReservaAsiento>,checkIn: null == checkIn ? _self.checkIn : checkIn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReservaPasajero].
extension ReservaPasajeroPatterns on ReservaPasajero {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservaPasajero value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservaPasajero() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservaPasajero value)  $default,){
final _that = this;
switch (_that) {
case _ReservaPasajero():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservaPasajero value)?  $default,){
final _that = this;
switch (_that) {
case _ReservaPasajero() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String passengerId,  String travellerId,  String nombre,  String tipoDocumento,  String documento,  List<ReservaAsiento> asientos,  bool checkIn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservaPasajero() when $default != null:
return $default(_that.passengerId,_that.travellerId,_that.nombre,_that.tipoDocumento,_that.documento,_that.asientos,_that.checkIn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String passengerId,  String travellerId,  String nombre,  String tipoDocumento,  String documento,  List<ReservaAsiento> asientos,  bool checkIn)  $default,) {final _that = this;
switch (_that) {
case _ReservaPasajero():
return $default(_that.passengerId,_that.travellerId,_that.nombre,_that.tipoDocumento,_that.documento,_that.asientos,_that.checkIn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String passengerId,  String travellerId,  String nombre,  String tipoDocumento,  String documento,  List<ReservaAsiento> asientos,  bool checkIn)?  $default,) {final _that = this;
switch (_that) {
case _ReservaPasajero() when $default != null:
return $default(_that.passengerId,_that.travellerId,_that.nombre,_that.tipoDocumento,_that.documento,_that.asientos,_that.checkIn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservaPasajero implements ReservaPasajero {
  const _ReservaPasajero({required this.passengerId, this.travellerId = '', this.nombre = '', this.tipoDocumento = '', this.documento = '',  List<ReservaAsiento> asientos = const <ReservaAsiento>[], this.checkIn = false}): _asientos = asientos;
  factory _ReservaPasajero.fromJson(Map<String, dynamic> json) => _$ReservaPasajeroFromJson(json);

@override final  String passengerId;
@override@JsonKey() final  String travellerId;
@override@JsonKey() final  String nombre;
@override@JsonKey() final  String tipoDocumento;
@override@JsonKey() final  String documento;
 final  List<ReservaAsiento> _asientos;
@override@JsonKey() List<ReservaAsiento> get asientos {
  if (_asientos is EqualUnmodifiableListView) return _asientos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_asientos);
}

@override@JsonKey() final  bool checkIn;

/// Create a copy of ReservaPasajero
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaPasajeroCopyWith<_ReservaPasajero> get copyWith => __$ReservaPasajeroCopyWithImpl<_ReservaPasajero>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaPasajeroToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservaPasajero&&(identical(other.passengerId, passengerId) || other.passengerId == passengerId)&&(identical(other.travellerId, travellerId) || other.travellerId == travellerId)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.tipoDocumento, tipoDocumento) || other.tipoDocumento == tipoDocumento)&&(identical(other.documento, documento) || other.documento == documento)&&const DeepCollectionEquality().equals(other.asientos, _asientos)&&(identical(other.checkIn, checkIn) || other.checkIn == checkIn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,passengerId,travellerId,nombre,tipoDocumento,documento,const DeepCollectionEquality().hash(_asientos),checkIn);
}

@override
String toString() {
    return 'ReservaPasajero(passengerId: $passengerId, travellerId: $travellerId, nombre: $nombre, tipoDocumento: $tipoDocumento, documento: $documento, asientos: $asientos, checkIn: $checkIn)';
}


}

/// @nodoc
abstract mixin class _$ReservaPasajeroCopyWith<$Res> implements $ReservaPasajeroCopyWith<$Res> {
  factory _$ReservaPasajeroCopyWith(_ReservaPasajero value, $Res Function(_ReservaPasajero) _then) = __$ReservaPasajeroCopyWithImpl;
@override @useResult
$Res call({
 String passengerId, String travellerId, String nombre, String tipoDocumento, String documento, List<ReservaAsiento> asientos, bool checkIn
});




}
/// @nodoc
class __$ReservaPasajeroCopyWithImpl<$Res>
    implements _$ReservaPasajeroCopyWith<$Res> {
  __$ReservaPasajeroCopyWithImpl(this._self, this._then);

  final _ReservaPasajero _self;
  final $Res Function(_ReservaPasajero) _then;

/// Create a copy of ReservaPasajero
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? passengerId = null,Object? travellerId = null,Object? nombre = null,Object? tipoDocumento = null,Object? documento = null,Object? asientos = null,Object? checkIn = null,}) {
  return _then(_ReservaPasajero(
passengerId: null == passengerId ? _self.passengerId : passengerId // ignore: cast_nullable_to_non_nullable
as String,travellerId: null == travellerId ? _self.travellerId : travellerId // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,tipoDocumento: null == tipoDocumento ? _self.tipoDocumento : tipoDocumento // ignore: cast_nullable_to_non_nullable
as String,documento: null == documento ? _self.documento : documento // ignore: cast_nullable_to_non_nullable
as String,asientos: null == asientos ? _self._asientos : asientos // ignore: cast_nullable_to_non_nullable
as List<ReservaAsiento>,checkIn: null == checkIn ? _self.checkIn : checkIn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ReservaSocio {

 String get partnerId; String? get partnerOrderId;
/// Create a copy of ReservaSocio
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaSocioCopyWith<ReservaSocio> get copyWith => _$ReservaSocioCopyWithImpl<ReservaSocio>(this as ReservaSocio, _$identity);

  /// Serializes this ReservaSocio to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReservaSocio;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservaSocio&&(identical(other.partnerId, _this.partnerId) || other.partnerId == _this.partnerId)&&(identical(other.partnerOrderId, _this.partnerOrderId) || other.partnerOrderId == _this.partnerOrderId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReservaSocio;
  return Object.hash(runtimeType,_this.partnerId,_this.partnerOrderId);
}

@override
String toString() {
  final _this = this as ReservaSocio;
  return 'ReservaSocio(partnerId: ${_this.partnerId}, partnerOrderId: ${_this.partnerOrderId})';
}


}

/// @nodoc
abstract mixin class $ReservaSocioCopyWith<$Res>  {
  factory $ReservaSocioCopyWith(ReservaSocio value, $Res Function(ReservaSocio) _then) = _$ReservaSocioCopyWithImpl;
@useResult
$Res call({
 String partnerId, String? partnerOrderId
});




}
/// @nodoc
class _$ReservaSocioCopyWithImpl<$Res>
    implements $ReservaSocioCopyWith<$Res> {
  _$ReservaSocioCopyWithImpl(this._self, this._then);

  final ReservaSocio _self;
  final $Res Function(ReservaSocio) _then;

/// Create a copy of ReservaSocio
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? partnerId = null,Object? partnerOrderId = freezed,}) {
  return _then(ReservaSocio(
partnerId: null == partnerId ? _self.partnerId : partnerId // ignore: cast_nullable_to_non_nullable
as String,partnerOrderId: freezed == partnerOrderId ? _self.partnerOrderId : partnerOrderId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReservaSocio].
extension ReservaSocioPatterns on ReservaSocio {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservaSocio value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservaSocio() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservaSocio value)  $default,){
final _that = this;
switch (_that) {
case _ReservaSocio():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservaSocio value)?  $default,){
final _that = this;
switch (_that) {
case _ReservaSocio() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String partnerId,  String? partnerOrderId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservaSocio() when $default != null:
return $default(_that.partnerId,_that.partnerOrderId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String partnerId,  String? partnerOrderId)  $default,) {final _that = this;
switch (_that) {
case _ReservaSocio():
return $default(_that.partnerId,_that.partnerOrderId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String partnerId,  String? partnerOrderId)?  $default,) {final _that = this;
switch (_that) {
case _ReservaSocio() when $default != null:
return $default(_that.partnerId,_that.partnerOrderId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservaSocio implements ReservaSocio {
  const _ReservaSocio({this.partnerId = '', this.partnerOrderId});
  factory _ReservaSocio.fromJson(Map<String, dynamic> json) => _$ReservaSocioFromJson(json);

@override@JsonKey() final  String partnerId;
@override final  String? partnerOrderId;

/// Create a copy of ReservaSocio
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaSocioCopyWith<_ReservaSocio> get copyWith => __$ReservaSocioCopyWithImpl<_ReservaSocio>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaSocioToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservaSocio&&(identical(other.partnerId, partnerId) || other.partnerId == partnerId)&&(identical(other.partnerOrderId, partnerOrderId) || other.partnerOrderId == partnerOrderId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,partnerId,partnerOrderId);
}

@override
String toString() {
    return 'ReservaSocio(partnerId: $partnerId, partnerOrderId: $partnerOrderId)';
}


}

/// @nodoc
abstract mixin class _$ReservaSocioCopyWith<$Res> implements $ReservaSocioCopyWith<$Res> {
  factory _$ReservaSocioCopyWith(_ReservaSocio value, $Res Function(_ReservaSocio) _then) = __$ReservaSocioCopyWithImpl;
@override @useResult
$Res call({
 String partnerId, String? partnerOrderId
});




}
/// @nodoc
class __$ReservaSocioCopyWithImpl<$Res>
    implements _$ReservaSocioCopyWith<$Res> {
  __$ReservaSocioCopyWithImpl(this._self, this._then);

  final _ReservaSocio _self;
  final $Res Function(_ReservaSocio) _then;

/// Create a copy of ReservaSocio
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? partnerId = null,Object? partnerOrderId = freezed,}) {
  return _then(_ReservaSocio(
partnerId: null == partnerId ? _self.partnerId : partnerId // ignore: cast_nullable_to_non_nullable
as String,partnerOrderId: freezed == partnerOrderId ? _self.partnerOrderId : partnerOrderId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ReservaTotal {

 String get currency; String get total;
/// Create a copy of ReservaTotal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaTotalCopyWith<ReservaTotal> get copyWith => _$ReservaTotalCopyWithImpl<ReservaTotal>(this as ReservaTotal, _$identity);

  /// Serializes this ReservaTotal to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReservaTotal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservaTotal&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReservaTotal;
  return Object.hash(runtimeType,_this.currency,_this.total);
}

@override
String toString() {
  final _this = this as ReservaTotal;
  return 'ReservaTotal(currency: ${_this.currency}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $ReservaTotalCopyWith<$Res>  {
  factory $ReservaTotalCopyWith(ReservaTotal value, $Res Function(ReservaTotal) _then) = _$ReservaTotalCopyWithImpl;
@useResult
$Res call({
 String currency, String total
});




}
/// @nodoc
class _$ReservaTotalCopyWithImpl<$Res>
    implements $ReservaTotalCopyWith<$Res> {
  _$ReservaTotalCopyWithImpl(this._self, this._then);

  final ReservaTotal _self;
  final $Res Function(ReservaTotal) _then;

/// Create a copy of ReservaTotal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currency = null,Object? total = null,}) {
  return _then(ReservaTotal(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReservaTotal].
extension ReservaTotalPatterns on ReservaTotal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservaTotal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservaTotal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservaTotal value)  $default,){
final _that = this;
switch (_that) {
case _ReservaTotal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservaTotal value)?  $default,){
final _that = this;
switch (_that) {
case _ReservaTotal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String currency,  String total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservaTotal() when $default != null:
return $default(_that.currency,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String currency,  String total)  $default,) {final _that = this;
switch (_that) {
case _ReservaTotal():
return $default(_that.currency,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String currency,  String total)?  $default,) {final _that = this;
switch (_that) {
case _ReservaTotal() when $default != null:
return $default(_that.currency,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservaTotal implements ReservaTotal {
  const _ReservaTotal({this.currency = 'USD', this.total = '0.00'});
  factory _ReservaTotal.fromJson(Map<String, dynamic> json) => _$ReservaTotalFromJson(json);

@override@JsonKey() final  String currency;
@override@JsonKey() final  String total;

/// Create a copy of ReservaTotal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaTotalCopyWith<_ReservaTotal> get copyWith => __$ReservaTotalCopyWithImpl<_ReservaTotal>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaTotalToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservaTotal&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currency,total);
}

@override
String toString() {
    return 'ReservaTotal(currency: $currency, total: $total)';
}


}

/// @nodoc
abstract mixin class _$ReservaTotalCopyWith<$Res> implements $ReservaTotalCopyWith<$Res> {
  factory _$ReservaTotalCopyWith(_ReservaTotal value, $Res Function(_ReservaTotal) _then) = __$ReservaTotalCopyWithImpl;
@override @useResult
$Res call({
 String currency, String total
});




}
/// @nodoc
class __$ReservaTotalCopyWithImpl<$Res>
    implements _$ReservaTotalCopyWith<$Res> {
  __$ReservaTotalCopyWithImpl(this._self, this._then);

  final _ReservaTotal _self;
  final $Res Function(_ReservaTotal) _then;

/// Create a copy of ReservaTotal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currency = null,Object? total = null,}) {
  return _then(_ReservaTotal(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReservaImportes {

 String get total; String get moneda; String? get base; String? get impuestos; String? get reembolso; String? get penalidad;
/// Create a copy of ReservaImportes
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaImportesCopyWith<ReservaImportes> get copyWith => _$ReservaImportesCopyWithImpl<ReservaImportes>(this as ReservaImportes, _$identity);

  /// Serializes this ReservaImportes to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReservaImportes;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservaImportes&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.moneda, _this.moneda) || other.moneda == _this.moneda)&&(identical(other.base, _this.base) || other.base == _this.base)&&(identical(other.impuestos, _this.impuestos) || other.impuestos == _this.impuestos)&&(identical(other.reembolso, _this.reembolso) || other.reembolso == _this.reembolso)&&(identical(other.penalidad, _this.penalidad) || other.penalidad == _this.penalidad));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReservaImportes;
  return Object.hash(runtimeType,_this.total,_this.moneda,_this.base,_this.impuestos,_this.reembolso,_this.penalidad);
}

@override
String toString() {
  final _this = this as ReservaImportes;
  return 'ReservaImportes(total: ${_this.total}, moneda: ${_this.moneda}, base: ${_this.base}, impuestos: ${_this.impuestos}, reembolso: ${_this.reembolso}, penalidad: ${_this.penalidad})';
}


}

/// @nodoc
abstract mixin class $ReservaImportesCopyWith<$Res>  {
  factory $ReservaImportesCopyWith(ReservaImportes value, $Res Function(ReservaImportes) _then) = _$ReservaImportesCopyWithImpl;
@useResult
$Res call({
 String total, String moneda, String? base, String? impuestos, String? reembolso, String? penalidad
});




}
/// @nodoc
class _$ReservaImportesCopyWithImpl<$Res>
    implements $ReservaImportesCopyWith<$Res> {
  _$ReservaImportesCopyWithImpl(this._self, this._then);

  final ReservaImportes _self;
  final $Res Function(ReservaImportes) _then;

/// Create a copy of ReservaImportes
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? moneda = null,Object? base = freezed,Object? impuestos = freezed,Object? reembolso = freezed,Object? penalidad = freezed,}) {
  return _then(ReservaImportes(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,base: freezed == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String?,impuestos: freezed == impuestos ? _self.impuestos : impuestos // ignore: cast_nullable_to_non_nullable
as String?,reembolso: freezed == reembolso ? _self.reembolso : reembolso // ignore: cast_nullable_to_non_nullable
as String?,penalidad: freezed == penalidad ? _self.penalidad : penalidad // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReservaImportes].
extension ReservaImportesPatterns on ReservaImportes {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservaImportes value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservaImportes() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservaImportes value)  $default,){
final _that = this;
switch (_that) {
case _ReservaImportes():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservaImportes value)?  $default,){
final _that = this;
switch (_that) {
case _ReservaImportes() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String total,  String moneda,  String? base,  String? impuestos,  String? reembolso,  String? penalidad)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservaImportes() when $default != null:
return $default(_that.total,_that.moneda,_that.base,_that.impuestos,_that.reembolso,_that.penalidad);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String total,  String moneda,  String? base,  String? impuestos,  String? reembolso,  String? penalidad)  $default,) {final _that = this;
switch (_that) {
case _ReservaImportes():
return $default(_that.total,_that.moneda,_that.base,_that.impuestos,_that.reembolso,_that.penalidad);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String total,  String moneda,  String? base,  String? impuestos,  String? reembolso,  String? penalidad)?  $default,) {final _that = this;
switch (_that) {
case _ReservaImportes() when $default != null:
return $default(_that.total,_that.moneda,_that.base,_that.impuestos,_that.reembolso,_that.penalidad);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservaImportes implements ReservaImportes {
  const _ReservaImportes({required this.total, this.moneda = 'USD', this.base, this.impuestos, this.reembolso, this.penalidad});
  factory _ReservaImportes.fromJson(Map<String, dynamic> json) => _$ReservaImportesFromJson(json);

@override final  String total;
@override@JsonKey() final  String moneda;
@override final  String? base;
@override final  String? impuestos;
@override final  String? reembolso;
@override final  String? penalidad;

/// Create a copy of ReservaImportes
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaImportesCopyWith<_ReservaImportes> get copyWith => __$ReservaImportesCopyWithImpl<_ReservaImportes>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaImportesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservaImportes&&(identical(other.total, total) || other.total == total)&&(identical(other.moneda, moneda) || other.moneda == moneda)&&(identical(other.base, base) || other.base == base)&&(identical(other.impuestos, impuestos) || other.impuestos == impuestos)&&(identical(other.reembolso, reembolso) || other.reembolso == reembolso)&&(identical(other.penalidad, penalidad) || other.penalidad == penalidad));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,total,moneda,base,impuestos,reembolso,penalidad);
}

@override
String toString() {
    return 'ReservaImportes(total: $total, moneda: $moneda, base: $base, impuestos: $impuestos, reembolso: $reembolso, penalidad: $penalidad)';
}


}

/// @nodoc
abstract mixin class _$ReservaImportesCopyWith<$Res> implements $ReservaImportesCopyWith<$Res> {
  factory _$ReservaImportesCopyWith(_ReservaImportes value, $Res Function(_ReservaImportes) _then) = __$ReservaImportesCopyWithImpl;
@override @useResult
$Res call({
 String total, String moneda, String? base, String? impuestos, String? reembolso, String? penalidad
});




}
/// @nodoc
class __$ReservaImportesCopyWithImpl<$Res>
    implements _$ReservaImportesCopyWith<$Res> {
  __$ReservaImportesCopyWithImpl(this._self, this._then);

  final _ReservaImportes _self;
  final $Res Function(_ReservaImportes) _then;

/// Create a copy of ReservaImportes
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? moneda = null,Object? base = freezed,Object? impuestos = freezed,Object? reembolso = freezed,Object? penalidad = freezed,}) {
  return _then(_ReservaImportes(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as String,moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,base: freezed == base ? _self.base : base // ignore: cast_nullable_to_non_nullable
as String?,impuestos: freezed == impuestos ? _self.impuestos : impuestos // ignore: cast_nullable_to_non_nullable
as String?,reembolso: freezed == reembolso ? _self.reembolso : reembolso // ignore: cast_nullable_to_non_nullable
as String?,penalidad: freezed == penalidad ? _self.penalidad : penalidad // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CambioReserva {

 String get en; String get descripcion;
/// Create a copy of CambioReserva
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CambioReservaCopyWith<CambioReserva> get copyWith => _$CambioReservaCopyWithImpl<CambioReserva>(this as CambioReserva, _$identity);

  /// Serializes this CambioReserva to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CambioReserva;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CambioReserva&&(identical(other.en, _this.en) || other.en == _this.en)&&(identical(other.descripcion, _this.descripcion) || other.descripcion == _this.descripcion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CambioReserva;
  return Object.hash(runtimeType,_this.en,_this.descripcion);
}

@override
String toString() {
  final _this = this as CambioReserva;
  return 'CambioReserva(en: ${_this.en}, descripcion: ${_this.descripcion})';
}


}

/// @nodoc
abstract mixin class $CambioReservaCopyWith<$Res>  {
  factory $CambioReservaCopyWith(CambioReserva value, $Res Function(CambioReserva) _then) = _$CambioReservaCopyWithImpl;
@useResult
$Res call({
 String en, String descripcion
});




}
/// @nodoc
class _$CambioReservaCopyWithImpl<$Res>
    implements $CambioReservaCopyWith<$Res> {
  _$CambioReservaCopyWithImpl(this._self, this._then);

  final CambioReserva _self;
  final $Res Function(CambioReserva) _then;

/// Create a copy of CambioReserva
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? en = null,Object? descripcion = null,}) {
  return _then(CambioReserva(
en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,descripcion: null == descripcion ? _self.descripcion : descripcion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CambioReserva].
extension CambioReservaPatterns on CambioReserva {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CambioReserva value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CambioReserva() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CambioReserva value)  $default,){
final _that = this;
switch (_that) {
case _CambioReserva():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CambioReserva value)?  $default,){
final _that = this;
switch (_that) {
case _CambioReserva() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String en,  String descripcion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CambioReserva() when $default != null:
return $default(_that.en,_that.descripcion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String en,  String descripcion)  $default,) {final _that = this;
switch (_that) {
case _CambioReserva():
return $default(_that.en,_that.descripcion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String en,  String descripcion)?  $default,) {final _that = this;
switch (_that) {
case _CambioReserva() when $default != null:
return $default(_that.en,_that.descripcion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CambioReserva implements CambioReserva {
  const _CambioReserva({required this.en, this.descripcion = ''});
  factory _CambioReserva.fromJson(Map<String, dynamic> json) => _$CambioReservaFromJson(json);

@override final  String en;
@override@JsonKey() final  String descripcion;

/// Create a copy of CambioReserva
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CambioReservaCopyWith<_CambioReserva> get copyWith => __$CambioReservaCopyWithImpl<_CambioReserva>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CambioReservaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CambioReserva&&(identical(other.en, en) || other.en == en)&&(identical(other.descripcion, descripcion) || other.descripcion == descripcion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,en,descripcion);
}

@override
String toString() {
    return 'CambioReserva(en: $en, descripcion: $descripcion)';
}


}

/// @nodoc
abstract mixin class _$CambioReservaCopyWith<$Res> implements $CambioReservaCopyWith<$Res> {
  factory _$CambioReservaCopyWith(_CambioReserva value, $Res Function(_CambioReserva) _then) = __$CambioReservaCopyWithImpl;
@override @useResult
$Res call({
 String en, String descripcion
});




}
/// @nodoc
class __$CambioReservaCopyWithImpl<$Res>
    implements _$CambioReservaCopyWith<$Res> {
  __$CambioReservaCopyWithImpl(this._self, this._then);

  final _CambioReserva _self;
  final $Res Function(_CambioReserva) _then;

/// Create a copy of CambioReserva
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? en = null,Object? descripcion = null,}) {
  return _then(_CambioReserva(
en: null == en ? _self.en : en // ignore: cast_nullable_to_non_nullable
as String,descripcion: null == descripcion ? _self.descripcion : descripcion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AdminReserva {

 String get bookingId; String get pnr; String get status; ReservaTotal get total; String get canal; ReservaSocio? get socio; String get paymentReference; String? get paymentProvider; ReservaImportes? get importes; String get creadaEn; List<ReservaVuelo> get vuelos; List<ReservaPasajero> get pasajeros; int get billetes; List<CambioReserva> get cambios;
/// Create a copy of AdminReserva
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminReservaCopyWith<AdminReserva> get copyWith => _$AdminReservaCopyWithImpl<AdminReserva>(this as AdminReserva, _$identity);

  /// Serializes this AdminReserva to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminReserva;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminReserva&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.pnr, _this.pnr) || other.pnr == _this.pnr)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.canal, _this.canal) || other.canal == _this.canal)&&(identical(other.socio, _this.socio) || other.socio == _this.socio)&&(identical(other.paymentReference, _this.paymentReference) || other.paymentReference == _this.paymentReference)&&(identical(other.paymentProvider, _this.paymentProvider) || other.paymentProvider == _this.paymentProvider)&&(identical(other.importes, _this.importes) || other.importes == _this.importes)&&(identical(other.creadaEn, _this.creadaEn) || other.creadaEn == _this.creadaEn)&&const DeepCollectionEquality().equals(other.vuelos, _this.vuelos)&&const DeepCollectionEquality().equals(other.pasajeros, _this.pasajeros)&&(identical(other.billetes, _this.billetes) || other.billetes == _this.billetes)&&const DeepCollectionEquality().equals(other.cambios, _this.cambios));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminReserva;
  return Object.hash(runtimeType,_this.bookingId,_this.pnr,_this.status,_this.total,_this.canal,_this.socio,_this.paymentReference,_this.paymentProvider,_this.importes,_this.creadaEn,const DeepCollectionEquality().hash(_this.vuelos),const DeepCollectionEquality().hash(_this.pasajeros),_this.billetes,const DeepCollectionEquality().hash(_this.cambios));
}

@override
String toString() {
  final _this = this as AdminReserva;
  return 'AdminReserva(bookingId: ${_this.bookingId}, pnr: ${_this.pnr}, status: ${_this.status}, total: ${_this.total}, canal: ${_this.canal}, socio: ${_this.socio}, paymentReference: ${_this.paymentReference}, paymentProvider: ${_this.paymentProvider}, importes: ${_this.importes}, creadaEn: ${_this.creadaEn}, vuelos: ${_this.vuelos}, pasajeros: ${_this.pasajeros}, billetes: ${_this.billetes}, cambios: ${_this.cambios})';
}


}

/// @nodoc
abstract mixin class $AdminReservaCopyWith<$Res>  {
  factory $AdminReservaCopyWith(AdminReserva value, $Res Function(AdminReserva) _then) = _$AdminReservaCopyWithImpl;
@useResult
$Res call({
 String bookingId, String pnr, String status, ReservaTotal total, String canal, ReservaSocio? socio, String paymentReference, String? paymentProvider, ReservaImportes? importes, String creadaEn, List<ReservaVuelo> vuelos, List<ReservaPasajero> pasajeros, int billetes, List<CambioReserva> cambios
});


$ReservaTotalCopyWith<$Res> get total;$ReservaSocioCopyWith<$Res>? get socio;$ReservaImportesCopyWith<$Res>? get importes;

}
/// @nodoc
class _$AdminReservaCopyWithImpl<$Res>
    implements $AdminReservaCopyWith<$Res> {
  _$AdminReservaCopyWithImpl(this._self, this._then);

  final AdminReserva _self;
  final $Res Function(AdminReserva) _then;

/// Create a copy of AdminReserva
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookingId = null,Object? pnr = null,Object? status = null,Object? total = null,Object? canal = null,Object? socio = freezed,Object? paymentReference = null,Object? paymentProvider = freezed,Object? importes = freezed,Object? creadaEn = null,Object? vuelos = null,Object? pasajeros = null,Object? billetes = null,Object? cambios = null,}) {
  return _then(AdminReserva(
bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,pnr: null == pnr ? _self.pnr : pnr // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as ReservaTotal,canal: null == canal ? _self.canal : canal // ignore: cast_nullable_to_non_nullable
as String,socio: freezed == socio ? _self.socio : socio // ignore: cast_nullable_to_non_nullable
as ReservaSocio?,paymentReference: null == paymentReference ? _self.paymentReference : paymentReference // ignore: cast_nullable_to_non_nullable
as String,paymentProvider: freezed == paymentProvider ? _self.paymentProvider : paymentProvider // ignore: cast_nullable_to_non_nullable
as String?,importes: freezed == importes ? _self.importes : importes // ignore: cast_nullable_to_non_nullable
as ReservaImportes?,creadaEn: null == creadaEn ? _self.creadaEn : creadaEn // ignore: cast_nullable_to_non_nullable
as String,vuelos: null == vuelos ? _self.vuelos : vuelos // ignore: cast_nullable_to_non_nullable
as List<ReservaVuelo>,pasajeros: null == pasajeros ? _self.pasajeros : pasajeros // ignore: cast_nullable_to_non_nullable
as List<ReservaPasajero>,billetes: null == billetes ? _self.billetes : billetes // ignore: cast_nullable_to_non_nullable
as int,cambios: null == cambios ? _self.cambios : cambios // ignore: cast_nullable_to_non_nullable
as List<CambioReserva>,
  ));
}
/// Create a copy of AdminReserva
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaTotalCopyWith<$Res> get total {
  
  return $ReservaTotalCopyWith<$Res>(_self.total, (value) {
    return _then(_self.copyWith(total: value));
  });
}/// Create a copy of AdminReserva
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaSocioCopyWith<$Res>? get socio {
    if (_self.socio == null) {
    return null;
  }

  return $ReservaSocioCopyWith<$Res>(_self.socio!, (value) {
    return _then(_self.copyWith(socio: value));
  });
}/// Create a copy of AdminReserva
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaImportesCopyWith<$Res>? get importes {
    if (_self.importes == null) {
    return null;
  }

  return $ReservaImportesCopyWith<$Res>(_self.importes!, (value) {
    return _then(_self.copyWith(importes: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminReserva].
extension AdminReservaPatterns on AdminReserva {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminReserva value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminReserva() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminReserva value)  $default,){
final _that = this;
switch (_that) {
case _AdminReserva():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminReserva value)?  $default,){
final _that = this;
switch (_that) {
case _AdminReserva() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String bookingId,  String pnr,  String status,  ReservaTotal total,  String canal,  ReservaSocio? socio,  String paymentReference,  String? paymentProvider,  ReservaImportes? importes,  String creadaEn,  List<ReservaVuelo> vuelos,  List<ReservaPasajero> pasajeros,  int billetes,  List<CambioReserva> cambios)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminReserva() when $default != null:
return $default(_that.bookingId,_that.pnr,_that.status,_that.total,_that.canal,_that.socio,_that.paymentReference,_that.paymentProvider,_that.importes,_that.creadaEn,_that.vuelos,_that.pasajeros,_that.billetes,_that.cambios);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String bookingId,  String pnr,  String status,  ReservaTotal total,  String canal,  ReservaSocio? socio,  String paymentReference,  String? paymentProvider,  ReservaImportes? importes,  String creadaEn,  List<ReservaVuelo> vuelos,  List<ReservaPasajero> pasajeros,  int billetes,  List<CambioReserva> cambios)  $default,) {final _that = this;
switch (_that) {
case _AdminReserva():
return $default(_that.bookingId,_that.pnr,_that.status,_that.total,_that.canal,_that.socio,_that.paymentReference,_that.paymentProvider,_that.importes,_that.creadaEn,_that.vuelos,_that.pasajeros,_that.billetes,_that.cambios);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String bookingId,  String pnr,  String status,  ReservaTotal total,  String canal,  ReservaSocio? socio,  String paymentReference,  String? paymentProvider,  ReservaImportes? importes,  String creadaEn,  List<ReservaVuelo> vuelos,  List<ReservaPasajero> pasajeros,  int billetes,  List<CambioReserva> cambios)?  $default,) {final _that = this;
switch (_that) {
case _AdminReserva() when $default != null:
return $default(_that.bookingId,_that.pnr,_that.status,_that.total,_that.canal,_that.socio,_that.paymentReference,_that.paymentProvider,_that.importes,_that.creadaEn,_that.vuelos,_that.pasajeros,_that.billetes,_that.cambios);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminReserva implements AdminReserva {
  const _AdminReserva({required this.bookingId, required this.pnr, required this.status, required this.total, this.canal = 'DIRECTO', this.socio, this.paymentReference = '', this.paymentProvider, this.importes, this.creadaEn = '',  List<ReservaVuelo> vuelos = const <ReservaVuelo>[],  List<ReservaPasajero> pasajeros = const <ReservaPasajero>[], this.billetes = 0,  List<CambioReserva> cambios = const <CambioReserva>[]}): _vuelos = vuelos,_pasajeros = pasajeros,_cambios = cambios;
  factory _AdminReserva.fromJson(Map<String, dynamic> json) => _$AdminReservaFromJson(json);

@override final  String bookingId;
@override final  String pnr;
@override final  String status;
@override final  ReservaTotal total;
@override@JsonKey() final  String canal;
@override final  ReservaSocio? socio;
@override@JsonKey() final  String paymentReference;
@override final  String? paymentProvider;
@override final  ReservaImportes? importes;
@override@JsonKey() final  String creadaEn;
 final  List<ReservaVuelo> _vuelos;
@override@JsonKey() List<ReservaVuelo> get vuelos {
  if (_vuelos is EqualUnmodifiableListView) return _vuelos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_vuelos);
}

 final  List<ReservaPasajero> _pasajeros;
@override@JsonKey() List<ReservaPasajero> get pasajeros {
  if (_pasajeros is EqualUnmodifiableListView) return _pasajeros;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pasajeros);
}

@override@JsonKey() final  int billetes;
 final  List<CambioReserva> _cambios;
@override@JsonKey() List<CambioReserva> get cambios {
  if (_cambios is EqualUnmodifiableListView) return _cambios;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cambios);
}


/// Create a copy of AdminReserva
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminReservaCopyWith<_AdminReserva> get copyWith => __$AdminReservaCopyWithImpl<_AdminReserva>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminReservaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminReserva&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.pnr, pnr) || other.pnr == pnr)&&(identical(other.status, status) || other.status == status)&&(identical(other.total, total) || other.total == total)&&(identical(other.canal, canal) || other.canal == canal)&&(identical(other.socio, socio) || other.socio == socio)&&(identical(other.paymentReference, paymentReference) || other.paymentReference == paymentReference)&&(identical(other.paymentProvider, paymentProvider) || other.paymentProvider == paymentProvider)&&(identical(other.importes, importes) || other.importes == importes)&&(identical(other.creadaEn, creadaEn) || other.creadaEn == creadaEn)&&const DeepCollectionEquality().equals(other.vuelos, _vuelos)&&const DeepCollectionEquality().equals(other.pasajeros, _pasajeros)&&(identical(other.billetes, billetes) || other.billetes == billetes)&&const DeepCollectionEquality().equals(other.cambios, _cambios));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,bookingId,pnr,status,total,canal,socio,paymentReference,paymentProvider,importes,creadaEn,const DeepCollectionEquality().hash(_vuelos),const DeepCollectionEquality().hash(_pasajeros),billetes,const DeepCollectionEquality().hash(_cambios));
}

@override
String toString() {
    return 'AdminReserva(bookingId: $bookingId, pnr: $pnr, status: $status, total: $total, canal: $canal, socio: $socio, paymentReference: $paymentReference, paymentProvider: $paymentProvider, importes: $importes, creadaEn: $creadaEn, vuelos: $vuelos, pasajeros: $pasajeros, billetes: $billetes, cambios: $cambios)';
}


}

/// @nodoc
abstract mixin class _$AdminReservaCopyWith<$Res> implements $AdminReservaCopyWith<$Res> {
  factory _$AdminReservaCopyWith(_AdminReserva value, $Res Function(_AdminReserva) _then) = __$AdminReservaCopyWithImpl;
@override @useResult
$Res call({
 String bookingId, String pnr, String status, ReservaTotal total, String canal, ReservaSocio? socio, String paymentReference, String? paymentProvider, ReservaImportes? importes, String creadaEn, List<ReservaVuelo> vuelos, List<ReservaPasajero> pasajeros, int billetes, List<CambioReserva> cambios
});


@override $ReservaTotalCopyWith<$Res> get total;@override $ReservaSocioCopyWith<$Res>? get socio;@override $ReservaImportesCopyWith<$Res>? get importes;

}
/// @nodoc
class __$AdminReservaCopyWithImpl<$Res>
    implements _$AdminReservaCopyWith<$Res> {
  __$AdminReservaCopyWithImpl(this._self, this._then);

  final _AdminReserva _self;
  final $Res Function(_AdminReserva) _then;

/// Create a copy of AdminReserva
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookingId = null,Object? pnr = null,Object? status = null,Object? total = null,Object? canal = null,Object? socio = freezed,Object? paymentReference = null,Object? paymentProvider = freezed,Object? importes = freezed,Object? creadaEn = null,Object? vuelos = null,Object? pasajeros = null,Object? billetes = null,Object? cambios = null,}) {
  return _then(_AdminReserva(
bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,pnr: null == pnr ? _self.pnr : pnr // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as ReservaTotal,canal: null == canal ? _self.canal : canal // ignore: cast_nullable_to_non_nullable
as String,socio: freezed == socio ? _self.socio : socio // ignore: cast_nullable_to_non_nullable
as ReservaSocio?,paymentReference: null == paymentReference ? _self.paymentReference : paymentReference // ignore: cast_nullable_to_non_nullable
as String,paymentProvider: freezed == paymentProvider ? _self.paymentProvider : paymentProvider // ignore: cast_nullable_to_non_nullable
as String?,importes: freezed == importes ? _self.importes : importes // ignore: cast_nullable_to_non_nullable
as ReservaImportes?,creadaEn: null == creadaEn ? _self.creadaEn : creadaEn // ignore: cast_nullable_to_non_nullable
as String,vuelos: null == vuelos ? _self._vuelos : vuelos // ignore: cast_nullable_to_non_nullable
as List<ReservaVuelo>,pasajeros: null == pasajeros ? _self._pasajeros : pasajeros // ignore: cast_nullable_to_non_nullable
as List<ReservaPasajero>,billetes: null == billetes ? _self.billetes : billetes // ignore: cast_nullable_to_non_nullable
as int,cambios: null == cambios ? _self._cambios : cambios // ignore: cast_nullable_to_non_nullable
as List<CambioReserva>,
  ));
}

/// Create a copy of AdminReserva
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaTotalCopyWith<$Res> get total {
  
  return $ReservaTotalCopyWith<$Res>(_self.total, (value) {
    return _then(_self.copyWith(total: value));
  });
}/// Create a copy of AdminReserva
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaSocioCopyWith<$Res>? get socio {
    if (_self.socio == null) {
    return null;
  }

  return $ReservaSocioCopyWith<$Res>(_self.socio!, (value) {
    return _then(_self.copyWith(socio: value));
  });
}/// Create a copy of AdminReserva
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReservaImportesCopyWith<$Res>? get importes {
    if (_self.importes == null) {
    return null;
  }

  return $ReservaImportesCopyWith<$Res>(_self.importes!, (value) {
    return _then(_self.copyWith(importes: value));
  });
}
}


/// @nodoc
mixin _$CotizacionCancelacion {

 String get quoteId; bool get isRefundable; String get refundAmount; String get penaltyAmount; String get currency; String get expiresAt;
/// Create a copy of CotizacionCancelacion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CotizacionCancelacionCopyWith<CotizacionCancelacion> get copyWith => _$CotizacionCancelacionCopyWithImpl<CotizacionCancelacion>(this as CotizacionCancelacion, _$identity);

  /// Serializes this CotizacionCancelacion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CotizacionCancelacion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CotizacionCancelacion&&(identical(other.quoteId, _this.quoteId) || other.quoteId == _this.quoteId)&&(identical(other.isRefundable, _this.isRefundable) || other.isRefundable == _this.isRefundable)&&(identical(other.refundAmount, _this.refundAmount) || other.refundAmount == _this.refundAmount)&&(identical(other.penaltyAmount, _this.penaltyAmount) || other.penaltyAmount == _this.penaltyAmount)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CotizacionCancelacion;
  return Object.hash(runtimeType,_this.quoteId,_this.isRefundable,_this.refundAmount,_this.penaltyAmount,_this.currency,_this.expiresAt);
}

@override
String toString() {
  final _this = this as CotizacionCancelacion;
  return 'CotizacionCancelacion(quoteId: ${_this.quoteId}, isRefundable: ${_this.isRefundable}, refundAmount: ${_this.refundAmount}, penaltyAmount: ${_this.penaltyAmount}, currency: ${_this.currency}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $CotizacionCancelacionCopyWith<$Res>  {
  factory $CotizacionCancelacionCopyWith(CotizacionCancelacion value, $Res Function(CotizacionCancelacion) _then) = _$CotizacionCancelacionCopyWithImpl;
@useResult
$Res call({
 String quoteId, bool isRefundable, String refundAmount, String penaltyAmount, String currency, String expiresAt
});




}
/// @nodoc
class _$CotizacionCancelacionCopyWithImpl<$Res>
    implements $CotizacionCancelacionCopyWith<$Res> {
  _$CotizacionCancelacionCopyWithImpl(this._self, this._then);

  final CotizacionCancelacion _self;
  final $Res Function(CotizacionCancelacion) _then;

/// Create a copy of CotizacionCancelacion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quoteId = null,Object? isRefundable = null,Object? refundAmount = null,Object? penaltyAmount = null,Object? currency = null,Object? expiresAt = null,}) {
  return _then(CotizacionCancelacion(
quoteId: null == quoteId ? _self.quoteId : quoteId // ignore: cast_nullable_to_non_nullable
as String,isRefundable: null == isRefundable ? _self.isRefundable : isRefundable // ignore: cast_nullable_to_non_nullable
as bool,refundAmount: null == refundAmount ? _self.refundAmount : refundAmount // ignore: cast_nullable_to_non_nullable
as String,penaltyAmount: null == penaltyAmount ? _self.penaltyAmount : penaltyAmount // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CotizacionCancelacion].
extension CotizacionCancelacionPatterns on CotizacionCancelacion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CotizacionCancelacion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CotizacionCancelacion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CotizacionCancelacion value)  $default,){
final _that = this;
switch (_that) {
case _CotizacionCancelacion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CotizacionCancelacion value)?  $default,){
final _that = this;
switch (_that) {
case _CotizacionCancelacion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String quoteId,  bool isRefundable,  String refundAmount,  String penaltyAmount,  String currency,  String expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CotizacionCancelacion() when $default != null:
return $default(_that.quoteId,_that.isRefundable,_that.refundAmount,_that.penaltyAmount,_that.currency,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String quoteId,  bool isRefundable,  String refundAmount,  String penaltyAmount,  String currency,  String expiresAt)  $default,) {final _that = this;
switch (_that) {
case _CotizacionCancelacion():
return $default(_that.quoteId,_that.isRefundable,_that.refundAmount,_that.penaltyAmount,_that.currency,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String quoteId,  bool isRefundable,  String refundAmount,  String penaltyAmount,  String currency,  String expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _CotizacionCancelacion() when $default != null:
return $default(_that.quoteId,_that.isRefundable,_that.refundAmount,_that.penaltyAmount,_that.currency,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CotizacionCancelacion implements CotizacionCancelacion {
  const _CotizacionCancelacion({required this.quoteId, this.isRefundable = false, this.refundAmount = '0.00', this.penaltyAmount = '0.00', this.currency = 'USD', this.expiresAt = ''});
  factory _CotizacionCancelacion.fromJson(Map<String, dynamic> json) => _$CotizacionCancelacionFromJson(json);

@override final  String quoteId;
@override@JsonKey() final  bool isRefundable;
@override@JsonKey() final  String refundAmount;
@override@JsonKey() final  String penaltyAmount;
@override@JsonKey() final  String currency;
@override@JsonKey() final  String expiresAt;

/// Create a copy of CotizacionCancelacion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CotizacionCancelacionCopyWith<_CotizacionCancelacion> get copyWith => __$CotizacionCancelacionCopyWithImpl<_CotizacionCancelacion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CotizacionCancelacionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CotizacionCancelacion&&(identical(other.quoteId, quoteId) || other.quoteId == quoteId)&&(identical(other.isRefundable, isRefundable) || other.isRefundable == isRefundable)&&(identical(other.refundAmount, refundAmount) || other.refundAmount == refundAmount)&&(identical(other.penaltyAmount, penaltyAmount) || other.penaltyAmount == penaltyAmount)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,quoteId,isRefundable,refundAmount,penaltyAmount,currency,expiresAt);
}

@override
String toString() {
    return 'CotizacionCancelacion(quoteId: $quoteId, isRefundable: $isRefundable, refundAmount: $refundAmount, penaltyAmount: $penaltyAmount, currency: $currency, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$CotizacionCancelacionCopyWith<$Res> implements $CotizacionCancelacionCopyWith<$Res> {
  factory _$CotizacionCancelacionCopyWith(_CotizacionCancelacion value, $Res Function(_CotizacionCancelacion) _then) = __$CotizacionCancelacionCopyWithImpl;
@override @useResult
$Res call({
 String quoteId, bool isRefundable, String refundAmount, String penaltyAmount, String currency, String expiresAt
});




}
/// @nodoc
class __$CotizacionCancelacionCopyWithImpl<$Res>
    implements _$CotizacionCancelacionCopyWith<$Res> {
  __$CotizacionCancelacionCopyWithImpl(this._self, this._then);

  final _CotizacionCancelacion _self;
  final $Res Function(_CotizacionCancelacion) _then;

/// Create a copy of CotizacionCancelacion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quoteId = null,Object? isRefundable = null,Object? refundAmount = null,Object? penaltyAmount = null,Object? currency = null,Object? expiresAt = null,}) {
  return _then(_CotizacionCancelacion(
quoteId: null == quoteId ? _self.quoteId : quoteId // ignore: cast_nullable_to_non_nullable
as String,isRefundable: null == isRefundable ? _self.isRefundable : isRefundable // ignore: cast_nullable_to_non_nullable
as bool,refundAmount: null == refundAmount ? _self.refundAmount : refundAmount // ignore: cast_nullable_to_non_nullable
as String,penaltyAmount: null == penaltyAmount ? _self.penaltyAmount : penaltyAmount // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CancelacionResultado {

 String get status; String get refundAmount; String get penaltyAmount; String get currency;
/// Create a copy of CancelacionResultado
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CancelacionResultadoCopyWith<CancelacionResultado> get copyWith => _$CancelacionResultadoCopyWithImpl<CancelacionResultado>(this as CancelacionResultado, _$identity);

  /// Serializes this CancelacionResultado to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CancelacionResultado;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelacionResultado&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.refundAmount, _this.refundAmount) || other.refundAmount == _this.refundAmount)&&(identical(other.penaltyAmount, _this.penaltyAmount) || other.penaltyAmount == _this.penaltyAmount)&&(identical(other.currency, _this.currency) || other.currency == _this.currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CancelacionResultado;
  return Object.hash(runtimeType,_this.status,_this.refundAmount,_this.penaltyAmount,_this.currency);
}

@override
String toString() {
  final _this = this as CancelacionResultado;
  return 'CancelacionResultado(status: ${_this.status}, refundAmount: ${_this.refundAmount}, penaltyAmount: ${_this.penaltyAmount}, currency: ${_this.currency})';
}


}

/// @nodoc
abstract mixin class $CancelacionResultadoCopyWith<$Res>  {
  factory $CancelacionResultadoCopyWith(CancelacionResultado value, $Res Function(CancelacionResultado) _then) = _$CancelacionResultadoCopyWithImpl;
@useResult
$Res call({
 String status, String refundAmount, String penaltyAmount, String currency
});




}
/// @nodoc
class _$CancelacionResultadoCopyWithImpl<$Res>
    implements $CancelacionResultadoCopyWith<$Res> {
  _$CancelacionResultadoCopyWithImpl(this._self, this._then);

  final CancelacionResultado _self;
  final $Res Function(CancelacionResultado) _then;

/// Create a copy of CancelacionResultado
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? refundAmount = null,Object? penaltyAmount = null,Object? currency = null,}) {
  return _then(CancelacionResultado(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,refundAmount: null == refundAmount ? _self.refundAmount : refundAmount // ignore: cast_nullable_to_non_nullable
as String,penaltyAmount: null == penaltyAmount ? _self.penaltyAmount : penaltyAmount // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CancelacionResultado].
extension CancelacionResultadoPatterns on CancelacionResultado {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CancelacionResultado value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CancelacionResultado() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CancelacionResultado value)  $default,){
final _that = this;
switch (_that) {
case _CancelacionResultado():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CancelacionResultado value)?  $default,){
final _that = this;
switch (_that) {
case _CancelacionResultado() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String status,  String refundAmount,  String penaltyAmount,  String currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CancelacionResultado() when $default != null:
return $default(_that.status,_that.refundAmount,_that.penaltyAmount,_that.currency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String status,  String refundAmount,  String penaltyAmount,  String currency)  $default,) {final _that = this;
switch (_that) {
case _CancelacionResultado():
return $default(_that.status,_that.refundAmount,_that.penaltyAmount,_that.currency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String status,  String refundAmount,  String penaltyAmount,  String currency)?  $default,) {final _that = this;
switch (_that) {
case _CancelacionResultado() when $default != null:
return $default(_that.status,_that.refundAmount,_that.penaltyAmount,_that.currency);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CancelacionResultado implements CancelacionResultado {
  const _CancelacionResultado({this.status = '', this.refundAmount = '0.00', this.penaltyAmount = '0.00', this.currency = 'USD'});
  factory _CancelacionResultado.fromJson(Map<String, dynamic> json) => _$CancelacionResultadoFromJson(json);

@override@JsonKey() final  String status;
@override@JsonKey() final  String refundAmount;
@override@JsonKey() final  String penaltyAmount;
@override@JsonKey() final  String currency;

/// Create a copy of CancelacionResultado
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CancelacionResultadoCopyWith<_CancelacionResultado> get copyWith => __$CancelacionResultadoCopyWithImpl<_CancelacionResultado>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CancelacionResultadoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CancelacionResultado&&(identical(other.status, status) || other.status == status)&&(identical(other.refundAmount, refundAmount) || other.refundAmount == refundAmount)&&(identical(other.penaltyAmount, penaltyAmount) || other.penaltyAmount == penaltyAmount)&&(identical(other.currency, currency) || other.currency == currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,refundAmount,penaltyAmount,currency);
}

@override
String toString() {
    return 'CancelacionResultado(status: $status, refundAmount: $refundAmount, penaltyAmount: $penaltyAmount, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$CancelacionResultadoCopyWith<$Res> implements $CancelacionResultadoCopyWith<$Res> {
  factory _$CancelacionResultadoCopyWith(_CancelacionResultado value, $Res Function(_CancelacionResultado) _then) = __$CancelacionResultadoCopyWithImpl;
@override @useResult
$Res call({
 String status, String refundAmount, String penaltyAmount, String currency
});




}
/// @nodoc
class __$CancelacionResultadoCopyWithImpl<$Res>
    implements _$CancelacionResultadoCopyWith<$Res> {
  __$CancelacionResultadoCopyWithImpl(this._self, this._then);

  final _CancelacionResultado _self;
  final $Res Function(_CancelacionResultado) _then;

/// Create a copy of CancelacionResultado
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? refundAmount = null,Object? penaltyAmount = null,Object? currency = null,}) {
  return _then(_CancelacionResultado(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,refundAmount: null == refundAmount ? _self.refundAmount : refundAmount // ignore: cast_nullable_to_non_nullable
as String,penaltyAmount: null == penaltyAmount ? _self.penaltyAmount : penaltyAmount // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
