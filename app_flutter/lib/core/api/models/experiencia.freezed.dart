// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'experiencia.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExperienciaView {

 String get id; Monto get precio; String get proveedor; String get tipo; String get nombre; String get descripcion; String? get duracion; String? get imagenUrl; bool get cancelacionGratis; List<String> get categorias;
/// Create a copy of ExperienciaView
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExperienciaViewCopyWith<ExperienciaView> get copyWith => _$ExperienciaViewCopyWithImpl<ExperienciaView>(this as ExperienciaView, _$identity);

  /// Serializes this ExperienciaView to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExperienciaView;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExperienciaView&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.precio, _this.precio) || other.precio == _this.precio)&&(identical(other.proveedor, _this.proveedor) || other.proveedor == _this.proveedor)&&(identical(other.tipo, _this.tipo) || other.tipo == _this.tipo)&&(identical(other.nombre, _this.nombre) || other.nombre == _this.nombre)&&(identical(other.descripcion, _this.descripcion) || other.descripcion == _this.descripcion)&&(identical(other.duracion, _this.duracion) || other.duracion == _this.duracion)&&(identical(other.imagenUrl, _this.imagenUrl) || other.imagenUrl == _this.imagenUrl)&&(identical(other.cancelacionGratis, _this.cancelacionGratis) || other.cancelacionGratis == _this.cancelacionGratis)&&const DeepCollectionEquality().equals(other.categorias, _this.categorias));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExperienciaView;
  return Object.hash(runtimeType,_this.id,_this.precio,_this.proveedor,_this.tipo,_this.nombre,_this.descripcion,_this.duracion,_this.imagenUrl,_this.cancelacionGratis,const DeepCollectionEquality().hash(_this.categorias));
}

@override
String toString() {
  final _this = this as ExperienciaView;
  return 'ExperienciaView(id: ${_this.id}, precio: ${_this.precio}, proveedor: ${_this.proveedor}, tipo: ${_this.tipo}, nombre: ${_this.nombre}, descripcion: ${_this.descripcion}, duracion: ${_this.duracion}, imagenUrl: ${_this.imagenUrl}, cancelacionGratis: ${_this.cancelacionGratis}, categorias: ${_this.categorias})';
}


}

