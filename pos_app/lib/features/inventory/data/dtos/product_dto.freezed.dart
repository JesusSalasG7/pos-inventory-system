// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProductDto {

 int get id; String get name; int get category; String get categoryName; String get categoryIcon; int? get subcategory; String? get subcategoryName; String get unitOfMeasure;@DecimalConverter() Decimal get costPriceUsd;@DecimalConverter() Decimal get salePriceUsd; bool get active;
/// Create a copy of ProductDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductDtoCopyWith<ProductDto> get copyWith => _$ProductDtoCopyWithImpl<ProductDto>(this as ProductDto, _$identity);

  /// Serializes this ProductDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.categoryIcon, categoryIcon) || other.categoryIcon == categoryIcon)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.subcategoryName, subcategoryName) || other.subcategoryName == subcategoryName)&&(identical(other.unitOfMeasure, unitOfMeasure) || other.unitOfMeasure == unitOfMeasure)&&(identical(other.costPriceUsd, costPriceUsd) || other.costPriceUsd == costPriceUsd)&&(identical(other.salePriceUsd, salePriceUsd) || other.salePriceUsd == salePriceUsd)&&(identical(other.active, active) || other.active == active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,category,categoryName,categoryIcon,subcategory,subcategoryName,unitOfMeasure,costPriceUsd,salePriceUsd,active);

@override
String toString() {
  return 'ProductDto(id: $id, name: $name, category: $category, categoryName: $categoryName, categoryIcon: $categoryIcon, subcategory: $subcategory, subcategoryName: $subcategoryName, unitOfMeasure: $unitOfMeasure, costPriceUsd: $costPriceUsd, salePriceUsd: $salePriceUsd, active: $active)';
}


}

