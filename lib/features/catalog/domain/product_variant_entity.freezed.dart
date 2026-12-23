// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_variant_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProductVariantEntity {

 String get id; String get productId; String get label; String get labelAr; int get pricePiasters; int? get oldPricePiasters; int get stock; int get sortOrder; bool get isDefault; bool get isActive;
/// Create a copy of ProductVariantEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductVariantEntityCopyWith<ProductVariantEntity> get copyWith => _$ProductVariantEntityCopyWithImpl<ProductVariantEntity>(this as ProductVariantEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProductVariantEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductVariantEntity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.labelAr, _this.labelAr) || other.labelAr == _this.labelAr)&&(identical(other.pricePiasters, _this.pricePiasters) || other.pricePiasters == _this.pricePiasters)&&(identical(other.oldPricePiasters, _this.oldPricePiasters) || other.oldPricePiasters == _this.oldPricePiasters)&&(identical(other.stock, _this.stock) || other.stock == _this.stock)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.isDefault, _this.isDefault) || other.isDefault == _this.isDefault)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}


@override
int get hashCode {
  final _this = this as ProductVariantEntity;
  return Object.hash(runtimeType,_this.id,_this.productId,_this.label,_this.labelAr,_this.pricePiasters,_this.oldPricePiasters,_this.stock,_this.sortOrder,_this.isDefault,_this.isActive);
}