/// @nodoc
abstract mixin class $ExperienciaViewCopyWith<$Res>  {
  factory $ExperienciaViewCopyWith(ExperienciaView value, $Res Function(ExperienciaView) _then) = _$ExperienciaViewCopyWithImpl;
@useResult
$Res call({
 String id, Monto precio, String proveedor, String tipo, String nombre, String descripcion, String? duracion, String? imagenUrl, bool cancelacionGratis, List<String> categorias
});


$MontoCopyWith<$Res> get precio;

}
/// @nodoc
class _$ExperienciaViewCopyWithImpl<$Res>
    implements $ExperienciaViewCopyWith<$Res> {
  _$ExperienciaViewCopyWithImpl(this._self, this._then);

  final ExperienciaView _self;
  final $Res Function(ExperienciaView) _then;

/// Create a copy of ExperienciaView
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? precio = null,Object? proveedor = null,Object? tipo = null,Object? nombre = null,Object? descripcion = null,Object? duracion = freezed,Object? imagenUrl = freezed,Object? cancelacionGratis = null,Object? categorias = null,}) {
  return _then(ExperienciaView(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,precio: null == precio ? _self.precio : precio // ignore: cast_nullable_to_non_nullable
as Monto,proveedor: null == proveedor ? _self.proveedor : proveedor // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,descripcion: null == descripcion ? _self.descripcion : descripcion // ignore: cast_nullable_to_non_nullable
as String,duracion: freezed == duracion ? _self.duracion : duracion // ignore: cast_nullable_to_non_nullable
as String?,imagenUrl: freezed == imagenUrl ? _self.imagenUrl : imagenUrl // ignore: cast_nullable_to_non_nullable
as String?,cancelacionGratis: null == cancelacionGratis ? _self.cancelacionGratis : cancelacionGratis // ignore: cast_nullable_to_non_nullable
as bool,categorias: null == categorias ? _self.categorias : categorias // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}
/// Create a copy of ExperienciaView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get precio {
  
  return $MontoCopyWith<$Res>(_self.precio, (value) {
    return _then(_self.copyWith(precio: value));
  });
}
}


/// Adds pattern-matching-related methods to [ExperienciaView].
extension ExperienciaViewPatterns on ExperienciaView {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExperienciaView value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExperienciaView() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExperienciaView value)  $default,){
final _that = this;
switch (_that) {
case _ExperienciaView():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExperienciaView value)?  $default,){
final _that = this;
switch (_that) {
case _ExperienciaView() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  Monto precio,  String proveedor,  String tipo,  String nombre,  String descripcion,  String? duracion,  String? imagenUrl,  bool cancelacionGratis,  List<String> categorias)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExperienciaView() when $default != null:
return $default(_that.id,_that.precio,_that.proveedor,_that.tipo,_that.nombre,_that.descripcion,_that.duracion,_that.imagenUrl,_that.cancelacionGratis,_that.categorias);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  Monto precio,  String proveedor,  String tipo,  String nombre,  String descripcion,  String? duracion,  String? imagenUrl,  bool cancelacionGratis,  List<String> categorias)  $default,) {final _that = this;
switch (_that) {
case _ExperienciaView():
return $default(_that.id,_that.precio,_that.proveedor,_that.tipo,_that.nombre,_that.descripcion,_that.duracion,_that.imagenUrl,_that.cancelacionGratis,_that.categorias);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  Monto precio,  String proveedor,  String tipo,  String nombre,  String descripcion,  String? duracion,  String? imagenUrl,  bool cancelacionGratis,  List<String> categorias)?  $default,) {final _that = this;
switch (_that) {
case _ExperienciaView() when $default != null:
return $default(_that.id,_that.precio,_that.proveedor,_that.tipo,_that.nombre,_that.descripcion,_that.duracion,_that.imagenUrl,_that.cancelacionGratis,_that.categorias);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExperienciaView implements ExperienciaView {
  const _ExperienciaView({required this.id, required this.precio, this.proveedor = '', this.tipo = '', this.nombre = '', this.descripcion = '', this.duracion, this.imagenUrl, this.cancelacionGratis = false,  List<String> categorias = const <String>[]}): _categorias = categorias;
  factory _ExperienciaView.fromJson(Map<String, dynamic> json) => _$ExperienciaViewFromJson(json);

@override final  String id;
@override final  Monto precio;
@override@JsonKey() final  String proveedor;
@override@JsonKey() final  String tipo;
@override@JsonKey() final  String nombre;
@override@JsonKey() final  String descripcion;
@override final  String? duracion;
@override final  String? imagenUrl;
@override@JsonKey() final  bool cancelacionGratis;
 final  List<String> _categorias;
@override@JsonKey() List<String> get categorias {
  if (_categorias is EqualUnmodifiableListView) return _categorias;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categorias);
}


/// Create a copy of ExperienciaView
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExperienciaViewCopyWith<_ExperienciaView> get copyWith => __$ExperienciaViewCopyWithImpl<_ExperienciaView>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExperienciaViewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExperienciaView&&(identical(other.id, id) || other.id == id)&&(identical(other.precio, precio) || other.precio == precio)&&(identical(other.proveedor, proveedor) || other.proveedor == proveedor)&&(identical(other.tipo, tipo) || other.tipo == tipo)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.descripcion, descripcion) || other.descripcion == descripcion)&&(identical(other.duracion, duracion) || other.duracion == duracion)&&(identical(other.imagenUrl, imagenUrl) || other.imagenUrl == imagenUrl)&&(identical(other.cancelacionGratis, cancelacionGratis) || other.cancelacionGratis == cancelacionGratis)&&const DeepCollectionEquality().equals(other.categorias, _categorias));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,precio,proveedor,tipo,nombre,descripcion,duracion,imagenUrl,cancelacionGratis,const DeepCollectionEquality().hash(_categorias));
}

