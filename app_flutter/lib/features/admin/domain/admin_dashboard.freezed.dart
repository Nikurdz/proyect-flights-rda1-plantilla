// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_dashboard.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DashKpis {

 int get ingresosMinor; int get ordenesEmitidas; int get ticketPromedioMinor; int get pasajeros; double? get conversion; double? get tasaCancelacion; int get reembolsosMinor; double? get ocupacionFutura; int get vuelosAgotados; double? get rechazoDePago;
/// Create a copy of DashKpis
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashKpisCopyWith<DashKpis> get copyWith => _$DashKpisCopyWithImpl<DashKpis>(this as DashKpis, _$identity);

  /// Serializes this DashKpis to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashKpis;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashKpis&&(identical(other.ingresosMinor, _this.ingresosMinor) || other.ingresosMinor == _this.ingresosMinor)&&(identical(other.ordenesEmitidas, _this.ordenesEmitidas) || other.ordenesEmitidas == _this.ordenesEmitidas)&&(identical(other.ticketPromedioMinor, _this.ticketPromedioMinor) || other.ticketPromedioMinor == _this.ticketPromedioMinor)&&(identical(other.pasajeros, _this.pasajeros) || other.pasajeros == _this.pasajeros)&&(identical(other.conversion, _this.conversion) || other.conversion == _this.conversion)&&(identical(other.tasaCancelacion, _this.tasaCancelacion) || other.tasaCancelacion == _this.tasaCancelacion)&&(identical(other.reembolsosMinor, _this.reembolsosMinor) || other.reembolsosMinor == _this.reembolsosMinor)&&(identical(other.ocupacionFutura, _this.ocupacionFutura) || other.ocupacionFutura == _this.ocupacionFutura)&&(identical(other.vuelosAgotados, _this.vuelosAgotados) || other.vuelosAgotados == _this.vuelosAgotados)&&(identical(other.rechazoDePago, _this.rechazoDePago) || other.rechazoDePago == _this.rechazoDePago));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashKpis;
  return Object.hash(runtimeType,_this.ingresosMinor,_this.ordenesEmitidas,_this.ticketPromedioMinor,_this.pasajeros,_this.conversion,_this.tasaCancelacion,_this.reembolsosMinor,_this.ocupacionFutura,_this.vuelosAgotados,_this.rechazoDePago);
}

@override
String toString() {
  final _this = this as DashKpis;
  return 'DashKpis(ingresosMinor: ${_this.ingresosMinor}, ordenesEmitidas: ${_this.ordenesEmitidas}, ticketPromedioMinor: ${_this.ticketPromedioMinor}, pasajeros: ${_this.pasajeros}, conversion: ${_this.conversion}, tasaCancelacion: ${_this.tasaCancelacion}, reembolsosMinor: ${_this.reembolsosMinor}, ocupacionFutura: ${_this.ocupacionFutura}, vuelosAgotados: ${_this.vuelosAgotados}, rechazoDePago: ${_this.rechazoDePago})';
}


}

/// @nodoc
abstract mixin class $DashKpisCopyWith<$Res>  {
  factory $DashKpisCopyWith(DashKpis value, $Res Function(DashKpis) _then) = _$DashKpisCopyWithImpl;
@useResult
$Res call({
 int ingresosMinor, int ordenesEmitidas, int ticketPromedioMinor, int pasajeros, double? conversion, double? tasaCancelacion, int reembolsosMinor, double? ocupacionFutura, int vuelosAgotados, double? rechazoDePago
});




}
/// @nodoc
class _$DashKpisCopyWithImpl<$Res>
    implements $DashKpisCopyWith<$Res> {
  _$DashKpisCopyWithImpl(this._self, this._then);

  final DashKpis _self;
  final $Res Function(DashKpis) _then;

/// Create a copy of DashKpis
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ingresosMinor = null,Object? ordenesEmitidas = null,Object? ticketPromedioMinor = null,Object? pasajeros = null,Object? conversion = freezed,Object? tasaCancelacion = freezed,Object? reembolsosMinor = null,Object? ocupacionFutura = freezed,Object? vuelosAgotados = null,Object? rechazoDePago = freezed,}) {
  return _then(DashKpis(
ingresosMinor: null == ingresosMinor ? _self.ingresosMinor : ingresosMinor // ignore: cast_nullable_to_non_nullable
as int,ordenesEmitidas: null == ordenesEmitidas ? _self.ordenesEmitidas : ordenesEmitidas // ignore: cast_nullable_to_non_nullable
as int,ticketPromedioMinor: null == ticketPromedioMinor ? _self.ticketPromedioMinor : ticketPromedioMinor // ignore: cast_nullable_to_non_nullable
as int,pasajeros: null == pasajeros ? _self.pasajeros : pasajeros // ignore: cast_nullable_to_non_nullable
as int,conversion: freezed == conversion ? _self.conversion : conversion // ignore: cast_nullable_to_non_nullable
as double?,tasaCancelacion: freezed == tasaCancelacion ? _self.tasaCancelacion : tasaCancelacion // ignore: cast_nullable_to_non_nullable
as double?,reembolsosMinor: null == reembolsosMinor ? _self.reembolsosMinor : reembolsosMinor // ignore: cast_nullable_to_non_nullable
as int,ocupacionFutura: freezed == ocupacionFutura ? _self.ocupacionFutura : ocupacionFutura // ignore: cast_nullable_to_non_nullable
as double?,vuelosAgotados: null == vuelosAgotados ? _self.vuelosAgotados : vuelosAgotados // ignore: cast_nullable_to_non_nullable
as int,rechazoDePago: freezed == rechazoDePago ? _self.rechazoDePago : rechazoDePago // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [DashKpis].
extension DashKpisPatterns on DashKpis {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashKpis value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashKpis() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashKpis value)  $default,){
final _that = this;
switch (_that) {
case _DashKpis():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashKpis value)?  $default,){
final _that = this;
switch (_that) {
case _DashKpis() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int ingresosMinor,  int ordenesEmitidas,  int ticketPromedioMinor,  int pasajeros,  double? conversion,  double? tasaCancelacion,  int reembolsosMinor,  double? ocupacionFutura,  int vuelosAgotados,  double? rechazoDePago)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashKpis() when $default != null:
return $default(_that.ingresosMinor,_that.ordenesEmitidas,_that.ticketPromedioMinor,_that.pasajeros,_that.conversion,_that.tasaCancelacion,_that.reembolsosMinor,_that.ocupacionFutura,_that.vuelosAgotados,_that.rechazoDePago);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int ingresosMinor,  int ordenesEmitidas,  int ticketPromedioMinor,  int pasajeros,  double? conversion,  double? tasaCancelacion,  int reembolsosMinor,  double? ocupacionFutura,  int vuelosAgotados,  double? rechazoDePago)  $default,) {final _that = this;
switch (_that) {
case _DashKpis():
return $default(_that.ingresosMinor,_that.ordenesEmitidas,_that.ticketPromedioMinor,_that.pasajeros,_that.conversion,_that.tasaCancelacion,_that.reembolsosMinor,_that.ocupacionFutura,_that.vuelosAgotados,_that.rechazoDePago);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int ingresosMinor,  int ordenesEmitidas,  int ticketPromedioMinor,  int pasajeros,  double? conversion,  double? tasaCancelacion,  int reembolsosMinor,  double? ocupacionFutura,  int vuelosAgotados,  double? rechazoDePago)?  $default,) {final _that = this;
switch (_that) {
case _DashKpis() when $default != null:
return $default(_that.ingresosMinor,_that.ordenesEmitidas,_that.ticketPromedioMinor,_that.pasajeros,_that.conversion,_that.tasaCancelacion,_that.reembolsosMinor,_that.ocupacionFutura,_that.vuelosAgotados,_that.rechazoDePago);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashKpis implements DashKpis {
  const _DashKpis({this.ingresosMinor = 0, this.ordenesEmitidas = 0, this.ticketPromedioMinor = 0, this.pasajeros = 0, this.conversion, this.tasaCancelacion, this.reembolsosMinor = 0, this.ocupacionFutura, this.vuelosAgotados = 0, this.rechazoDePago});
  factory _DashKpis.fromJson(Map<String, dynamic> json) => _$DashKpisFromJson(json);

@override@JsonKey() final  int ingresosMinor;
@override@JsonKey() final  int ordenesEmitidas;
@override@JsonKey() final  int ticketPromedioMinor;
@override@JsonKey() final  int pasajeros;
@override final  double? conversion;
@override final  double? tasaCancelacion;
@override@JsonKey() final  int reembolsosMinor;
@override final  double? ocupacionFutura;
@override@JsonKey() final  int vuelosAgotados;
@override final  double? rechazoDePago;

/// Create a copy of DashKpis
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashKpisCopyWith<_DashKpis> get copyWith => __$DashKpisCopyWithImpl<_DashKpis>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashKpisToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashKpis&&(identical(other.ingresosMinor, ingresosMinor) || other.ingresosMinor == ingresosMinor)&&(identical(other.ordenesEmitidas, ordenesEmitidas) || other.ordenesEmitidas == ordenesEmitidas)&&(identical(other.ticketPromedioMinor, ticketPromedioMinor) || other.ticketPromedioMinor == ticketPromedioMinor)&&(identical(other.pasajeros, pasajeros) || other.pasajeros == pasajeros)&&(identical(other.conversion, conversion) || other.conversion == conversion)&&(identical(other.tasaCancelacion, tasaCancelacion) || other.tasaCancelacion == tasaCancelacion)&&(identical(other.reembolsosMinor, reembolsosMinor) || other.reembolsosMinor == reembolsosMinor)&&(identical(other.ocupacionFutura, ocupacionFutura) || other.ocupacionFutura == ocupacionFutura)&&(identical(other.vuelosAgotados, vuelosAgotados) || other.vuelosAgotados == vuelosAgotados)&&(identical(other.rechazoDePago, rechazoDePago) || other.rechazoDePago == rechazoDePago));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ingresosMinor,ordenesEmitidas,ticketPromedioMinor,pasajeros,conversion,tasaCancelacion,reembolsosMinor,ocupacionFutura,vuelosAgotados,rechazoDePago);
}

@override
String toString() {
    return 'DashKpis(ingresosMinor: $ingresosMinor, ordenesEmitidas: $ordenesEmitidas, ticketPromedioMinor: $ticketPromedioMinor, pasajeros: $pasajeros, conversion: $conversion, tasaCancelacion: $tasaCancelacion, reembolsosMinor: $reembolsosMinor, ocupacionFutura: $ocupacionFutura, vuelosAgotados: $vuelosAgotados, rechazoDePago: $rechazoDePago)';
}


}