@override
String toString() {
  final _this = this as ProductVariantEntity;
  return 'ProductVariantEntity(id: ${_this.id}, productId: ${_this.productId}, label: ${_this.label}, labelAr: ${_this.labelAr}, pricePiasters: ${_this.pricePiasters}, oldPricePiasters: ${_this.oldPricePiasters}, stock: ${_this.stock}, sortOrder: ${_this.sortOrder}, isDefault: ${_this.isDefault}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $ProductVariantEntityCopyWith<$Res>  {
  factory $ProductVariantEntityCopyWith(ProductVariantEntity value, $Res Function(ProductVariantEntity) _then) = _$ProductVariantEntityCopyWithImpl;
@useResult
$Res call({
 String id, String productId, String label, String labelAr, int pricePiasters, int? oldPricePiasters, int stock, int sortOrder, bool isDefault, bool isActive
});




}
/// @nodoc
class _$ProductVariantEntityCopyWithImpl<$Res>
    implements $ProductVariantEntityCopyWith<$Res> {
  _$ProductVariantEntityCopyWithImpl(this._self, this._then);

  final ProductVariantEntity _self;
  final $Res Function(ProductVariantEntity) _then;

/// Create a copy of ProductVariantEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? productId = null,Object? label = null,Object? labelAr = null,Object? pricePiasters = null,Object? oldPricePiasters = freezed,Object? stock = null,Object? sortOrder = null,Object? isDefault = null,Object? isActive = null,}) {
  return _then(ProductVariantEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,labelAr: null == labelAr ? _self.labelAr : labelAr // ignore: cast_nullable_to_non_nullable
as String,pricePiasters: null == pricePiasters ? _self.pricePiasters : pricePiasters // ignore: cast_nullable_to_non_nullable
as int,oldPricePiasters: freezed == oldPricePiasters ? _self.oldPricePiasters : oldPricePiasters // ignore: cast_nullable_to_non_nullable
as int?,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductVariantEntity].
extension ProductVariantEntityPatterns on ProductVariantEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductVariantEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductVariantEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductVariantEntity value)  $default,){
final _that = this;
switch (_that) {
case _ProductVariantEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductVariantEntity value)?  $default,){
final _that = this;
switch (_that) {
case _ProductVariantEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String productId,  String label,  String labelAr,  int pricePiasters,  int? oldPricePiasters,  int stock,  int sortOrder,  bool isDefault,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductVariantEntity() when $default != null:
return $default(_that.id,_that.productId,_that.label,_that.labelAr,_that.pricePiasters,_that.oldPricePiasters,_that.stock,_that.sortOrder,_that.isDefault,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String productId,  String label,  String labelAr,  int pricePiasters,  int? oldPricePiasters,  int stock,  int sortOrder,  bool isDefault,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _ProductVariantEntity():
return $default(_that.id,_that.productId,_that.label,_that.labelAr,_that.pricePiasters,_that.oldPricePiasters,_that.stock,_that.sortOrder,_that.isDefault,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String productId,  String label,  String labelAr,  int pricePiasters,  int? oldPricePiasters,  int stock,  int sortOrder,  bool isDefault,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _ProductVariantEntity() when $default != null:
return $default(_that.id,_that.productId,_that.label,_that.labelAr,_that.pricePiasters,_that.oldPricePiasters,_that.stock,_that.sortOrder,_that.isDefault,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc


class _ProductVariantEntity extends ProductVariantEntity {
  const _ProductVariantEntity({required this.id, required this.productId, required this.label, this.labelAr = '', required this.pricePiasters, this.oldPricePiasters, required this.stock, required this.sortOrder, required this.isDefault, required this.isActive}): super._();
  

@override final  String id;
@override final  String productId;
@override final  String label;
@override@JsonKey() final  String labelAr;
@override final  int pricePiasters;
@override final  int? oldPricePiasters;
@override final  int stock;
@override final  int sortOrder;
@override final  bool isDefault;
@override final  bool isActive;

/// Create a copy of ProductVariantEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductVariantEntityCopyWith<_ProductVariantEntity> get copyWith => __$ProductVariantEntityCopyWithImpl<_ProductVariantEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductVariantEntity&&(identical(other.id, id) || other.id == id)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.label, label) || other.label == label)&&(identical(other.labelAr, labelAr) || other.labelAr == labelAr)&&(identical(other.pricePiasters, pricePiasters) || other.pricePiasters == pricePiasters)&&(identical(other.oldPricePiasters, oldPricePiasters) || other.oldPricePiasters == oldPricePiasters)&&(identical(other.stock, stock) || other.stock == stock)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,productId,label,labelAr,pricePiasters,oldPricePiasters,stock,sortOrder,isDefault,isActive);
}

@override
String toString() {
    return 'ProductVariantEntity(id: $id, productId: $productId, label: $label, labelAr: $labelAr, pricePiasters: $pricePiasters, oldPricePiasters: $oldPricePiasters, stock: $stock, sortOrder: $sortOrder, isDefault: $isDefault, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$ProductVariantEntityCopyWith<$Res> implements $ProductVariantEntityCopyWith<$Res> {
  factory _$ProductVariantEntityCopyWith(_ProductVariantEntity value, $Res Function(_ProductVariantEntity) _then) = __$ProductVariantEntityCopyWithImpl;
@override @useResult
$Res call({
 String id, String productId, String label, String labelAr, int pricePiasters, int? oldPricePiasters, int stock, int sortOrder, bool isDefault, bool isActive
});




}
/// @nodoc
class __$ProductVariantEntityCopyWithImpl<$Res>
    implements _$ProductVariantEntityCopyWith<$Res> {
  __$ProductVariantEntityCopyWithImpl(this._self, this._then);

  final _ProductVariantEntity _self;
  final $Res Function(_ProductVariantEntity) _then;

/// Create a copy of ProductVariantEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? productId = null,Object? label = null,Object? labelAr = null,Object? pricePiasters = null,Object? oldPricePiasters = freezed,Object? stock = null,Object? sortOrder = null,Object? isDefault = null,Object? isActive = null,}) {
  return _then(_ProductVariantEntity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,labelAr: null == labelAr ? _self.labelAr : labelAr // ignore: cast_nullable_to_non_nullable
as String,pricePiasters: null == pricePiasters ? _self.pricePiasters : pricePiasters // ignore: cast_nullable_to_non_nullable
as int,oldPricePiasters: freezed == oldPricePiasters ? _self.oldPricePiasters : oldPricePiasters // ignore: cast_nullable_to_non_nullable
as int?,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