/// @nodoc
abstract mixin class $ProductDtoCopyWith<$Res>  {
  factory $ProductDtoCopyWith(ProductDto value, $Res Function(ProductDto) _then) = _$ProductDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name, int category, String categoryName, String categoryIcon, int? subcategory, String? subcategoryName, String unitOfMeasure,@DecimalConverter() Decimal costPriceUsd,@DecimalConverter() Decimal salePriceUsd, bool active
});




}
/// @nodoc
class _$ProductDtoCopyWithImpl<$Res>
    implements $ProductDtoCopyWith<$Res> {
  _$ProductDtoCopyWithImpl(this._self, this._then);

  final ProductDto _self;
  final $Res Function(ProductDto) _then;

/// Create a copy of ProductDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? category = null,Object? categoryName = null,Object? categoryIcon = null,Object? subcategory = freezed,Object? subcategoryName = freezed,Object? unitOfMeasure = null,Object? costPriceUsd = null,Object? salePriceUsd = null,Object? active = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as int,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,categoryIcon: null == categoryIcon ? _self.categoryIcon : categoryIcon // ignore: cast_nullable_to_non_nullable
as String,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as int?,subcategoryName: freezed == subcategoryName ? _self.subcategoryName : subcategoryName // ignore: cast_nullable_to_non_nullable
as String?,unitOfMeasure: null == unitOfMeasure ? _self.unitOfMeasure : unitOfMeasure // ignore: cast_nullable_to_non_nullable
as String,costPriceUsd: null == costPriceUsd ? _self.costPriceUsd : costPriceUsd // ignore: cast_nullable_to_non_nullable
as Decimal,salePriceUsd: null == salePriceUsd ? _self.salePriceUsd : salePriceUsd // ignore: cast_nullable_to_non_nullable
as Decimal,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductDto].
extension ProductDtoPatterns on ProductDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductDto value)  $default,){
final _that = this;
switch (_that) {
case _ProductDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProductDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  int category,  String categoryName,  String categoryIcon,  int? subcategory,  String? subcategoryName,  String unitOfMeasure, @DecimalConverter()  Decimal costPriceUsd, @DecimalConverter()  Decimal salePriceUsd,  bool active)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductDto() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.categoryName,_that.categoryIcon,_that.subcategory,_that.subcategoryName,_that.unitOfMeasure,_that.costPriceUsd,_that.salePriceUsd,_that.active);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  int category,  String categoryName,  String categoryIcon,  int? subcategory,  String? subcategoryName,  String unitOfMeasure, @DecimalConverter()  Decimal costPriceUsd, @DecimalConverter()  Decimal salePriceUsd,  bool active)  $default,) {final _that = this;
switch (_that) {
case _ProductDto():
return $default(_that.id,_that.name,_that.category,_that.categoryName,_that.categoryIcon,_that.subcategory,_that.subcategoryName,_that.unitOfMeasure,_that.costPriceUsd,_that.salePriceUsd,_that.active);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  int category,  String categoryName,  String categoryIcon,  int? subcategory,  String? subcategoryName,  String unitOfMeasure, @DecimalConverter()  Decimal costPriceUsd, @DecimalConverter()  Decimal salePriceUsd,  bool active)?  $default,) {final _that = this;
switch (_that) {
case _ProductDto() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.categoryName,_that.categoryIcon,_that.subcategory,_that.subcategoryName,_that.unitOfMeasure,_that.costPriceUsd,_that.salePriceUsd,_that.active);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProductDto extends ProductDto {
  const _ProductDto({required this.id, required this.name, required this.category, required this.categoryName, this.categoryIcon = '', this.subcategory, this.subcategoryName, required this.unitOfMeasure, @DecimalConverter() required this.costPriceUsd, @DecimalConverter() required this.salePriceUsd, required this.active}): super._();
  factory _ProductDto.fromJson(Map<String, dynamic> json) => _$ProductDtoFromJson(json);

@override final  int id;
@override final  String name;
@override final  int category;
@override final  String categoryName;
@override@JsonKey() final  String categoryIcon;
@override final  int? subcategory;
@override final  String? subcategoryName;
@override final  String unitOfMeasure;
@override@DecimalConverter() final  Decimal costPriceUsd;
@override@DecimalConverter() final  Decimal salePriceUsd;
@override final  bool active;

/// Create a copy of ProductDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductDtoCopyWith<_ProductDto> get copyWith => __$ProductDtoCopyWithImpl<_ProductDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.categoryName, categoryName) || other.categoryName == categoryName)&&(identical(other.categoryIcon, categoryIcon) || other.categoryIcon == categoryIcon)&&(identical(other.subcategory, subcategory) || other.subcategory == subcategory)&&(identical(other.subcategoryName, subcategoryName) || other.subcategoryName == subcategoryName)&&(identical(other.unitOfMeasure, unitOfMeasure) || other.unitOfMeasure == unitOfMeasure)&&(identical(other.costPriceUsd, costPriceUsd) || other.costPriceUsd == costPriceUsd)&&(identical(other.salePriceUsd, salePriceUsd) || other.salePriceUsd == salePriceUsd)&&(identical(other.active, active) || other.active == active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,category,categoryName,categoryIcon,subcategory,subcategoryName,unitOfMeasure,costPriceUsd,salePriceUsd,active);

@override
String toString() {
  return 'ProductDto(id: $id, name: $name, category: $category, categoryName: $categoryName, categoryIcon: $categoryIcon, subcategory: $subcategory, subcategoryName: $subcategoryName, unitOfMeasure: $unitOfMeasure, costPriceUsd: $costPriceUsd, salePriceUsd: $salePriceUsd, active: $active)';
}


}

/// @nodoc
abstract mixin class _$ProductDtoCopyWith<$Res> implements $ProductDtoCopyWith<$Res> {
  factory _$ProductDtoCopyWith(_ProductDto value, $Res Function(_ProductDto) _then) = __$ProductDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, int category, String categoryName, String categoryIcon, int? subcategory, String? subcategoryName, String unitOfMeasure,@DecimalConverter() Decimal costPriceUsd,@DecimalConverter() Decimal salePriceUsd, bool active
});




}
/// @nodoc
class __$ProductDtoCopyWithImpl<$Res>
    implements _$ProductDtoCopyWith<$Res> {
  __$ProductDtoCopyWithImpl(this._self, this._then);

  final _ProductDto _self;
  final $Res Function(_ProductDto) _then;

/// Create a copy of ProductDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? category = null,Object? categoryName = null,Object? categoryIcon = null,Object? subcategory = freezed,Object? subcategoryName = freezed,Object? unitOfMeasure = null,Object? costPriceUsd = null,Object? salePriceUsd = null,Object? active = null,}) {
  return _then(_ProductDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as int,categoryName: null == categoryName ? _self.categoryName : categoryName // ignore: cast_nullable_to_non_nullable
as String,categoryIcon: null == categoryIcon ? _self.categoryIcon : categoryIcon // ignore: cast_nullable_to_non_nullable
as String,subcategory: freezed == subcategory ? _self.subcategory : subcategory // ignore: cast_nullable_to_non_nullable
as int?,subcategoryName: freezed == subcategoryName ? _self.subcategoryName : subcategoryName // ignore: cast_nullable_to_non_nullable
as String?,unitOfMeasure: null == unitOfMeasure ? _self.unitOfMeasure : unitOfMeasure // ignore: cast_nullable_to_non_nullable
as String,costPriceUsd: null == costPriceUsd ? _self.costPriceUsd : costPriceUsd // ignore: cast_nullable_to_non_nullable
as Decimal,salePriceUsd: null == salePriceUsd ? _self.salePriceUsd : salePriceUsd // ignore: cast_nullable_to_non_nullable
as Decimal,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$InventorySettingsDto {

 String get minimumStockMode;
/// Create a copy of InventorySettingsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InventorySettingsDtoCopyWith<InventorySettingsDto> get copyWith => _$InventorySettingsDtoCopyWithImpl<InventorySettingsDto>(this as InventorySettingsDto, _$identity);

  /// Serializes this InventorySettingsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InventorySettingsDto&&(identical(other.minimumStockMode, minimumStockMode) || other.minimumStockMode == minimumStockMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,minimumStockMode);

@override
String toString() {
  return 'InventorySettingsDto(minimumStockMode: $minimumStockMode)';
}


}

/// @nodoc
abstract mixin class $InventorySettingsDtoCopyWith<$Res>  {
  factory $InventorySettingsDtoCopyWith(InventorySettingsDto value, $Res Function(InventorySettingsDto) _then) = _$InventorySettingsDtoCopyWithImpl;
@useResult
$Res call({
 String minimumStockMode
});




}
/// @nodoc
class _$InventorySettingsDtoCopyWithImpl<$Res>
    implements $InventorySettingsDtoCopyWith<$Res> {
  _$InventorySettingsDtoCopyWithImpl(this._self, this._then);

  final InventorySettingsDto _self;
  final $Res Function(InventorySettingsDto) _then;

/// Create a copy of InventorySettingsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minimumStockMode = null,}) {
  return _then(_self.copyWith(
minimumStockMode: null == minimumStockMode ? _self.minimumStockMode : minimumStockMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [InventorySettingsDto].
extension InventorySettingsDtoPatterns on InventorySettingsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InventorySettingsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InventorySettingsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InventorySettingsDto value)  $default,){
final _that = this;
switch (_that) {
case _InventorySettingsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InventorySettingsDto value)?  $default,){
final _that = this;
switch (_that) {
case _InventorySettingsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String minimumStockMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InventorySettingsDto() when $default != null:
return $default(_that.minimumStockMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String minimumStockMode)  $default,) {final _that = this;
switch (_that) {
case _InventorySettingsDto():
return $default(_that.minimumStockMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String minimumStockMode)?  $default,) {final _that = this;
switch (_that) {
case _InventorySettingsDto() when $default != null:
return $default(_that.minimumStockMode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InventorySettingsDto extends InventorySettingsDto {
  const _InventorySettingsDto({required this.minimumStockMode}): super._();
  factory _InventorySettingsDto.fromJson(Map<String, dynamic> json) => _$InventorySettingsDtoFromJson(json);

@override final  String minimumStockMode;

/// Create a copy of InventorySettingsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InventorySettingsDtoCopyWith<_InventorySettingsDto> get copyWith => __$InventorySettingsDtoCopyWithImpl<_InventorySettingsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InventorySettingsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _InventorySettingsDto&&(identical(other.minimumStockMode, minimumStockMode) || other.minimumStockMode == minimumStockMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,minimumStockMode);

@override
String toString() {
  return 'InventorySettingsDto(minimumStockMode: $minimumStockMode)';
}


}

/// @nodoc
abstract mixin class _$InventorySettingsDtoCopyWith<$Res> implements $InventorySettingsDtoCopyWith<$Res> {
  factory _$InventorySettingsDtoCopyWith(_InventorySettingsDto value, $Res Function(_InventorySettingsDto) _then) = __$InventorySettingsDtoCopyWithImpl;
@override @useResult
$Res call({
 String minimumStockMode
});




}
/// @nodoc
class __$InventorySettingsDtoCopyWithImpl<$Res>
    implements _$InventorySettingsDtoCopyWith<$Res> {
  __$InventorySettingsDtoCopyWithImpl(this._self, this._then);

  final _InventorySettingsDto _self;
  final $Res Function(_InventorySettingsDto) _then;

/// Create a copy of InventorySettingsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minimumStockMode = null,}) {
  return _then(_InventorySettingsDto(
minimumStockMode: null == minimumStockMode ? _self.minimumStockMode : minimumStockMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$BranchStockDto {

 int get id; int get product; String get productName; String get branch;@DecimalConverter() Decimal get currentStock;@DecimalConverter() Decimal get minimumStock;@DecimalConverter() Decimal? get manualMinimumStock; String get minimumStockSource;
/// Create a copy of BranchStockDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BranchStockDtoCopyWith<BranchStockDto> get copyWith => _$BranchStockDtoCopyWithImpl<BranchStockDto>(this as BranchStockDto, _$identity);

  /// Serializes this BranchStockDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BranchStockDto&&(identical(other.id, id) || other.id == id)&&(identical(other.product, product) || other.product == product)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.currentStock, currentStock) || other.currentStock == currentStock)&&(identical(other.minimumStock, minimumStock) || other.minimumStock == minimumStock)&&(identical(other.manualMinimumStock, manualMinimumStock) || other.manualMinimumStock == manualMinimumStock)&&(identical(other.minimumStockSource, minimumStockSource) || other.minimumStockSource == minimumStockSource));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,product,productName,branch,currentStock,minimumStock,manualMinimumStock,minimumStockSource);

@override
String toString() {
  return 'BranchStockDto(id: $id, product: $product, productName: $productName, branch: $branch, currentStock: $currentStock, minimumStock: $minimumStock, manualMinimumStock: $manualMinimumStock, minimumStockSource: $minimumStockSource)';
}


}

/// @nodoc
abstract mixin class $BranchStockDtoCopyWith<$Res>  {
  factory $BranchStockDtoCopyWith(BranchStockDto value, $Res Function(BranchStockDto) _then) = _$BranchStockDtoCopyWithImpl;
@useResult
$Res call({
 int id, int product, String productName, String branch,@DecimalConverter() Decimal currentStock,@DecimalConverter() Decimal minimumStock,@DecimalConverter() Decimal? manualMinimumStock, String minimumStockSource
});




}
/// @nodoc
class _$BranchStockDtoCopyWithImpl<$Res>
    implements $BranchStockDtoCopyWith<$Res> {
  _$BranchStockDtoCopyWithImpl(this._self, this._then);

  final BranchStockDto _self;
  final $Res Function(BranchStockDto) _then;

/// Create a copy of BranchStockDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? product = null,Object? productName = null,Object? branch = null,Object? currentStock = null,Object? minimumStock = null,Object? manualMinimumStock = freezed,Object? minimumStockSource = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as int,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,currentStock: null == currentStock ? _self.currentStock : currentStock // ignore: cast_nullable_to_non_nullable
as Decimal,minimumStock: null == minimumStock ? _self.minimumStock : minimumStock // ignore: cast_nullable_to_non_nullable
as Decimal,manualMinimumStock: freezed == manualMinimumStock ? _self.manualMinimumStock : manualMinimumStock // ignore: cast_nullable_to_non_nullable
as Decimal?,minimumStockSource: null == minimumStockSource ? _self.minimumStockSource : minimumStockSource // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BranchStockDto].
extension BranchStockDtoPatterns on BranchStockDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BranchStockDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BranchStockDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BranchStockDto value)  $default,){
final _that = this;
switch (_that) {
case _BranchStockDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BranchStockDto value)?  $default,){
final _that = this;
switch (_that) {
case _BranchStockDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int product,  String productName,  String branch, @DecimalConverter()  Decimal currentStock, @DecimalConverter()  Decimal minimumStock, @DecimalConverter()  Decimal? manualMinimumStock,  String minimumStockSource)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BranchStockDto() when $default != null:
return $default(_that.id,_that.product,_that.productName,_that.branch,_that.currentStock,_that.minimumStock,_that.manualMinimumStock,_that.minimumStockSource);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int product,  String productName,  String branch, @DecimalConverter()  Decimal currentStock, @DecimalConverter()  Decimal minimumStock, @DecimalConverter()  Decimal? manualMinimumStock,  String minimumStockSource)  $default,) {final _that = this;
switch (_that) {
case _BranchStockDto():
return $default(_that.id,_that.product,_that.productName,_that.branch,_that.currentStock,_that.minimumStock,_that.manualMinimumStock,_that.minimumStockSource);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int product,  String productName,  String branch, @DecimalConverter()  Decimal currentStock, @DecimalConverter()  Decimal minimumStock, @DecimalConverter()  Decimal? manualMinimumStock,  String minimumStockSource)?  $default,) {final _that = this;
switch (_that) {
case _BranchStockDto() when $default != null:
return $default(_that.id,_that.product,_that.productName,_that.branch,_that.currentStock,_that.minimumStock,_that.manualMinimumStock,_that.minimumStockSource);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BranchStockDto extends BranchStockDto {
  const _BranchStockDto({required this.id, required this.product, required this.productName, required this.branch, @DecimalConverter() required this.currentStock, @DecimalConverter() required this.minimumStock, @DecimalConverter() this.manualMinimumStock, this.minimumStockSource = 'MANUAL'}): super._();
  factory _BranchStockDto.fromJson(Map<String, dynamic> json) => _$BranchStockDtoFromJson(json);

@override final  int id;
@override final  int product;
@override final  String productName;
@override final  String branch;
@override@DecimalConverter() final  Decimal currentStock;
@override@DecimalConverter() final  Decimal minimumStock;
@override@DecimalConverter() final  Decimal? manualMinimumStock;
@override@JsonKey() final  String minimumStockSource;

/// Create a copy of BranchStockDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BranchStockDtoCopyWith<_BranchStockDto> get copyWith => __$BranchStockDtoCopyWithImpl<_BranchStockDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BranchStockDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BranchStockDto&&(identical(other.id, id) || other.id == id)&&(identical(other.product, product) || other.product == product)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.currentStock, currentStock) || other.currentStock == currentStock)&&(identical(other.minimumStock, minimumStock) || other.minimumStock == minimumStock)&&(identical(other.manualMinimumStock, manualMinimumStock) || other.manualMinimumStock == manualMinimumStock)&&(identical(other.minimumStockSource, minimumStockSource) || other.minimumStockSource == minimumStockSource));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,product,productName,branch,currentStock,minimumStock,manualMinimumStock,minimumStockSource);

@override
String toString() {
  return 'BranchStockDto(id: $id, product: $product, productName: $productName, branch: $branch, currentStock: $currentStock, minimumStock: $minimumStock, manualMinimumStock: $manualMinimumStock, minimumStockSource: $minimumStockSource)';
}


}

/// @nodoc
abstract mixin class _$BranchStockDtoCopyWith<$Res> implements $BranchStockDtoCopyWith<$Res> {
  factory _$BranchStockDtoCopyWith(_BranchStockDto value, $Res Function(_BranchStockDto) _then) = __$BranchStockDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, int product, String productName, String branch,@DecimalConverter() Decimal currentStock,@DecimalConverter() Decimal minimumStock,@DecimalConverter() Decimal? manualMinimumStock, String minimumStockSource
});




}
/// @nodoc
class __$BranchStockDtoCopyWithImpl<$Res>
    implements _$BranchStockDtoCopyWith<$Res> {
  __$BranchStockDtoCopyWithImpl(this._self, this._then);

  final _BranchStockDto _self;
  final $Res Function(_BranchStockDto) _then;

/// Create a copy of BranchStockDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? product = null,Object? productName = null,Object? branch = null,Object? currentStock = null,Object? minimumStock = null,Object? manualMinimumStock = freezed,Object? minimumStockSource = null,}) {
  return _then(_BranchStockDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as int,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,currentStock: null == currentStock ? _self.currentStock : currentStock // ignore: cast_nullable_to_non_nullable
as Decimal,minimumStock: null == minimumStock ? _self.minimumStock : minimumStock // ignore: cast_nullable_to_non_nullable
as Decimal,manualMinimumStock: freezed == manualMinimumStock ? _self.manualMinimumStock : manualMinimumStock // ignore: cast_nullable_to_non_nullable
as Decimal?,minimumStockSource: null == minimumStockSource ? _self.minimumStockSource : minimumStockSource // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CategoryDto {

 int get id; String get name; bool get active; String get icon;
/// Create a copy of CategoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryDtoCopyWith<CategoryDto> get copyWith => _$CategoryDtoCopyWithImpl<CategoryDto>(this as CategoryDto, _$identity);

  /// Serializes this CategoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.active, active) || other.active == active)&&(identical(other.icon, icon) || other.icon == icon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,active,icon);

@override
String toString() {
  return 'CategoryDto(id: $id, name: $name, active: $active, icon: $icon)';
}


}

/// @nodoc
abstract mixin class $CategoryDtoCopyWith<$Res>  {
  factory $CategoryDtoCopyWith(CategoryDto value, $Res Function(CategoryDto) _then) = _$CategoryDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name, bool active, String icon
});




}
/// @nodoc
class _$CategoryDtoCopyWithImpl<$Res>
    implements $CategoryDtoCopyWith<$Res> {
  _$CategoryDtoCopyWithImpl(this._self, this._then);

  final CategoryDto _self;
  final $Res Function(CategoryDto) _then;

/// Create a copy of CategoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? active = null,Object? icon = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CategoryDto].
extension CategoryDtoPatterns on CategoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryDto value)  $default,){
final _that = this;
switch (_that) {
case _CategoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  bool active,  String icon)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryDto() when $default != null:
return $default(_that.id,_that.name,_that.active,_that.icon);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  bool active,  String icon)  $default,) {final _that = this;
switch (_that) {
case _CategoryDto():
return $default(_that.id,_that.name,_that.active,_that.icon);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  bool active,  String icon)?  $default,) {final _that = this;
switch (_that) {
case _CategoryDto() when $default != null:
return $default(_that.id,_that.name,_that.active,_that.icon);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CategoryDto extends CategoryDto {
  const _CategoryDto({required this.id, required this.name, required this.active, this.icon = ''}): super._();
  factory _CategoryDto.fromJson(Map<String, dynamic> json) => _$CategoryDtoFromJson(json);

@override final  int id;
@override final  String name;
@override final  bool active;
@override@JsonKey() final  String icon;

/// Create a copy of CategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryDtoCopyWith<_CategoryDto> get copyWith => __$CategoryDtoCopyWithImpl<_CategoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CategoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.active, active) || other.active == active)&&(identical(other.icon, icon) || other.icon == icon));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,active,icon);

@override
String toString() {
  return 'CategoryDto(id: $id, name: $name, active: $active, icon: $icon)';
}


}

/// @nodoc
abstract mixin class _$CategoryDtoCopyWith<$Res> implements $CategoryDtoCopyWith<$Res> {
  factory _$CategoryDtoCopyWith(_CategoryDto value, $Res Function(_CategoryDto) _then) = __$CategoryDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, bool active, String icon
});




}
/// @nodoc
class __$CategoryDtoCopyWithImpl<$Res>
    implements _$CategoryDtoCopyWith<$Res> {
  __$CategoryDtoCopyWithImpl(this._self, this._then);

  final _CategoryDto _self;
  final $Res Function(_CategoryDto) _then;

/// Create a copy of CategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? active = null,Object? icon = null,}) {
  return _then(_CategoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SubcategoryDto {

 int get id; int get category; String get name; bool get active;
/// Create a copy of SubcategoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubcategoryDtoCopyWith<SubcategoryDto> get copyWith => _$SubcategoryDtoCopyWithImpl<SubcategoryDto>(this as SubcategoryDto, _$identity);

  /// Serializes this SubcategoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubcategoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.name, name) || other.name == name)&&(identical(other.active, active) || other.active == active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,category,name,active);

@override
String toString() {
  return 'SubcategoryDto(id: $id, category: $category, name: $name, active: $active)';
}


}

/// @nodoc
abstract mixin class $SubcategoryDtoCopyWith<$Res>  {
  factory $SubcategoryDtoCopyWith(SubcategoryDto value, $Res Function(SubcategoryDto) _then) = _$SubcategoryDtoCopyWithImpl;
@useResult
$Res call({
 int id, int category, String name, bool active
});




}
/// @nodoc
class _$SubcategoryDtoCopyWithImpl<$Res>
    implements $SubcategoryDtoCopyWith<$Res> {
  _$SubcategoryDtoCopyWithImpl(this._self, this._then);

  final SubcategoryDto _self;
  final $Res Function(SubcategoryDto) _then;

/// Create a copy of SubcategoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? category = null,Object? name = null,Object? active = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SubcategoryDto].
extension SubcategoryDtoPatterns on SubcategoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubcategoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubcategoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubcategoryDto value)  $default,){
final _that = this;
switch (_that) {
case _SubcategoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubcategoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _SubcategoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int category,  String name,  bool active)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubcategoryDto() when $default != null:
return $default(_that.id,_that.category,_that.name,_that.active);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int category,  String name,  bool active)  $default,) {final _that = this;
switch (_that) {
case _SubcategoryDto():
return $default(_that.id,_that.category,_that.name,_that.active);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int category,  String name,  bool active)?  $default,) {final _that = this;
switch (_that) {
case _SubcategoryDto() when $default != null:
return $default(_that.id,_that.category,_that.name,_that.active);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubcategoryDto extends SubcategoryDto {
  const _SubcategoryDto({required this.id, required this.category, required this.name, required this.active}): super._();
  factory _SubcategoryDto.fromJson(Map<String, dynamic> json) => _$SubcategoryDtoFromJson(json);

@override final  int id;
@override final  int category;
@override final  String name;
@override final  bool active;

/// Create a copy of SubcategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubcategoryDtoCopyWith<_SubcategoryDto> get copyWith => __$SubcategoryDtoCopyWithImpl<_SubcategoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubcategoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubcategoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.name, name) || other.name == name)&&(identical(other.active, active) || other.active == active));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,category,name,active);

@override
String toString() {
  return 'SubcategoryDto(id: $id, category: $category, name: $name, active: $active)';
}


}

/// @nodoc
abstract mixin class _$SubcategoryDtoCopyWith<$Res> implements $SubcategoryDtoCopyWith<$Res> {
  factory _$SubcategoryDtoCopyWith(_SubcategoryDto value, $Res Function(_SubcategoryDto) _then) = __$SubcategoryDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, int category, String name, bool active
});




}
/// @nodoc
class __$SubcategoryDtoCopyWithImpl<$Res>
    implements _$SubcategoryDtoCopyWith<$Res> {
  __$SubcategoryDtoCopyWithImpl(this._self, this._then);

  final _SubcategoryDto _self;
  final $Res Function(_SubcategoryDto) _then;

/// Create a copy of SubcategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? category = null,Object? name = null,Object? active = null,}) {
  return _then(_SubcategoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