/// @nodoc
abstract mixin class _$DashKpisCopyWith<$Res> implements $DashKpisCopyWith<$Res> {
  factory _$DashKpisCopyWith(_DashKpis value, $Res Function(_DashKpis) _then) = __$DashKpisCopyWithImpl;
@override @useResult
$Res call({
 int ingresosMinor, int ordenesEmitidas, int ticketPromedioMinor, int pasajeros, double? conversion, double? tasaCancelacion, int reembolsosMinor, double? ocupacionFutura, int vuelosAgotados, double? rechazoDePago
});




}
/// @nodoc
class __$DashKpisCopyWithImpl<$Res>
    implements _$DashKpisCopyWith<$Res> {
  __$DashKpisCopyWithImpl(this._self, this._then);

  final _DashKpis _self;
  final $Res Function(_DashKpis) _then;

/// Create a copy of DashKpis
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ingresosMinor = null,Object? ordenesEmitidas = null,Object? ticketPromedioMinor = null,Object? pasajeros = null,Object? conversion = freezed,Object? tasaCancelacion = freezed,Object? reembolsosMinor = null,Object? ocupacionFutura = freezed,Object? vuelosAgotados = null,Object? rechazoDePago = freezed,}) {
  return _then(_DashKpis(
ingresosMinor: null == ingresosMinor ? _self.ingresosMinor : ingresosMinor // ignore: cast_nullable_to_non_nullable
as int,ordenesEmitidas: null == ordenesEmitidas ? _self.ordenesEmitidas : ordenesEmitidas // ignore: cast_nullable_to_non_nullable
as int,ticketPromedioMinor: null == ticketPromedioMinor ? _self.ticketPromedioMinor : ticketPromedioMinor // ignore: cast_nullable_to_non_nullable
as int,pasajeros: null == pasajeros ? _self.pasajeros : pasajeros // ignore: cast_nullable_to_non_nullable
as int,conversion: freezed == conversion ? _self.conversion : conversion // ignore: cast_nullable_to_non_nullable
as double?,tasaCancelacion: freezed == tasaCancelacion ? _self.tasaCancelacion : tasaCancelacion // ignore: cast_nullable_to_non_nullable
as double?,reembolsosMinor: null == reembolsosMinor ? _self.reembolsosMinor : reembolsosMinor // ignore: cast_nullable_to_non_nullable
as int,ocupacionFutura: freezed == ocupacionFutura ? _self.ocupacionFutura : ocupacionFutura // ignore: cast_nullable_to_non_nullable
as double?,vuelosAgotados: null == vuelosAgotados ? _self.vuelosAgotados : vuelosAgotados // ignore: cast_nullable_to_non_nullable
as int,rechazoDePago: freezed == rechazoDePago ? _self.rechazoDePago : rechazoDePago // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$DashDia {

 String get fecha; int get ordenes; int get emitidas; int get ingresosMinor; int get ofertas; int get cancelaciones;
/// Create a copy of DashDia
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashDiaCopyWith<DashDia> get copyWith => _$DashDiaCopyWithImpl<DashDia>(this as DashDia, _$identity);

  /// Serializes this DashDia to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashDia;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashDia&&(identical(other.fecha, _this.fecha) || other.fecha == _this.fecha)&&(identical(other.ordenes, _this.ordenes) || other.ordenes == _this.ordenes)&&(identical(other.emitidas, _this.emitidas) || other.emitidas == _this.emitidas)&&(identical(other.ingresosMinor, _this.ingresosMinor) || other.ingresosMinor == _this.ingresosMinor)&&(identical(other.ofertas, _this.ofertas) || other.ofertas == _this.ofertas)&&(identical(other.cancelaciones, _this.cancelaciones) || other.cancelaciones == _this.cancelaciones));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashDia;
  return Object.hash(runtimeType,_this.fecha,_this.ordenes,_this.emitidas,_this.ingresosMinor,_this.ofertas,_this.cancelaciones);
}

@override
String toString() {
  final _this = this as DashDia;
  return 'DashDia(fecha: ${_this.fecha}, ordenes: ${_this.ordenes}, emitidas: ${_this.emitidas}, ingresosMinor: ${_this.ingresosMinor}, ofertas: ${_this.ofertas}, cancelaciones: ${_this.cancelaciones})';
}


}

/// @nodoc
abstract mixin class $DashDiaCopyWith<$Res>  {
  factory $DashDiaCopyWith(DashDia value, $Res Function(DashDia) _then) = _$DashDiaCopyWithImpl;
@useResult
$Res call({
 String fecha, int ordenes, int emitidas, int ingresosMinor, int ofertas, int cancelaciones
});




}
/// @nodoc
class _$DashDiaCopyWithImpl<$Res>
    implements $DashDiaCopyWith<$Res> {
  _$DashDiaCopyWithImpl(this._self, this._then);

  final DashDia _self;
  final $Res Function(DashDia) _then;

/// Create a copy of DashDia
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fecha = null,Object? ordenes = null,Object? emitidas = null,Object? ingresosMinor = null,Object? ofertas = null,Object? cancelaciones = null,}) {
  return _then(DashDia(
fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,ordenes: null == ordenes ? _self.ordenes : ordenes // ignore: cast_nullable_to_non_nullable
as int,emitidas: null == emitidas ? _self.emitidas : emitidas // ignore: cast_nullable_to_non_nullable
as int,ingresosMinor: null == ingresosMinor ? _self.ingresosMinor : ingresosMinor // ignore: cast_nullable_to_non_nullable
as int,ofertas: null == ofertas ? _self.ofertas : ofertas // ignore: cast_nullable_to_non_nullable
as int,cancelaciones: null == cancelaciones ? _self.cancelaciones : cancelaciones // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashDia].
extension DashDiaPatterns on DashDia {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashDia value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashDia() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashDia value)  $default,){
final _that = this;
switch (_that) {
case _DashDia():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashDia value)?  $default,){
final _that = this;
switch (_that) {
case _DashDia() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fecha,  int ordenes,  int emitidas,  int ingresosMinor,  int ofertas,  int cancelaciones)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashDia() when $default != null:
return $default(_that.fecha,_that.ordenes,_that.emitidas,_that.ingresosMinor,_that.ofertas,_that.cancelaciones);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fecha,  int ordenes,  int emitidas,  int ingresosMinor,  int ofertas,  int cancelaciones)  $default,) {final _that = this;
switch (_that) {
case _DashDia():
return $default(_that.fecha,_that.ordenes,_that.emitidas,_that.ingresosMinor,_that.ofertas,_that.cancelaciones);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fecha,  int ordenes,  int emitidas,  int ingresosMinor,  int ofertas,  int cancelaciones)?  $default,) {final _that = this;
switch (_that) {
case _DashDia() when $default != null:
return $default(_that.fecha,_that.ordenes,_that.emitidas,_that.ingresosMinor,_that.ofertas,_that.cancelaciones);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashDia implements DashDia {
  const _DashDia({required this.fecha, this.ordenes = 0, this.emitidas = 0, this.ingresosMinor = 0, this.ofertas = 0, this.cancelaciones = 0});
  factory _DashDia.fromJson(Map<String, dynamic> json) => _$DashDiaFromJson(json);

@override final  String fecha;
@override@JsonKey() final  int ordenes;
@override@JsonKey() final  int emitidas;
@override@JsonKey() final  int ingresosMinor;
@override@JsonKey() final  int ofertas;
@override@JsonKey() final  int cancelaciones;

/// Create a copy of DashDia
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashDiaCopyWith<_DashDia> get copyWith => __$DashDiaCopyWithImpl<_DashDia>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashDiaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashDia&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.ordenes, ordenes) || other.ordenes == ordenes)&&(identical(other.emitidas, emitidas) || other.emitidas == emitidas)&&(identical(other.ingresosMinor, ingresosMinor) || other.ingresosMinor == ingresosMinor)&&(identical(other.ofertas, ofertas) || other.ofertas == ofertas)&&(identical(other.cancelaciones, cancelaciones) || other.cancelaciones == cancelaciones));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fecha,ordenes,emitidas,ingresosMinor,ofertas,cancelaciones);
}