@override
String toString() {
    return 'ExperienciaView(id: $id, precio: $precio, proveedor: $proveedor, tipo: $tipo, nombre: $nombre, descripcion: $descripcion, duracion: $duracion, imagenUrl: $imagenUrl, cancelacionGratis: $cancelacionGratis, categorias: $categorias)';
}


}

/// @nodoc
abstract mixin class _$ExperienciaViewCopyWith<$Res> implements $ExperienciaViewCopyWith<$Res> {
  factory _$ExperienciaViewCopyWith(_ExperienciaView value, $Res Function(_ExperienciaView) _then) = __$ExperienciaViewCopyWithImpl;
@override @useResult
$Res call({
 String id, Monto precio, String proveedor, String tipo, String nombre, String descripcion, String? duracion, String? imagenUrl, bool cancelacionGratis, List<String> categorias
});


@override $MontoCopyWith<$Res> get precio;

}
/// @nodoc
class __$ExperienciaViewCopyWithImpl<$Res>
    implements _$ExperienciaViewCopyWith<$Res> {
  __$ExperienciaViewCopyWithImpl(this._self, this._then);

  final _ExperienciaView _self;
  final $Res Function(_ExperienciaView) _then;

/// Create a copy of ExperienciaView
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? precio = null,Object? proveedor = null,Object? tipo = null,Object? nombre = null,Object? descripcion = null,Object? duracion = freezed,Object? imagenUrl = freezed,Object? cancelacionGratis = null,Object? categorias = null,}) {
  return _then(_ExperienciaView(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,precio: null == precio ? _self.precio : precio // ignore: cast_nullable_to_non_nullable
as Monto,proveedor: null == proveedor ? _self.proveedor : proveedor // ignore: cast_nullable_to_non_nullable
as String,tipo: null == tipo ? _self.tipo : tipo // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,descripcion: null == descripcion ? _self.descripcion : descripcion // ignore: cast_nullable_to_non_nullable
as String,duracion: freezed == duracion ? _self.duracion : duracion // ignore: cast_nullable_to_non_nullable
as String?,imagenUrl: freezed == imagenUrl ? _self.imagenUrl : imagenUrl // ignore: cast_nullable_to_non_nullable
as String?,cancelacionGratis: null == cancelacionGratis ? _self.cancelacionGratis : cancelacionGratis // ignore: cast_nullable_to_non_nullable
as bool,categorias: null == categorias ? _self._categorias : categorias // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

/// Create a copy of ExperienciaView
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get precio {
  
  return $MontoCopyWith<$Res>(_self.precio, (value) {
    return _then(_self.copyWith(precio: value));
  });
}
}


/// @nodoc
mixin _$ExperienciasPagina {

 List<ExperienciaView> get items; int get total;
/// Create a copy of ExperienciasPagina
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExperienciasPaginaCopyWith<ExperienciasPagina> get copyWith => _$ExperienciasPaginaCopyWithImpl<ExperienciasPagina>(this as ExperienciasPagina, _$identity);

  /// Serializes this ExperienciasPagina to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExperienciasPagina;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExperienciasPagina&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExperienciasPagina;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.total);
}

@override
String toString() {
  final _this = this as ExperienciasPagina;
  return 'ExperienciasPagina(items: ${_this.items}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $ExperienciasPaginaCopyWith<$Res>  {
  factory $ExperienciasPaginaCopyWith(ExperienciasPagina value, $Res Function(ExperienciasPagina) _then) = _$ExperienciasPaginaCopyWithImpl;
@useResult
$Res call({
 List<ExperienciaView> items, int total
});




}
/// @nodoc
class _$ExperienciasPaginaCopyWithImpl<$Res>
    implements $ExperienciasPaginaCopyWith<$Res> {
  _$ExperienciasPaginaCopyWithImpl(this._self, this._then);

  final ExperienciasPagina _self;
  final $Res Function(ExperienciasPagina) _then;

/// Create a copy of ExperienciasPagina
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? total = null,}) {
  return _then(ExperienciasPagina(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ExperienciaView>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ExperienciasPagina].
extension ExperienciasPaginaPatterns on ExperienciasPagina {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExperienciasPagina value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExperienciasPagina() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExperienciasPagina value)  $default,){
final _that = this;
switch (_that) {
case _ExperienciasPagina():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExperienciasPagina value)?  $default,){
final _that = this;
switch (_that) {
case _ExperienciasPagina() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ExperienciaView> items,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExperienciasPagina() when $default != null:
return $default(_that.items,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ExperienciaView> items,  int total)  $default,) {final _that = this;
switch (_that) {
case _ExperienciasPagina():
return $default(_that.items,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ExperienciaView> items,  int total)?  $default,) {final _that = this;
switch (_that) {
case _ExperienciasPagina() when $default != null:
return $default(_that.items,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExperienciasPagina implements ExperienciasPagina {
  const _ExperienciasPagina({ List<ExperienciaView> items = const <ExperienciaView>[], this.total = 0}): _items = items;
  factory _ExperienciasPagina.fromJson(Map<String, dynamic> json) => _$ExperienciasPaginaFromJson(json);

 final  List<ExperienciaView> _items;
@override@JsonKey() List<ExperienciaView> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey() final  int total;

/// Create a copy of ExperienciasPagina
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExperienciasPaginaCopyWith<_ExperienciasPagina> get copyWith => __$ExperienciasPaginaCopyWithImpl<_ExperienciasPagina>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExperienciasPaginaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExperienciasPagina&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),total);
}

@override
String toString() {
    return 'ExperienciasPagina(items: $items, total: $total)';
}


}

/// @nodoc
abstract mixin class _$ExperienciasPaginaCopyWith<$Res> implements $ExperienciasPaginaCopyWith<$Res> {
  factory _$ExperienciasPaginaCopyWith(_ExperienciasPagina value, $Res Function(_ExperienciasPagina) _then) = __$ExperienciasPaginaCopyWithImpl;
@override @useResult
$Res call({
 List<ExperienciaView> items, int total
});




}
/// @nodoc
class __$ExperienciasPaginaCopyWithImpl<$Res>
    implements _$ExperienciasPaginaCopyWith<$Res> {
  __$ExperienciasPaginaCopyWithImpl(this._self, this._then);

  final _ExperienciasPagina _self;
  final $Res Function(_ExperienciasPagina) _then;

/// Create a copy of ExperienciasPagina
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? total = null,}) {
  return _then(_ExperienciasPagina(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ExperienciaView>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ExperienciaRef {

 String get id; String get nombre; String get proveedor;
/// Create a copy of ExperienciaRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExperienciaRefCopyWith<ExperienciaRef> get copyWith => _$ExperienciaRefCopyWithImpl<ExperienciaRef>(this as ExperienciaRef, _$identity);

  /// Serializes this ExperienciaRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExperienciaRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExperienciaRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nombre, _this.nombre) || other.nombre == _this.nombre)&&(identical(other.proveedor, _this.proveedor) || other.proveedor == _this.proveedor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExperienciaRef;
  return Object.hash(runtimeType,_this.id,_this.nombre,_this.proveedor);
}

@override
String toString() {
  final _this = this as ExperienciaRef;
  return 'ExperienciaRef(id: ${_this.id}, nombre: ${_this.nombre}, proveedor: ${_this.proveedor})';
}


}

/// @nodoc
abstract mixin class $ExperienciaRefCopyWith<$Res>  {
  factory $ExperienciaRefCopyWith(ExperienciaRef value, $Res Function(ExperienciaRef) _then) = _$ExperienciaRefCopyWithImpl;
@useResult
$Res call({
 String id, String nombre, String proveedor
});




}
/// @nodoc
class _$ExperienciaRefCopyWithImpl<$Res>
    implements $ExperienciaRefCopyWith<$Res> {
  _$ExperienciaRefCopyWithImpl(this._self, this._then);

  final ExperienciaRef _self;
  final $Res Function(ExperienciaRef) _then;

/// Create a copy of ExperienciaRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nombre = null,Object? proveedor = null,}) {
  return _then(ExperienciaRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,proveedor: null == proveedor ? _self.proveedor : proveedor // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ExperienciaRef].
extension ExperienciaRefPatterns on ExperienciaRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExperienciaRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExperienciaRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExperienciaRef value)  $default,){
final _that = this;
switch (_that) {
case _ExperienciaRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExperienciaRef value)?  $default,){
final _that = this;
switch (_that) {
case _ExperienciaRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nombre,  String proveedor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExperienciaRef() when $default != null:
return $default(_that.id,_that.nombre,_that.proveedor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nombre,  String proveedor)  $default,) {final _that = this;
switch (_that) {
case _ExperienciaRef():
return $default(_that.id,_that.nombre,_that.proveedor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nombre,  String proveedor)?  $default,) {final _that = this;
switch (_that) {
case _ExperienciaRef() when $default != null:
return $default(_that.id,_that.nombre,_that.proveedor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExperienciaRef implements ExperienciaRef {
  const _ExperienciaRef({this.id = '', this.nombre = '', this.proveedor = ''});
  factory _ExperienciaRef.fromJson(Map<String, dynamic> json) => _$ExperienciaRefFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String nombre;
@override@JsonKey() final  String proveedor;

/// Create a copy of ExperienciaRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExperienciaRefCopyWith<_ExperienciaRef> get copyWith => __$ExperienciaRefCopyWithImpl<_ExperienciaRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExperienciaRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExperienciaRef&&(identical(other.id, id) || other.id == id)&&(identical(other.nombre, nombre) || other.nombre == nombre)&&(identical(other.proveedor, proveedor) || other.proveedor == proveedor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,nombre,proveedor);
}

@override
String toString() {
    return 'ExperienciaRef(id: $id, nombre: $nombre, proveedor: $proveedor)';
}


}

/// @nodoc
abstract mixin class _$ExperienciaRefCopyWith<$Res> implements $ExperienciaRefCopyWith<$Res> {
  factory _$ExperienciaRefCopyWith(_ExperienciaRef value, $Res Function(_ExperienciaRef) _then) = __$ExperienciaRefCopyWithImpl;
@override @useResult
$Res call({
 String id, String nombre, String proveedor
});




}
/// @nodoc
class __$ExperienciaRefCopyWithImpl<$Res>
    implements _$ExperienciaRefCopyWith<$Res> {
  __$ExperienciaRefCopyWithImpl(this._self, this._then);

  final _ExperienciaRef _self;
  final $Res Function(_ExperienciaRef) _then;

/// Create a copy of ExperienciaRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nombre = null,Object? proveedor = null,}) {
  return _then(_ExperienciaRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nombre: null == nombre ? _self.nombre : nombre // ignore: cast_nullable_to_non_nullable
as String,proveedor: null == proveedor ? _self.proveedor : proveedor // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReservaExterna {

 String get id; String get estado; ExperienciaRef get experiencia; String get fecha; Monto get total; String? get hora; int get cantidad; String? get referenciaProveedor; String? get factura; String? get motivo; bool get cancelacionGratis; String get creadaEn;
/// Create a copy of ReservaExterna
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReservaExternaCopyWith<ReservaExterna> get copyWith => _$ReservaExternaCopyWithImpl<ReservaExterna>(this as ReservaExterna, _$identity);

  /// Serializes this ReservaExterna to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReservaExterna;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReservaExterna&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.estado, _this.estado) || other.estado == _this.estado)&&(identical(other.experiencia, _this.experiencia) || other.experiencia == _this.experiencia)&&(identical(other.fecha, _this.fecha) || other.fecha == _this.fecha)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.hora, _this.hora) || other.hora == _this.hora)&&(identical(other.cantidad, _this.cantidad) || other.cantidad == _this.cantidad)&&(identical(other.referenciaProveedor, _this.referenciaProveedor) || other.referenciaProveedor == _this.referenciaProveedor)&&(identical(other.factura, _this.factura) || other.factura == _this.factura)&&(identical(other.motivo, _this.motivo) || other.motivo == _this.motivo)&&(identical(other.cancelacionGratis, _this.cancelacionGratis) || other.cancelacionGratis == _this.cancelacionGratis)&&(identical(other.creadaEn, _this.creadaEn) || other.creadaEn == _this.creadaEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReservaExterna;
  return Object.hash(runtimeType,_this.id,_this.estado,_this.experiencia,_this.fecha,_this.total,_this.hora,_this.cantidad,_this.referenciaProveedor,_this.factura,_this.motivo,_this.cancelacionGratis,_this.creadaEn);
}

@override
String toString() {
  final _this = this as ReservaExterna;
  return 'ReservaExterna(id: ${_this.id}, estado: ${_this.estado}, experiencia: ${_this.experiencia}, fecha: ${_this.fecha}, total: ${_this.total}, hora: ${_this.hora}, cantidad: ${_this.cantidad}, referenciaProveedor: ${_this.referenciaProveedor}, factura: ${_this.factura}, motivo: ${_this.motivo}, cancelacionGratis: ${_this.cancelacionGratis}, creadaEn: ${_this.creadaEn})';
}


}

/// @nodoc
abstract mixin class $ReservaExternaCopyWith<$Res>  {
  factory $ReservaExternaCopyWith(ReservaExterna value, $Res Function(ReservaExterna) _then) = _$ReservaExternaCopyWithImpl;
@useResult
$Res call({
 String id, String estado, ExperienciaRef experiencia, String fecha, Monto total, String? hora, int cantidad, String? referenciaProveedor, String? factura, String? motivo, bool cancelacionGratis, String creadaEn
});


$ExperienciaRefCopyWith<$Res> get experiencia;$MontoCopyWith<$Res> get total;

}
/// @nodoc
class _$ReservaExternaCopyWithImpl<$Res>
    implements $ReservaExternaCopyWith<$Res> {
  _$ReservaExternaCopyWithImpl(this._self, this._then);

  final ReservaExterna _self;
  final $Res Function(ReservaExterna) _then;

/// Create a copy of ReservaExterna
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? estado = null,Object? experiencia = null,Object? fecha = null,Object? total = null,Object? hora = freezed,Object? cantidad = null,Object? referenciaProveedor = freezed,Object? factura = freezed,Object? motivo = freezed,Object? cancelacionGratis = null,Object? creadaEn = null,}) {
  return _then(ReservaExterna(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,experiencia: null == experiencia ? _self.experiencia : experiencia // ignore: cast_nullable_to_non_nullable
as ExperienciaRef,fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Monto,hora: freezed == hora ? _self.hora : hora // ignore: cast_nullable_to_non_nullable
as String?,cantidad: null == cantidad ? _self.cantidad : cantidad // ignore: cast_nullable_to_non_nullable
as int,referenciaProveedor: freezed == referenciaProveedor ? _self.referenciaProveedor : referenciaProveedor // ignore: cast_nullable_to_non_nullable
as String?,factura: freezed == factura ? _self.factura : factura // ignore: cast_nullable_to_non_nullable
as String?,motivo: freezed == motivo ? _self.motivo : motivo // ignore: cast_nullable_to_non_nullable
as String?,cancelacionGratis: null == cancelacionGratis ? _self.cancelacionGratis : cancelacionGratis // ignore: cast_nullable_to_non_nullable
as bool,creadaEn: null == creadaEn ? _self.creadaEn : creadaEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of ReservaExterna
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExperienciaRefCopyWith<$Res> get experiencia {
  
  return $ExperienciaRefCopyWith<$Res>(_self.experiencia, (value) {
    return _then(_self.copyWith(experiencia: value));
  });
}/// Create a copy of ReservaExterna
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get total {
  
  return $MontoCopyWith<$Res>(_self.total, (value) {
    return _then(_self.copyWith(total: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReservaExterna].
extension ReservaExternaPatterns on ReservaExterna {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReservaExterna value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReservaExterna() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReservaExterna value)  $default,){
final _that = this;
switch (_that) {
case _ReservaExterna():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReservaExterna value)?  $default,){
final _that = this;
switch (_that) {
case _ReservaExterna() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String estado,  ExperienciaRef experiencia,  String fecha,  Monto total,  String? hora,  int cantidad,  String? referenciaProveedor,  String? factura,  String? motivo,  bool cancelacionGratis,  String creadaEn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReservaExterna() when $default != null:
return $default(_that.id,_that.estado,_that.experiencia,_that.fecha,_that.total,_that.hora,_that.cantidad,_that.referenciaProveedor,_that.factura,_that.motivo,_that.cancelacionGratis,_that.creadaEn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String estado,  ExperienciaRef experiencia,  String fecha,  Monto total,  String? hora,  int cantidad,  String? referenciaProveedor,  String? factura,  String? motivo,  bool cancelacionGratis,  String creadaEn)  $default,) {final _that = this;
switch (_that) {
case _ReservaExterna():
return $default(_that.id,_that.estado,_that.experiencia,_that.fecha,_that.total,_that.hora,_that.cantidad,_that.referenciaProveedor,_that.factura,_that.motivo,_that.cancelacionGratis,_that.creadaEn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String estado,  ExperienciaRef experiencia,  String fecha,  Monto total,  String? hora,  int cantidad,  String? referenciaProveedor,  String? factura,  String? motivo,  bool cancelacionGratis,  String creadaEn)?  $default,) {final _that = this;
switch (_that) {
case _ReservaExterna() when $default != null:
return $default(_that.id,_that.estado,_that.experiencia,_that.fecha,_that.total,_that.hora,_that.cantidad,_that.referenciaProveedor,_that.factura,_that.motivo,_that.cancelacionGratis,_that.creadaEn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReservaExterna implements ReservaExterna {
  const _ReservaExterna({required this.id, required this.estado, required this.experiencia, required this.fecha, required this.total, this.hora, this.cantidad = 1, this.referenciaProveedor, this.factura, this.motivo, this.cancelacionGratis = false, this.creadaEn = ''});
  factory _ReservaExterna.fromJson(Map<String, dynamic> json) => _$ReservaExternaFromJson(json);

@override final  String id;
@override final  String estado;
@override final  ExperienciaRef experiencia;
@override final  String fecha;
@override final  Monto total;
@override final  String? hora;
@override@JsonKey() final  int cantidad;
@override final  String? referenciaProveedor;
@override final  String? factura;
@override final  String? motivo;
@override@JsonKey() final  bool cancelacionGratis;
@override@JsonKey() final  String creadaEn;

/// Create a copy of ReservaExterna
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReservaExternaCopyWith<_ReservaExterna> get copyWith => __$ReservaExternaCopyWithImpl<_ReservaExterna>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReservaExternaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReservaExterna&&(identical(other.id, id) || other.id == id)&&(identical(other.estado, estado) || other.estado == estado)&&(identical(other.experiencia, experiencia) || other.experiencia == experiencia)&&(identical(other.fecha, fecha) || other.fecha == fecha)&&(identical(other.total, total) || other.total == total)&&(identical(other.hora, hora) || other.hora == hora)&&(identical(other.cantidad, cantidad) || other.cantidad == cantidad)&&(identical(other.referenciaProveedor, referenciaProveedor) || other.referenciaProveedor == referenciaProveedor)&&(identical(other.factura, factura) || other.factura == factura)&&(identical(other.motivo, motivo) || other.motivo == motivo)&&(identical(other.cancelacionGratis, cancelacionGratis) || other.cancelacionGratis == cancelacionGratis)&&(identical(other.creadaEn, creadaEn) || other.creadaEn == creadaEn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,estado,experiencia,fecha,total,hora,cantidad,referenciaProveedor,factura,motivo,cancelacionGratis,creadaEn);
}

@override
String toString() {
    return 'ReservaExterna(id: $id, estado: $estado, experiencia: $experiencia, fecha: $fecha, total: $total, hora: $hora, cantidad: $cantidad, referenciaProveedor: $referenciaProveedor, factura: $factura, motivo: $motivo, cancelacionGratis: $cancelacionGratis, creadaEn: $creadaEn)';
}


}

/// @nodoc
abstract mixin class _$ReservaExternaCopyWith<$Res> implements $ReservaExternaCopyWith<$Res> {
  factory _$ReservaExternaCopyWith(_ReservaExterna value, $Res Function(_ReservaExterna) _then) = __$ReservaExternaCopyWithImpl;
@override @useResult
$Res call({
 String id, String estado, ExperienciaRef experiencia, String fecha, Monto total, String? hora, int cantidad, String? referenciaProveedor, String? factura, String? motivo, bool cancelacionGratis, String creadaEn
});


@override $ExperienciaRefCopyWith<$Res> get experiencia;@override $MontoCopyWith<$Res> get total;

}
/// @nodoc
class __$ReservaExternaCopyWithImpl<$Res>
    implements _$ReservaExternaCopyWith<$Res> {
  __$ReservaExternaCopyWithImpl(this._self, this._then);

  final _ReservaExterna _self;
  final $Res Function(_ReservaExterna) _then;

/// Create a copy of ReservaExterna
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? estado = null,Object? experiencia = null,Object? fecha = null,Object? total = null,Object? hora = freezed,Object? cantidad = null,Object? referenciaProveedor = freezed,Object? factura = freezed,Object? motivo = freezed,Object? cancelacionGratis = null,Object? creadaEn = null,}) {
  return _then(_ReservaExterna(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,estado: null == estado ? _self.estado : estado // ignore: cast_nullable_to_non_nullable
as String,experiencia: null == experiencia ? _self.experiencia : experiencia // ignore: cast_nullable_to_non_nullable
as ExperienciaRef,fecha: null == fecha ? _self.fecha : fecha // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Monto,hora: freezed == hora ? _self.hora : hora // ignore: cast_nullable_to_non_nullable
as String?,cantidad: null == cantidad ? _self.cantidad : cantidad // ignore: cast_nullable_to_non_nullable
as int,referenciaProveedor: freezed == referenciaProveedor ? _self.referenciaProveedor : referenciaProveedor // ignore: cast_nullable_to_non_nullable
as String?,factura: freezed == factura ? _self.factura : factura // ignore: cast_nullable_to_non_nullable
as String?,motivo: freezed == motivo ? _self.motivo : motivo // ignore: cast_nullable_to_non_nullable
as String?,cancelacionGratis: null == cancelacionGratis ? _self.cancelacionGratis : cancelacionGratis // ignore: cast_nullable_to_non_nullable
as bool,creadaEn: null == creadaEn ? _self.creadaEn : creadaEn // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of ReservaExterna
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExperienciaRefCopyWith<$Res> get experiencia {
  
  return $ExperienciaRefCopyWith<$Res>(_self.experiencia, (value) {
    return _then(_self.copyWith(experiencia: value));
  });
}/// Create a copy of ReservaExterna
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MontoCopyWith<$Res> get total {
  
  return $MontoCopyWith<$Res>(_self.total, (value) {
    return _then(_self.copyWith(total: value));
  });
}
}

// dart format on