@override
String toString() {
    return 'DashDia(fecha: $fecha, ordenes: $ordenes, emitidas: $emitidas, ingresosMinor: $ingresosMinor, ofertas: $ofertas, cancelaciones: $cancelaciones)';
}


}

/// @nodoc
abstract mixin class _$DashDiaCopyWith<$Res> implements $DashDiaCopyWith<$Res> {
  factory _$DashDiaCopyWith(_DashDia value, $Res Function(_DashDia) _then) = __$DashDiaCopyWithImpl;
@override @useResult
$Res call({
 String fecha, int ordenes, int emitidas, int ingresosMinor, int ofertas, int cancelaciones
});




}
/// @nodoc
class __$DashDiaCopyWithImpl<$Res>
    implements _$DashDiaCopyWith<$Res> {
  __$DashDiaCopyWithImpl(this._self, this._then);

  final _DashDia _self;
  final $Res Function(_DashDia) _then;

/// Create a copy of DashDia
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fecha = null,Object? ordenes = null,Object? emitidas = null,Object? ingresosMinor = null,Object? ofertas = null,Object? cancelaciones = null,}) {
  return _then(_DashDia(
fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,ordenes: null == ordenes ? _self.ordenes : ordenes // ignore: cast_nullable_to_non_nullable
as int,emitidas: null == emitidas ? _self.emitidas : emitidas // ignore: cast_nullable_to_non_nullable
as int,ingresosMinor: null == ingresosMinor ? _self.ingresosMinor : ingresosMinor // ignore: cast_nullable_to_non_nullable
as int,ofertas: null == ofertas ? _self.ofertas : ofertas // ignore: cast_nullable_to_non_nullable
as int,cancelaciones: null == cancelaciones ? _self.cancelaciones : cancelaciones // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DashEtapa {

 String get etapa; int get valor;
/// Create a copy of DashEtapa
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashEtapaCopyWith<DashEtapa> get copyWith => _$DashEtapaCopyWithImpl<DashEtapa>(this as DashEtapa, _$identity);

  /// Serializes this DashEtapa to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashEtapa;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashEtapa&&(identical(other.etapa, _this.etapa) || other.etapa == _this.etapa)&&(identical(other.valor, _this.valor) || other.valor == _this.valor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashEtapa;
  return Object.hash(runtimeType,_this.etapa,_this.valor);
}

@override
String toString() {
  final _this = this as DashEtapa;
  return 'DashEtapa(etapa: ${_this.etapa}, valor: ${_this.valor})';
}


}

/// @nodoc
abstract mixin class $DashEtapaCopyWith<$Res>  {
  factory $DashEtapaCopyWith(DashEtapa value, $Res Function(DashEtapa) _then) = _$DashEtapaCopyWithImpl;
@useResult
$Res call({
 String etapa, int valor
});




}
/// @nodoc
class _$DashEtapaCopyWithImpl<$Res>
    implements $DashEtapaCopyWith<$Res> {
  _$DashEtapaCopyWithImpl(this._self, this._then);

  final DashEtapa _self;
  final $Res Function(DashEtapa) _then;

/// Create a copy of DashEtapa
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? etapa = null,Object? valor = null,}) {
  return _then(DashEtapa(
etapa: null == etapa ? _self.etapa : etapa // ignore: cast_nullable_to_non_nullable
as String,valor: null == valor ? _self.valor : valor // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashEtapa].
extension DashEtapaPatterns on DashEtapa {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashEtapa value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashEtapa() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashEtapa value)  $default,){
final _that = this;
switch (_that) {
case _DashEtapa():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashEtapa value)?  $default,){
final _that = this;
switch (_that) {
case _DashEtapa() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String etapa,  int valor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashEtapa() when $default != null:
return $default(_that.etapa,_that.valor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String etapa,  int valor)  $default,) {final _that = this;
switch (_that) {
case _DashEtapa():
return $default(_that.etapa,_that.valor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String etapa,  int valor)?  $default,) {final _that = this;
switch (_that) {
case _DashEtapa() when $default != null:
return $default(_that.etapa,_that.valor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashEtapa implements DashEtapa {
  const _DashEtapa({required this.etapa, this.valor = 0});
  factory _DashEtapa.fromJson(Map<String, dynamic> json) => _$DashEtapaFromJson(json);

@override final  String etapa;
@override@JsonKey() final  int valor;

/// Create a copy of DashEtapa
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashEtapaCopyWith<_DashEtapa> get copyWith => __$DashEtapaCopyWithImpl<_DashEtapa>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashEtapaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashEtapa&&(identical(other.etapa, etapa) || other.etapa == etapa)&&(identical(other.valor, valor) || other.valor == valor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,etapa,valor);
}

@override
String toString() {
    return 'DashEtapa(etapa: $etapa, valor: $valor)';
}


}

/// @nodoc
abstract mixin class _$DashEtapaCopyWith<$Res> implements $DashEtapaCopyWith<$Res> {
  factory _$DashEtapaCopyWith(_DashEtapa value, $Res Function(_DashEtapa) _then) = __$DashEtapaCopyWithImpl;
@override @useResult
$Res call({
 String etapa, int valor
});




}
/// @nodoc
class __$DashEtapaCopyWithImpl<$Res>
    implements _$DashEtapaCopyWith<$Res> {
  __$DashEtapaCopyWithImpl(this._self, this._then);

  final _DashEtapa _self;
  final $Res Function(_DashEtapa) _then;

/// Create a copy of DashEtapa
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? etapa = null,Object? valor = null,}) {
  return _then(_DashEtapa(
etapa: null == etapa ? _self.etapa : etapa // ignore: cast_nullable_to_non_nullable
as String,valor: null == valor ? _self.valor : valor // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DashRuta {

 String get ruta; int get reservas; int get canceladas; double get ingresos;
/// Create a copy of DashRuta
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashRutaCopyWith<DashRuta> get copyWith => _$DashRutaCopyWithImpl<DashRuta>(this as DashRuta, _$identity);

  /// Serializes this DashRuta to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashRuta;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashRuta&&(identical(other.ruta, _this.ruta) || other.ruta == _this.ruta)&&(identical(other.reservas, _this.reservas) || other.reservas == _this.reservas)&&(identical(other.canceladas, _this.canceladas) || other.canceladas == _this.canceladas)&&(identical(other.ingresos, _this.ingresos) || other.ingresos == _this.ingresos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashRuta;
  return Object.hash(runtimeType,_this.ruta,_this.reservas,_this.canceladas,_this.ingresos);
}

@override
String toString() {
  final _this = this as DashRuta;
  return 'DashRuta(ruta: ${_this.ruta}, reservas: ${_this.reservas}, canceladas: ${_this.canceladas}, ingresos: ${_this.ingresos})';
}


}

/// @nodoc
abstract mixin class $DashRutaCopyWith<$Res>  {
  factory $DashRutaCopyWith(DashRuta value, $Res Function(DashRuta) _then) = _$DashRutaCopyWithImpl;
@useResult
$Res call({
 String ruta, int reservas, int canceladas, double ingresos
});




}
/// @nodoc
class _$DashRutaCopyWithImpl<$Res>
    implements $DashRutaCopyWith<$Res> {
  _$DashRutaCopyWithImpl(this._self, this._then);

  final DashRuta _self;
  final $Res Function(DashRuta) _then;

/// Create a copy of DashRuta
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ruta = null,Object? reservas = null,Object? canceladas = null,Object? ingresos = null,}) {
  return _then(DashRuta(
ruta: null == ruta ? _self.ruta : ruta // ignore: cast_nullable_to_non_nullable
as String,reservas: null == reservas ? _self.reservas : reservas // ignore: cast_nullable_to_non_nullable
as int,canceladas: null == canceladas ? _self.canceladas : canceladas // ignore: cast_nullable_to_non_nullable
as int,ingresos: null == ingresos ? _self.ingresos : ingresos // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [DashRuta].
extension DashRutaPatterns on DashRuta {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashRuta value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashRuta() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashRuta value)  $default,){
final _that = this;
switch (_that) {
case _DashRuta():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashRuta value)?  $default,){
final _that = this;
switch (_that) {
case _DashRuta() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ruta,  int reservas,  int canceladas,  double ingresos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashRuta() when $default != null:
return $default(_that.ruta,_that.reservas,_that.canceladas,_that.ingresos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ruta,  int reservas,  int canceladas,  double ingresos)  $default,) {final _that = this;
switch (_that) {
case _DashRuta():
return $default(_that.ruta,_that.reservas,_that.canceladas,_that.ingresos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ruta,  int reservas,  int canceladas,  double ingresos)?  $default,) {final _that = this;
switch (_that) {
case _DashRuta() when $default != null:
return $default(_that.ruta,_that.reservas,_that.canceladas,_that.ingresos);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashRuta implements DashRuta {
  const _DashRuta({required this.ruta, this.reservas = 0, this.canceladas = 0, this.ingresos = 0});
  factory _DashRuta.fromJson(Map<String, dynamic> json) => _$DashRutaFromJson(json);

@override final  String ruta;
@override@JsonKey() final  int reservas;
@override@JsonKey() final  int canceladas;
@override@JsonKey() final  double ingresos;

/// Create a copy of DashRuta
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashRutaCopyWith<_DashRuta> get copyWith => __$DashRutaCopyWithImpl<_DashRuta>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashRutaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashRuta&&(identical(other.ruta, ruta) || other.ruta == ruta)&&(identical(other.reservas, reservas) || other.reservas == reservas)&&(identical(other.canceladas, canceladas) || other.canceladas == canceladas)&&(identical(other.ingresos, ingresos) || other.ingresos == ingresos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ruta,reservas,canceladas,ingresos);
}

@override
String toString() {
    return 'DashRuta(ruta: $ruta, reservas: $reservas, canceladas: $canceladas, ingresos: $ingresos)';
}


}

/// @nodoc
abstract mixin class _$DashRutaCopyWith<$Res> implements $DashRutaCopyWith<$Res> {
  factory _$DashRutaCopyWith(_DashRuta value, $Res Function(_DashRuta) _then) = __$DashRutaCopyWithImpl;
@override @useResult
$Res call({
 String ruta, int reservas, int canceladas, double ingresos
});




}
/// @nodoc
class __$DashRutaCopyWithImpl<$Res>
    implements _$DashRutaCopyWith<$Res> {
  __$DashRutaCopyWithImpl(this._self, this._then);

  final _DashRuta _self;
  final $Res Function(_DashRuta) _then;

/// Create a copy of DashRuta
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ruta = null,Object? reservas = null,Object? canceladas = null,Object? ingresos = null,}) {
  return _then(_DashRuta(
ruta: null == ruta ? _self.ruta : ruta // ignore: cast_nullable_to_non_nullable
as String,reservas: null == reservas ? _self.reservas : reservas // ignore: cast_nullable_to_non_nullable
as int,canceladas: null == canceladas ? _self.canceladas : canceladas // ignore: cast_nullable_to_non_nullable
as int,ingresos: null == ingresos ? _self.ingresos : ingresos // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$DashOcupacion {

 String get ruta; int get vuelos; int get capacidad; int get libres; int get agotados; double get ocupacion;
/// Create a copy of DashOcupacion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashOcupacionCopyWith<DashOcupacion> get copyWith => _$DashOcupacionCopyWithImpl<DashOcupacion>(this as DashOcupacion, _$identity);

  /// Serializes this DashOcupacion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashOcupacion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashOcupacion&&(identical(other.ruta, _this.ruta) || other.ruta == _this.ruta)&&(identical(other.vuelos, _this.vuelos) || other.vuelos == _this.vuelos)&&(identical(other.capacidad, _this.capacidad) || other.capacidad == _this.capacidad)&&(identical(other.libres, _this.libres) || other.libres == _this.libres)&&(identical(other.agotados, _this.agotados) || other.agotados == _this.agotados)&&(identical(other.ocupacion, _this.ocupacion) || other.ocupacion == _this.ocupacion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashOcupacion;
  return Object.hash(runtimeType,_this.ruta,_this.vuelos,_this.capacidad,_this.libres,_this.agotados,_this.ocupacion);
}

@override
String toString() {
  final _this = this as DashOcupacion;
  return 'DashOcupacion(ruta: ${_this.ruta}, vuelos: ${_this.vuelos}, capacidad: ${_this.capacidad}, libres: ${_this.libres}, agotados: ${_this.agotados}, ocupacion: ${_this.ocupacion})';
}


}

/// @nodoc
abstract mixin class $DashOcupacionCopyWith<$Res>  {
  factory $DashOcupacionCopyWith(DashOcupacion value, $Res Function(DashOcupacion) _then) = _$DashOcupacionCopyWithImpl;
@useResult
$Res call({
 String ruta, int vuelos, int capacidad, int libres, int agotados, double ocupacion
});




}
/// @nodoc
class _$DashOcupacionCopyWithImpl<$Res>
    implements $DashOcupacionCopyWith<$Res> {
  _$DashOcupacionCopyWithImpl(this._self, this._then);

  final DashOcupacion _self;
  final $Res Function(DashOcupacion) _then;

/// Create a copy of DashOcupacion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ruta = null,Object? vuelos = null,Object? capacidad = null,Object? libres = null,Object? agotados = null,Object? ocupacion = null,}) {
  return _then(DashOcupacion(
ruta: null == ruta ? _self.ruta : ruta // ignore: cast_nullable_to_non_nullable
as String,vuelos: null == vuelos ? _self.vuelos : vuelos // ignore: cast_nullable_to_non_nullable
as int,capacidad: null == capacidad ? _self.capacidad : capacidad // ignore: cast_nullable_to_non_nullable
as int,libres: null == libres ? _self.libres : libres // ignore: cast_nullable_to_non_nullable
as int,agotados: null == agotados ? _self.agotados : agotados // ignore: cast_nullable_to_non_nullable
as int,ocupacion: null == ocupacion ? _self.ocupacion : ocupacion // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [DashOcupacion].
extension DashOcupacionPatterns on DashOcupacion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashOcupacion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashOcupacion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashOcupacion value)  $default,){
final _that = this;
switch (_that) {
case _DashOcupacion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashOcupacion value)?  $default,){
final _that = this;
switch (_that) {
case _DashOcupacion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ruta,  int vuelos,  int capacidad,  int libres,  int agotados,  double ocupacion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashOcupacion() when $default != null:
return $default(_that.ruta,_that.vuelos,_that.capacidad,_that.libres,_that.agotados,_that.ocupacion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ruta,  int vuelos,  int capacidad,  int libres,  int agotados,  double ocupacion)  $default,) {final _that = this;
switch (_that) {
case _DashOcupacion():
return $default(_that.ruta,_that.vuelos,_that.capacidad,_that.libres,_that.agotados,_that.ocupacion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ruta,  int vuelos,  int capacidad,  int libres,  int agotados,  double ocupacion)?  $default,) {final _that = this;
switch (_that) {
case _DashOcupacion() when $default != null:
return $default(_that.ruta,_that.vuelos,_that.capacidad,_that.libres,_that.agotados,_that.ocupacion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashOcupacion implements DashOcupacion {
  const _DashOcupacion({required this.ruta, this.vuelos = 0, this.capacidad = 0, this.libres = 0, this.agotados = 0, this.ocupacion = 0});
  factory _DashOcupacion.fromJson(Map<String, dynamic> json) => _$DashOcupacionFromJson(json);

@override final  String ruta;
@override@JsonKey() final  int vuelos;
@override@JsonKey() final  int capacidad;
@override@JsonKey() final  int libres;
@override@JsonKey() final  int agotados;
@override@JsonKey() final  double ocupacion;

/// Create a copy of DashOcupacion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashOcupacionCopyWith<_DashOcupacion> get copyWith => __$DashOcupacionCopyWithImpl<_DashOcupacion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashOcupacionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashOcupacion&&(identical(other.ruta, ruta) || other.ruta == ruta)&&(identical(other.vuelos, vuelos) || other.vuelos == vuelos)&&(identical(other.capacidad, capacidad) || other.capacidad == capacidad)&&(identical(other.libres, libres) || other.libres == libres)&&(identical(other.agotados, agotados) || other.agotados == agotados)&&(identical(other.ocupacion, ocupacion) || other.ocupacion == ocupacion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ruta,vuelos,capacidad,libres,agotados,ocupacion);
}

@override
String toString() {
    return 'DashOcupacion(ruta: $ruta, vuelos: $vuelos, capacidad: $capacidad, libres: $libres, agotados: $agotados, ocupacion: $ocupacion)';
}


}

/// @nodoc
abstract mixin class _$DashOcupacionCopyWith<$Res> implements $DashOcupacionCopyWith<$Res> {
  factory _$DashOcupacionCopyWith(_DashOcupacion value, $Res Function(_DashOcupacion) _then) = __$DashOcupacionCopyWithImpl;
@override @useResult
$Res call({
 String ruta, int vuelos, int capacidad, int libres, int agotados, double ocupacion
});




}
/// @nodoc
class __$DashOcupacionCopyWithImpl<$Res>
    implements _$DashOcupacionCopyWith<$Res> {
  __$DashOcupacionCopyWithImpl(this._self, this._then);

  final _DashOcupacion _self;
  final $Res Function(_DashOcupacion) _then;

/// Create a copy of DashOcupacion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ruta = null,Object? vuelos = null,Object? capacidad = null,Object? libres = null,Object? agotados = null,Object? ocupacion = null,}) {
  return _then(_DashOcupacion(
ruta: null == ruta ? _self.ruta : ruta // ignore: cast_nullable_to_non_nullable
as String,vuelos: null == vuelos ? _self.vuelos : vuelos // ignore: cast_nullable_to_non_nullable
as int,capacidad: null == capacidad ? _self.capacidad : capacidad // ignore: cast_nullable_to_non_nullable
as int,libres: null == libres ? _self.libres : libres // ignore: cast_nullable_to_non_nullable
as int,agotados: null == agotados ? _self.agotados : agotados // ignore: cast_nullable_to_non_nullable
as int,ocupacion: null == ocupacion ? _self.ocupacion : ocupacion // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$DashPosventa {

 int get maletasExtra; int get ingresosEquipajeMinor; int get cambiosDeFecha; int get cancelaciones; int get checkIns;
/// Create a copy of DashPosventa
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashPosventaCopyWith<DashPosventa> get copyWith => _$DashPosventaCopyWithImpl<DashPosventa>(this as DashPosventa, _$identity);

  /// Serializes this DashPosventa to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashPosventa;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashPosventa&&(identical(other.maletasExtra, _this.maletasExtra) || other.maletasExtra == _this.maletasExtra)&&(identical(other.ingresosEquipajeMinor, _this.ingresosEquipajeMinor) || other.ingresosEquipajeMinor == _this.ingresosEquipajeMinor)&&(identical(other.cambiosDeFecha, _this.cambiosDeFecha) || other.cambiosDeFecha == _this.cambiosDeFecha)&&(identical(other.cancelaciones, _this.cancelaciones) || other.cancelaciones == _this.cancelaciones)&&(identical(other.checkIns, _this.checkIns) || other.checkIns == _this.checkIns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashPosventa;
  return Object.hash(runtimeType,_this.maletasExtra,_this.ingresosEquipajeMinor,_this.cambiosDeFecha,_this.cancelaciones,_this.checkIns);
}

@override
String toString() {
  final _this = this as DashPosventa;
  return 'DashPosventa(maletasExtra: ${_this.maletasExtra}, ingresosEquipajeMinor: ${_this.ingresosEquipajeMinor}, cambiosDeFecha: ${_this.cambiosDeFecha}, cancelaciones: ${_this.cancelaciones}, checkIns: ${_this.checkIns})';
}


}

/// @nodoc
abstract mixin class $DashPosventaCopyWith<$Res>  {
  factory $DashPosventaCopyWith(DashPosventa value, $Res Function(DashPosventa) _then) = _$DashPosventaCopyWithImpl;
@useResult
$Res call({
 int maletasExtra, int ingresosEquipajeMinor, int cambiosDeFecha, int cancelaciones, int checkIns
});




}
/// @nodoc
class _$DashPosventaCopyWithImpl<$Res>
    implements $DashPosventaCopyWith<$Res> {
  _$DashPosventaCopyWithImpl(this._self, this._then);

  final DashPosventa _self;
  final $Res Function(DashPosventa) _then;

/// Create a copy of DashPosventa
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maletasExtra = null,Object? ingresosEquipajeMinor = null,Object? cambiosDeFecha = null,Object? cancelaciones = null,Object? checkIns = null,}) {
  return _then(DashPosventa(
maletasExtra: null == maletasExtra ? _self.maletasExtra : maletasExtra // ignore: cast_nullable_to_non_nullable
as int,ingresosEquipajeMinor: null == ingresosEquipajeMinor ? _self.ingresosEquipajeMinor : ingresosEquipajeMinor // ignore: cast_nullable_to_non_nullable
as int,cambiosDeFecha: null == cambiosDeFecha ? _self.cambiosDeFecha : cambiosDeFecha // ignore: cast_nullable_to_non_nullable
as int,cancelaciones: null == cancelaciones ? _self.cancelaciones : cancelaciones // ignore: cast_nullable_to_non_nullable
as int,checkIns: null == checkIns ? _self.checkIns : checkIns // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashPosventa].
extension DashPosventaPatterns on DashPosventa {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashPosventa value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashPosventa() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashPosventa value)  $default,){
final _that = this;
switch (_that) {
case _DashPosventa():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashPosventa value)?  $default,){
final _that = this;
switch (_that) {
case _DashPosventa() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int maletasExtra,  int ingresosEquipajeMinor,  int cambiosDeFecha,  int cancelaciones,  int checkIns)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashPosventa() when $default != null:
return $default(_that.maletasExtra,_that.ingresosEquipajeMinor,_that.cambiosDeFecha,_that.cancelaciones,_that.checkIns);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int maletasExtra,  int ingresosEquipajeMinor,  int cambiosDeFecha,  int cancelaciones,  int checkIns)  $default,) {final _that = this;
switch (_that) {
case _DashPosventa():
return $default(_that.maletasExtra,_that.ingresosEquipajeMinor,_that.cambiosDeFecha,_that.cancelaciones,_that.checkIns);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int maletasExtra,  int ingresosEquipajeMinor,  int cambiosDeFecha,  int cancelaciones,  int checkIns)?  $default,) {final _that = this;
switch (_that) {
case _DashPosventa() when $default != null:
return $default(_that.maletasExtra,_that.ingresosEquipajeMinor,_that.cambiosDeFecha,_that.cancelaciones,_that.checkIns);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashPosventa implements DashPosventa {
  const _DashPosventa({this.maletasExtra = 0, this.ingresosEquipajeMinor = 0, this.cambiosDeFecha = 0, this.cancelaciones = 0, this.checkIns = 0});
  factory _DashPosventa.fromJson(Map<String, dynamic> json) => _$DashPosventaFromJson(json);

@override@JsonKey() final  int maletasExtra;
@override@JsonKey() final  int ingresosEquipajeMinor;
@override@JsonKey() final  int cambiosDeFecha;
@override@JsonKey() final  int cancelaciones;
@override@JsonKey() final  int checkIns;

/// Create a copy of DashPosventa
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashPosventaCopyWith<_DashPosventa> get copyWith => __$DashPosventaCopyWithImpl<_DashPosventa>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashPosventaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashPosventa&&(identical(other.maletasExtra, maletasExtra) || other.maletasExtra == maletasExtra)&&(identical(other.ingresosEquipajeMinor, ingresosEquipajeMinor) || other.ingresosEquipajeMinor == ingresosEquipajeMinor)&&(identical(other.cambiosDeFecha, cambiosDeFecha) || other.cambiosDeFecha == cambiosDeFecha)&&(identical(other.cancelaciones, cancelaciones) || other.cancelaciones == cancelaciones)&&(identical(other.checkIns, checkIns) || other.checkIns == checkIns));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,maletasExtra,ingresosEquipajeMinor,cambiosDeFecha,cancelaciones,checkIns);
}

@override
String toString() {
    return 'DashPosventa(maletasExtra: $maletasExtra, ingresosEquipajeMinor: $ingresosEquipajeMinor, cambiosDeFecha: $cambiosDeFecha, cancelaciones: $cancelaciones, checkIns: $checkIns)';
}


}

/// @nodoc
abstract mixin class _$DashPosventaCopyWith<$Res> implements $DashPosventaCopyWith<$Res> {
  factory _$DashPosventaCopyWith(_DashPosventa value, $Res Function(_DashPosventa) _then) = __$DashPosventaCopyWithImpl;
@override @useResult
$Res call({
 int maletasExtra, int ingresosEquipajeMinor, int cambiosDeFecha, int cancelaciones, int checkIns
});




}
/// @nodoc
class __$DashPosventaCopyWithImpl<$Res>
    implements _$DashPosventaCopyWith<$Res> {
  __$DashPosventaCopyWithImpl(this._self, this._then);

  final _DashPosventa _self;
  final $Res Function(_DashPosventa) _then;

/// Create a copy of DashPosventa
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maletasExtra = null,Object? ingresosEquipajeMinor = null,Object? cambiosDeFecha = null,Object? cancelaciones = null,Object? checkIns = null,}) {
  return _then(_DashPosventa(
maletasExtra: null == maletasExtra ? _self.maletasExtra : maletasExtra // ignore: cast_nullable_to_non_nullable
as int,ingresosEquipajeMinor: null == ingresosEquipajeMinor ? _self.ingresosEquipajeMinor : ingresosEquipajeMinor // ignore: cast_nullable_to_non_nullable
as int,cambiosDeFecha: null == cambiosDeFecha ? _self.cambiosDeFecha : cambiosDeFecha // ignore: cast_nullable_to_non_nullable
as int,cancelaciones: null == cancelaciones ? _self.cancelaciones : cancelaciones // ignore: cast_nullable_to_non_nullable
as int,checkIns: null == checkIns ? _self.checkIns : checkIns // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DashWebhooks {

 int get entregasPendientes; int get entregasEntregadas; int get entregasMuertas;
/// Create a copy of DashWebhooks
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashWebhooksCopyWith<DashWebhooks> get copyWith => _$DashWebhooksCopyWithImpl<DashWebhooks>(this as DashWebhooks, _$identity);

  /// Serializes this DashWebhooks to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashWebhooks;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashWebhooks&&(identical(other.entregasPendientes, _this.entregasPendientes) || other.entregasPendientes == _this.entregasPendientes)&&(identical(other.entregasEntregadas, _this.entregasEntregadas) || other.entregasEntregadas == _this.entregasEntregadas)&&(identical(other.entregasMuertas, _this.entregasMuertas) || other.entregasMuertas == _this.entregasMuertas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashWebhooks;
  return Object.hash(runtimeType,_this.entregasPendientes,_this.entregasEntregadas,_this.entregasMuertas);
}

@override
String toString() {
  final _this = this as DashWebhooks;
  return 'DashWebhooks(entregasPendientes: ${_this.entregasPendientes}, entregasEntregadas: ${_this.entregasEntregadas}, entregasMuertas: ${_this.entregasMuertas})';
}


}

/// @nodoc
abstract mixin class $DashWebhooksCopyWith<$Res>  {
  factory $DashWebhooksCopyWith(DashWebhooks value, $Res Function(DashWebhooks) _then) = _$DashWebhooksCopyWithImpl;
@useResult
$Res call({
 int entregasPendientes, int entregasEntregadas, int entregasMuertas
});




}
/// @nodoc
class _$DashWebhooksCopyWithImpl<$Res>
    implements $DashWebhooksCopyWith<$Res> {
  _$DashWebhooksCopyWithImpl(this._self, this._then);

  final DashWebhooks _self;
  final $Res Function(DashWebhooks) _then;

/// Create a copy of DashWebhooks
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entregasPendientes = null,Object? entregasEntregadas = null,Object? entregasMuertas = null,}) {
  return _then(DashWebhooks(
entregasPendientes: null == entregasPendientes ? _self.entregasPendientes : entregasPendientes // ignore: cast_nullable_to_non_nullable
as int,entregasEntregadas: null == entregasEntregadas ? _self.entregasEntregadas : entregasEntregadas // ignore: cast_nullable_to_non_nullable
as int,entregasMuertas: null == entregasMuertas ? _self.entregasMuertas : entregasMuertas // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashWebhooks].
extension DashWebhooksPatterns on DashWebhooks {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashWebhooks value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashWebhooks() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashWebhooks value)  $default,){
final _that = this;
switch (_that) {
case _DashWebhooks():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashWebhooks value)?  $default,){
final _that = this;
switch (_that) {
case _DashWebhooks() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int entregasPendientes,  int entregasEntregadas,  int entregasMuertas)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashWebhooks() when $default != null:
return $default(_that.entregasPendientes,_that.entregasEntregadas,_that.entregasMuertas);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int entregasPendientes,  int entregasEntregadas,  int entregasMuertas)  $default,) {final _that = this;
switch (_that) {
case _DashWebhooks():
return $default(_that.entregasPendientes,_that.entregasEntregadas,_that.entregasMuertas);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int entregasPendientes,  int entregasEntregadas,  int entregasMuertas)?  $default,) {final _that = this;
switch (_that) {
case _DashWebhooks() when $default != null:
return $default(_that.entregasPendientes,_that.entregasEntregadas,_that.entregasMuertas);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashWebhooks implements DashWebhooks {
  const _DashWebhooks({this.entregasPendientes = 0, this.entregasEntregadas = 0, this.entregasMuertas = 0});
  factory _DashWebhooks.fromJson(Map<String, dynamic> json) => _$DashWebhooksFromJson(json);

@override@JsonKey() final  int entregasPendientes;
@override@JsonKey() final  int entregasEntregadas;
@override@JsonKey() final  int entregasMuertas;

/// Create a copy of DashWebhooks
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashWebhooksCopyWith<_DashWebhooks> get copyWith => __$DashWebhooksCopyWithImpl<_DashWebhooks>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashWebhooksToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashWebhooks&&(identical(other.entregasPendientes, entregasPendientes) || other.entregasPendientes == entregasPendientes)&&(identical(other.entregasEntregadas, entregasEntregadas) || other.entregasEntregadas == entregasEntregadas)&&(identical(other.entregasMuertas, entregasMuertas) || other.entregasMuertas == entregasMuertas));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,entregasPendientes,entregasEntregadas,entregasMuertas);
}

@override
String toString() {
    return 'DashWebhooks(entregasPendientes: $entregasPendientes, entregasEntregadas: $entregasEntregadas, entregasMuertas: $entregasMuertas)';
}


}

/// @nodoc
abstract mixin class _$DashWebhooksCopyWith<$Res> implements $DashWebhooksCopyWith<$Res> {
  factory _$DashWebhooksCopyWith(_DashWebhooks value, $Res Function(_DashWebhooks) _then) = __$DashWebhooksCopyWithImpl;
@override @useResult
$Res call({
 int entregasPendientes, int entregasEntregadas, int entregasMuertas
});




}
/// @nodoc
class __$DashWebhooksCopyWithImpl<$Res>
    implements _$DashWebhooksCopyWith<$Res> {
  __$DashWebhooksCopyWithImpl(this._self, this._then);

  final _DashWebhooks _self;
  final $Res Function(_DashWebhooks) _then;

/// Create a copy of DashWebhooks
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entregasPendientes = null,Object? entregasEntregadas = null,Object? entregasMuertas = null,}) {
  return _then(_DashWebhooks(
entregasPendientes: null == entregasPendientes ? _self.entregasPendientes : entregasPendientes // ignore: cast_nullable_to_non_nullable
as int,entregasEntregadas: null == entregasEntregadas ? _self.entregasEntregadas : entregasEntregadas // ignore: cast_nullable_to_non_nullable
as int,entregasMuertas: null == entregasMuertas ? _self.entregasMuertas : entregasMuertas // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$AdminDashboard {

 int get dias; String get moneda; String get generadoEn; String get desde; String get hasta; DashKpis get kpis; List<DashDia> get serie; List<DashEtapa> get embudo; Map<String, int> get ordenesPorEstado; Map<String, int> get pagosPorEstado; Map<String, int> get ofertasPorEstado; Map<String, int> get notificacionesPorEstado; Map<String, int> get pasajerosPorTipo; List<DashRuta> get topRutas; List<DashOcupacion> get ocupacionPorRuta; DashPosventa get posventa; DashWebhooks get webhooks;
/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminDashboardCopyWith<AdminDashboard> get copyWith => _$AdminDashboardCopyWithImpl<AdminDashboard>(this as AdminDashboard, _$identity);

  /// Serializes this AdminDashboard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminDashboard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminDashboard&&(identical(other.dias, _this.dias) || other.dias == _this.dias)&&(identical(other.moneda, _this.moneda) || other.moneda == _this.moneda)&&(identical(other.generadoEn, _this.generadoEn) || other.generadoEn == _this.generadoEn)&&(identical(other.desde, _this.desde) || other.desde == _this.desde)&&(identical(other.hasta, _this.hasta) || other.hasta == _this.hasta)&&(identical(other.kpis, _this.kpis) || other.kpis == _this.kpis)&&const DeepCollectionEquality().equals(other.serie, _this.serie)&&const DeepCollectionEquality().equals(other.embudo, _this.embudo)&&const DeepCollectionEquality().equals(other.ordenesPorEstado, _this.ordenesPorEstado)&&const DeepCollectionEquality().equals(other.pagosPorEstado, _this.pagosPorEstado)&&const DeepCollectionEquality().equals(other.ofertasPorEstado, _this.ofertasPorEstado)&&const DeepCollectionEquality().equals(other.notificacionesPorEstado, _this.notificacionesPorEstado)&&const DeepCollectionEquality().equals(other.pasajerosPorTipo, _this.pasajerosPorTipo)&&const DeepCollectionEquality().equals(other.topRutas, _this.topRutas)&&const DeepCollectionEquality().equals(other.ocupacionPorRuta, _this.ocupacionPorRuta)&&(identical(other.posventa, _this.posventa) || other.posventa == _this.posventa)&&(identical(other.webhooks, _this.webhooks) || other.webhooks == _this.webhooks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminDashboard;
  return Object.hash(runtimeType,_this.dias,_this.moneda,_this.generadoEn,_this.desde,_this.hasta,_this.kpis,const DeepCollectionEquality().hash(_this.serie),const DeepCollectionEquality().hash(_this.embudo),const DeepCollectionEquality().hash(_this.ordenesPorEstado),const DeepCollectionEquality().hash(_this.pagosPorEstado),const DeepCollectionEquality().hash(_this.ofertasPorEstado),const DeepCollectionEquality().hash(_this.notificacionesPorEstado),const DeepCollectionEquality().hash(_this.pasajerosPorTipo),const DeepCollectionEquality().hash(_this.topRutas),const DeepCollectionEquality().hash(_this.ocupacionPorRuta),_this.posventa,_this.webhooks);
}

@override
String toString() {
  final _this = this as AdminDashboard;
  return 'AdminDashboard(dias: ${_this.dias}, moneda: ${_this.moneda}, generadoEn: ${_this.generadoEn}, desde: ${_this.desde}, hasta: ${_this.hasta}, kpis: ${_this.kpis}, serie: ${_this.serie}, embudo: ${_this.embudo}, ordenesPorEstado: ${_this.ordenesPorEstado}, pagosPorEstado: ${_this.pagosPorEstado}, ofertasPorEstado: ${_this.ofertasPorEstado}, notificacionesPorEstado: ${_this.notificacionesPorEstado}, pasajerosPorTipo: ${_this.pasajerosPorTipo}, topRutas: ${_this.topRutas}, ocupacionPorRuta: ${_this.ocupacionPorRuta}, posventa: ${_this.posventa}, webhooks: ${_this.webhooks})';
}


}

/// @nodoc
abstract mixin class $AdminDashboardCopyWith<$Res>  {
  factory $AdminDashboardCopyWith(AdminDashboard value, $Res Function(AdminDashboard) _then) = _$AdminDashboardCopyWithImpl;
@useResult
$Res call({
 int dias, String moneda, String generadoEn, String desde, String hasta, DashKpis kpis, List<DashDia> serie, List<DashEtapa> embudo, Map<String, int> ordenesPorEstado, Map<String, int> pagosPorEstado, Map<String, int> ofertasPorEstado, Map<String, int> notificacionesPorEstado, Map<String, int> pasajerosPorTipo, List<DashRuta> topRutas, List<DashOcupacion> ocupacionPorRuta, DashPosventa posventa, DashWebhooks webhooks
});


$DashKpisCopyWith<$Res> get kpis;$DashPosventaCopyWith<$Res> get posventa;$DashWebhooksCopyWith<$Res> get webhooks;

}
/// @nodoc
class _$AdminDashboardCopyWithImpl<$Res>
    implements $AdminDashboardCopyWith<$Res> {
  _$AdminDashboardCopyWithImpl(this._self, this._then);

  final AdminDashboard _self;
  final $Res Function(AdminDashboard) _then;

/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dias = null,Object? moneda = null,Object? generadoEn = null,Object? desde = null,Object? hasta = null,Object? kpis = null,Object? serie = null,Object? embudo = null,Object? ordenesPorEstado = null,Object? pagosPorEstado = null,Object? ofertasPorEstado = null,Object? notificacionesPorEstado = null,Object? pasajerosPorTipo = null,Object? topRutas = null,Object? ocupacionPorRuta = null,Object? posventa = null,Object? webhooks = null,}) {
  return _then(AdminDashboard(
dias: null == dias ? _self.dias : dias // ignore: cast_nullable_to_non_nullable
as int,moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,generadoEn: null == generadoEn ? _self.generadoEn : generadoEn // ignore: cast_nullable_to_non_nullable
as String,desde: null == desde ? _self.desde : desde // ignore: cast_nullable_to_non_nullable
as String,hasta: null == hasta ? _self.hasta : hasta // ignore: cast_nullable_to_non_nullable
as String,kpis: null == kpis ? _self.kpis : kpis // ignore: cast_nullable_to_non_nullable
as DashKpis,serie: null == serie ? _self.serie : serie // ignore: cast_nullable_to_non_nullable
as List<DashDia>,embudo: null == embudo ? _self.embudo : embudo // ignore: cast_nullable_to_non_nullable
as List<DashEtapa>,ordenesPorEstado: null == ordenesPorEstado ? _self.ordenesPorEstado : ordenesPorEstado // ignore: cast_nullable_to_non_nullable
as Map<String, int>,pagosPorEstado: null == pagosPorEstado ? _self.pagosPorEstado : pagosPorEstado // ignore: cast_nullable_to_non_nullable
as Map<String, int>,ofertasPorEstado: null == ofertasPorEstado ? _self.ofertasPorEstado : ofertasPorEstado // ignore: cast_nullable_to_non_nullable
as Map<String, int>,notificacionesPorEstado: null == notificacionesPorEstado ? _self.notificacionesPorEstado : notificacionesPorEstado // ignore: cast_nullable_to_non_nullable
as Map<String, int>,pasajerosPorTipo: null == pasajerosPorTipo ? _self.pasajerosPorTipo : pasajerosPorTipo // ignore: cast_nullable_to_non_nullable
as Map<String, int>,topRutas: null == topRutas ? _self.topRutas : topRutas // ignore: cast_nullable_to_non_nullable
as List<DashRuta>,ocupacionPorRuta: null == ocupacionPorRuta ? _self.ocupacionPorRuta : ocupacionPorRuta // ignore: cast_nullable_to_non_nullable
as List<DashOcupacion>,posventa: null == posventa ? _self.posventa : posventa // ignore: cast_nullable_to_non_nullable
as DashPosventa,webhooks: null == webhooks ? _self.webhooks : webhooks // ignore: cast_nullable_to_non_nullable
as DashWebhooks,
  ));
}
/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashKpisCopyWith<$Res> get kpis {
  
  return $DashKpisCopyWith<$Res>(_self.kpis, (value) {
    return _then(_self.copyWith(kpis: value));
  });
}/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashPosventaCopyWith<$Res> get posventa {
  
  return $DashPosventaCopyWith<$Res>(_self.posventa, (value) {
    return _then(_self.copyWith(posventa: value));
  });
}/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashWebhooksCopyWith<$Res> get webhooks {
  
  return $DashWebhooksCopyWith<$Res>(_self.webhooks, (value) {
    return _then(_self.copyWith(webhooks: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminDashboard].
extension AdminDashboardPatterns on AdminDashboard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminDashboard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminDashboard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminDashboard value)  $default,){
final _that = this;
switch (_that) {
case _AdminDashboard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminDashboard value)?  $default,){
final _that = this;
switch (_that) {
case _AdminDashboard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int dias,  String moneda,  String generadoEn,  String desde,  String hasta,  DashKpis kpis,  List<DashDia> serie,  List<DashEtapa> embudo,  Map<String, int> ordenesPorEstado,  Map<String, int> pagosPorEstado,  Map<String, int> ofertasPorEstado,  Map<String, int> notificacionesPorEstado,  Map<String, int> pasajerosPorTipo,  List<DashRuta> topRutas,  List<DashOcupacion> ocupacionPorRuta,  DashPosventa posventa,  DashWebhooks webhooks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminDashboard() when $default != null:
return $default(_that.dias,_that.moneda,_that.generadoEn,_that.desde,_that.hasta,_that.kpis,_that.serie,_that.embudo,_that.ordenesPorEstado,_that.pagosPorEstado,_that.ofertasPorEstado,_that.notificacionesPorEstado,_that.pasajerosPorTipo,_that.topRutas,_that.ocupacionPorRuta,_that.posventa,_that.webhooks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int dias,  String moneda,  String generadoEn,  String desde,  String hasta,  DashKpis kpis,  List<DashDia> serie,  List<DashEtapa> embudo,  Map<String, int> ordenesPorEstado,  Map<String, int> pagosPorEstado,  Map<String, int> ofertasPorEstado,  Map<String, int> notificacionesPorEstado,  Map<String, int> pasajerosPorTipo,  List<DashRuta> topRutas,  List<DashOcupacion> ocupacionPorRuta,  DashPosventa posventa,  DashWebhooks webhooks)  $default,) {final _that = this;
switch (_that) {
case _AdminDashboard():
return $default(_that.dias,_that.moneda,_that.generadoEn,_that.desde,_that.hasta,_that.kpis,_that.serie,_that.embudo,_that.ordenesPorEstado,_that.pagosPorEstado,_that.ofertasPorEstado,_that.notificacionesPorEstado,_that.pasajerosPorTipo,_that.topRutas,_that.ocupacionPorRuta,_that.posventa,_that.webhooks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int dias,  String moneda,  String generadoEn,  String desde,  String hasta,  DashKpis kpis,  List<DashDia> serie,  List<DashEtapa> embudo,  Map<String, int> ordenesPorEstado,  Map<String, int> pagosPorEstado,  Map<String, int> ofertasPorEstado,  Map<String, int> notificacionesPorEstado,  Map<String, int> pasajerosPorTipo,  List<DashRuta> topRutas,  List<DashOcupacion> ocupacionPorRuta,  DashPosventa posventa,  DashWebhooks webhooks)?  $default,) {final _that = this;
switch (_that) {
case _AdminDashboard() when $default != null:
return $default(_that.dias,_that.moneda,_that.generadoEn,_that.desde,_that.hasta,_that.kpis,_that.serie,_that.embudo,_that.ordenesPorEstado,_that.pagosPorEstado,_that.ofertasPorEstado,_that.notificacionesPorEstado,_that.pasajerosPorTipo,_that.topRutas,_that.ocupacionPorRuta,_that.posventa,_that.webhooks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminDashboard implements AdminDashboard {
  const _AdminDashboard({required this.dias, this.moneda = 'USD', this.generadoEn = '', this.desde = '', this.hasta = '', this.kpis = const DashKpis(),  List<DashDia> serie = const <DashDia>[],  List<DashEtapa> embudo = const <DashEtapa>[],  Map<String, int> ordenesPorEstado = const <String, int>{},  Map<String, int> pagosPorEstado = const <String, int>{},  Map<String, int> ofertasPorEstado = const <String, int>{},  Map<String, int> notificacionesPorEstado = const <String, int>{},  Map<String, int> pasajerosPorTipo = const <String, int>{},  List<DashRuta> topRutas = const <DashRuta>[],  List<DashOcupacion> ocupacionPorRuta = const <DashOcupacion>[], this.posventa = const DashPosventa(), this.webhooks = const DashWebhooks()}): _serie = serie,_embudo = embudo,_ordenesPorEstado = ordenesPorEstado,_pagosPorEstado = pagosPorEstado,_ofertasPorEstado = ofertasPorEstado,_notificacionesPorEstado = notificacionesPorEstado,_pasajerosPorTipo = pasajerosPorTipo,_topRutas = topRutas,_ocupacionPorRuta = ocupacionPorRuta;
  factory _AdminDashboard.fromJson(Map<String, dynamic> json) => _$AdminDashboardFromJson(json);

@override final  int dias;
@override@JsonKey() final  String moneda;
@override@JsonKey() final  String generadoEn;
@override@JsonKey() final  String desde;
@override@JsonKey() final  String hasta;
@override@JsonKey() final  DashKpis kpis;
 final  List<DashDia> _serie;
@override@JsonKey() List<DashDia> get serie {
  if (_serie is EqualUnmodifiableListView) return _serie;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_serie);
}

 final  List<DashEtapa> _embudo;
@override@JsonKey() List<DashEtapa> get embudo {
  if (_embudo is EqualUnmodifiableListView) return _embudo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_embudo);
}

 final  Map<String, int> _ordenesPorEstado;
@override@JsonKey() Map<String, int> get ordenesPorEstado {
  if (_ordenesPorEstado is EqualUnmodifiableMapView) return _ordenesPorEstado;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_ordenesPorEstado);
}

 final  Map<String, int> _pagosPorEstado;
@override@JsonKey() Map<String, int> get pagosPorEstado {
  if (_pagosPorEstado is EqualUnmodifiableMapView) return _pagosPorEstado;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pagosPorEstado);
}

 final  Map<String, int> _ofertasPorEstado;
@override@JsonKey() Map<String, int> get ofertasPorEstado {
  if (_ofertasPorEstado is EqualUnmodifiableMapView) return _ofertasPorEstado;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_ofertasPorEstado);
}

 final  Map<String, int> _notificacionesPorEstado;
@override@JsonKey() Map<String, int> get notificacionesPorEstado {
  if (_notificacionesPorEstado is EqualUnmodifiableMapView) return _notificacionesPorEstado;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_notificacionesPorEstado);
}

 final  Map<String, int> _pasajerosPorTipo;
@override@JsonKey() Map<String, int> get pasajerosPorTipo {
  if (_pasajerosPorTipo is EqualUnmodifiableMapView) return _pasajerosPorTipo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pasajerosPorTipo);
}

 final  List<DashRuta> _topRutas;
@override@JsonKey() List<DashRuta> get topRutas {
  if (_topRutas is EqualUnmodifiableListView) return _topRutas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topRutas);
}

 final  List<DashOcupacion> _ocupacionPorRuta;
@override@JsonKey() List<DashOcupacion> get ocupacionPorRuta {
  if (_ocupacionPorRuta is EqualUnmodifiableListView) return _ocupacionPorRuta;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ocupacionPorRuta);
}

@override@JsonKey() final  DashPosventa posventa;
@override@JsonKey() final  DashWebhooks webhooks;

/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminDashboardCopyWith<_AdminDashboard> get copyWith => __$AdminDashboardCopyWithImpl<_AdminDashboard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminDashboardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminDashboard&&(identical(other.dias, dias) || other.dias == dias)&&(identical(other.moneda, moneda) || other.moneda == moneda)&&(identical(other.generadoEn, generadoEn) || other.generadoEn == generadoEn)&&(identical(other.desde, desde) || other.desde == desde)&&(identical(other.hasta, hasta) || other.hasta == hasta)&&(identical(other.kpis, kpis) || other.kpis == kpis)&&const DeepCollectionEquality().equals(other.serie, _serie)&&const DeepCollectionEquality().equals(other.embudo, _embudo)&&const DeepCollectionEquality().equals(other.ordenesPorEstado, _ordenesPorEstado)&&const DeepCollectionEquality().equals(other.pagosPorEstado, _pagosPorEstado)&&const DeepCollectionEquality().equals(other.ofertasPorEstado, _ofertasPorEstado)&&const DeepCollectionEquality().equals(other.notificacionesPorEstado, _notificacionesPorEstado)&&const DeepCollectionEquality().equals(other.pasajerosPorTipo, _pasajerosPorTipo)&&const DeepCollectionEquality().equals(other.topRutas, _topRutas)&&const DeepCollectionEquality().equals(other.ocupacionPorRuta, _ocupacionPorRuta)&&(identical(other.posventa, posventa) || other.posventa == posventa)&&(identical(other.webhooks, webhooks) || other.webhooks == webhooks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dias,moneda,generadoEn,desde,hasta,kpis,const DeepCollectionEquality().hash(_serie),const DeepCollectionEquality().hash(_embudo),const DeepCollectionEquality().hash(_ordenesPorEstado),const DeepCollectionEquality().hash(_pagosPorEstado),const DeepCollectionEquality().hash(_ofertasPorEstado),const DeepCollectionEquality().hash(_notificacionesPorEstado),const DeepCollectionEquality().hash(_pasajerosPorTipo),const DeepCollectionEquality().hash(_topRutas),const DeepCollectionEquality().hash(_ocupacionPorRuta),posventa,webhooks);
}

@override
String toString() {
    return 'AdminDashboard(dias: $dias, moneda: $moneda, generadoEn: $generadoEn, desde: $desde, hasta: $hasta, kpis: $kpis, serie: $serie, embudo: $embudo, ordenesPorEstado: $ordenesPorEstado, pagosPorEstado: $pagosPorEstado, ofertasPorEstado: $ofertasPorEstado, notificacionesPorEstado: $notificacionesPorEstado, pasajerosPorTipo: $pasajerosPorTipo, topRutas: $topRutas, ocupacionPorRuta: $ocupacionPorRuta, posventa: $posventa, webhooks: $webhooks)';
}


}

/// @nodoc
abstract mixin class _$AdminDashboardCopyWith<$Res> implements $AdminDashboardCopyWith<$Res> {
  factory _$AdminDashboardCopyWith(_AdminDashboard value, $Res Function(_AdminDashboard) _then) = __$AdminDashboardCopyWithImpl;
@override @useResult
$Res call({
 int dias, String moneda, String generadoEn, String desde, String hasta, DashKpis kpis, List<DashDia> serie, List<DashEtapa> embudo, Map<String, int> ordenesPorEstado, Map<String, int> pagosPorEstado, Map<String, int> ofertasPorEstado, Map<String, int> notificacionesPorEstado, Map<String, int> pasajerosPorTipo, List<DashRuta> topRutas, List<DashOcupacion> ocupacionPorRuta, DashPosventa posventa, DashWebhooks webhooks
});


@override $DashKpisCopyWith<$Res> get kpis;@override $DashPosventaCopyWith<$Res> get posventa;@override $DashWebhooksCopyWith<$Res> get webhooks;

}
/// @nodoc
class __$AdminDashboardCopyWithImpl<$Res>
    implements _$AdminDashboardCopyWith<$Res> {
  __$AdminDashboardCopyWithImpl(this._self, this._then);

  final _AdminDashboard _self;
  final $Res Function(_AdminDashboard) _then;

/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dias = null,Object? moneda = null,Object? generadoEn = null,Object? desde = null,Object? hasta = null,Object? kpis = null,Object? serie = null,Object? embudo = null,Object? ordenesPorEstado = null,Object? pagosPorEstado = null,Object? ofertasPorEstado = null,Object? notificacionesPorEstado = null,Object? pasajerosPorTipo = null,Object? topRutas = null,Object? ocupacionPorRuta = null,Object? posventa = null,Object? webhooks = null,}) {
  return _then(_AdminDashboard(
dias: null == dias ? _self.dias : dias // ignore: cast_nullable_to_non_nullable
as int,moneda: null == moneda ? _self.moneda : moneda // ignore: cast_nullable_to_non_nullable
as String,generadoEn: null == generadoEn ? _self.generadoEn : generadoEn // ignore: cast_nullable_to_non_nullable
as String,desde: null == desde ? _self.desde : desde // ignore: cast_nullable_to_non_nullable
as String,hasta: null == hasta ? _self.hasta : hasta // ignore: cast_nullable_to_non_nullable
as String,kpis: null == kpis ? _self.kpis : kpis // ignore: cast_nullable_to_non_nullable
as DashKpis,serie: null == serie ? _self._serie : serie // ignore: cast_nullable_to_non_nullable
as List<DashDia>,embudo: null == embudo ? _self._embudo : embudo // ignore: cast_nullable_to_non_nullable
as List<DashEtapa>,ordenesPorEstado: null == ordenesPorEstado ? _self._ordenesPorEstado : ordenesPorEstado // ignore: cast_nullable_to_non_nullable
as Map<String, int>,pagosPorEstado: null == pagosPorEstado ? _self._pagosPorEstado : pagosPorEstado // ignore: cast_nullable_to_non_nullable
as Map<String, int>,ofertasPorEstado: null == ofertasPorEstado ? _self._ofertasPorEstado : ofertasPorEstado // ignore: cast_nullable_to_non_nullable
as Map<String, int>,notificacionesPorEstado: null == notificacionesPorEstado ? _self._notificacionesPorEstado : notificacionesPorEstado // ignore: cast_nullable_to_non_nullable
as Map<String, int>,pasajerosPorTipo: null == pasajerosPorTipo ? _self._pasajerosPorTipo : pasajerosPorTipo // ignore: cast_nullable_to_non_nullable
as Map<String, int>,topRutas: null == topRutas ? _self._topRutas : topRutas // ignore: cast_nullable_to_non_nullable
as List<DashRuta>,ocupacionPorRuta: null == ocupacionPorRuta ? _self._ocupacionPorRuta : ocupacionPorRuta // ignore: cast_nullable_to_non_nullable
as List<DashOcupacion>,posventa: null == posventa ? _self.posventa : posventa // ignore: cast_nullable_to_non_nullable
as DashPosventa,webhooks: null == webhooks ? _self.webhooks : webhooks // ignore: cast_nullable_to_non_nullable
as DashWebhooks,
  ));
}

/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashKpisCopyWith<$Res> get kpis {
  
  return $DashKpisCopyWith<$Res>(_self.kpis, (value) {
    return _then(_self.copyWith(kpis: value));
  });
}/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashPosventaCopyWith<$Res> get posventa {
  
  return $DashPosventaCopyWith<$Res>(_self.posventa, (value) {
    return _then(_self.copyWith(posventa: value));
  });
}/// Create a copy of AdminDashboard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashWebhooksCopyWith<$Res> get webhooks {
  
  return $DashWebhooksCopyWith<$Res>(_self.webhooks, (value) {
    return _then(_self.copyWith(webhooks: value));
  });
}
}

// dart format on
