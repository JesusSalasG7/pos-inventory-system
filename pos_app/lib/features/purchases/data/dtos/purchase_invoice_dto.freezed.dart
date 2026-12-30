// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'purchase_invoice_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PurchaseInvoiceItemDto {

 int get id; int get product; String get productName; String get unitOfMeasure;@DecimalConverter() Decimal get quantity;@DecimalConverter() Decimal get unitCostInput;@DecimalConverter() Decimal get previousCostUsd;@DecimalConverter() Decimal get newCostUsd;@DecimalConverter() Decimal get costDiffUsd;@NullableDecimalConverter() Decimal? get costDiffPercent;@DecimalConverter() Decimal get subtotalUsd; bool get costUpdated;@DecimalConverter() Decimal get previousSalePriceUsd;@NullableDecimalConverter() Decimal? get newSalePriceUsd;
/// Create a copy of PurchaseInvoiceItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseInvoiceItemDtoCopyWith<PurchaseInvoiceItemDto> get copyWith => _$PurchaseInvoiceItemDtoCopyWithImpl<PurchaseInvoiceItemDto>(this as PurchaseInvoiceItemDto, _$identity);

  /// Serializes this PurchaseInvoiceItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseInvoiceItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.product, product) || other.product == product)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.unitOfMeasure, unitOfMeasure) || other.unitOfMeasure == unitOfMeasure)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitCostInput, unitCostInput) || other.unitCostInput == unitCostInput)&&(identical(other.previousCostUsd, previousCostUsd) || other.previousCostUsd == previousCostUsd)&&(identical(other.newCostUsd, newCostUsd) || other.newCostUsd == newCostUsd)&&(identical(other.costDiffUsd, costDiffUsd) || other.costDiffUsd == costDiffUsd)&&(identical(other.costDiffPercent, costDiffPercent) || other.costDiffPercent == costDiffPercent)&&(identical(other.subtotalUsd, subtotalUsd) || other.subtotalUsd == subtotalUsd)&&(identical(other.costUpdated, costUpdated) || other.costUpdated == costUpdated)&&(identical(other.previousSalePriceUsd, previousSalePriceUsd) || other.previousSalePriceUsd == previousSalePriceUsd)&&(identical(other.newSalePriceUsd, newSalePriceUsd) || other.newSalePriceUsd == newSalePriceUsd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,product,productName,unitOfMeasure,quantity,unitCostInput,previousCostUsd,newCostUsd,costDiffUsd,costDiffPercent,subtotalUsd,costUpdated,previousSalePriceUsd,newSalePriceUsd);

@override
String toString() {
  return 'PurchaseInvoiceItemDto(id: $id, product: $product, productName: $productName, unitOfMeasure: $unitOfMeasure, quantity: $quantity, unitCostInput: $unitCostInput, previousCostUsd: $previousCostUsd, newCostUsd: $newCostUsd, costDiffUsd: $costDiffUsd, costDiffPercent: $costDiffPercent, subtotalUsd: $subtotalUsd, costUpdated: $costUpdated, previousSalePriceUsd: $previousSalePriceUsd, newSalePriceUsd: $newSalePriceUsd)';
}


}

/// @nodoc
abstract mixin class $PurchaseInvoiceItemDtoCopyWith<$Res>  {
  factory $PurchaseInvoiceItemDtoCopyWith(PurchaseInvoiceItemDto value, $Res Function(PurchaseInvoiceItemDto) _then) = _$PurchaseInvoiceItemDtoCopyWithImpl;
@useResult
$Res call({
 int id, int product, String productName, String unitOfMeasure,@DecimalConverter() Decimal quantity,@DecimalConverter() Decimal unitCostInput,@DecimalConverter() Decimal previousCostUsd,@DecimalConverter() Decimal newCostUsd,@DecimalConverter() Decimal costDiffUsd,@NullableDecimalConverter() Decimal? costDiffPercent,@DecimalConverter() Decimal subtotalUsd, bool costUpdated,@DecimalConverter() Decimal previousSalePriceUsd,@NullableDecimalConverter() Decimal? newSalePriceUsd
});




}
/// @nodoc
class _$PurchaseInvoiceItemDtoCopyWithImpl<$Res>
    implements $PurchaseInvoiceItemDtoCopyWith<$Res> {
  _$PurchaseInvoiceItemDtoCopyWithImpl(this._self, this._then);

  final PurchaseInvoiceItemDto _self;
  final $Res Function(PurchaseInvoiceItemDto) _then;

/// Create a copy of PurchaseInvoiceItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? product = null,Object? productName = null,Object? unitOfMeasure = null,Object? quantity = null,Object? unitCostInput = null,Object? previousCostUsd = null,Object? newCostUsd = null,Object? costDiffUsd = null,Object? costDiffPercent = freezed,Object? subtotalUsd = null,Object? costUpdated = null,Object? previousSalePriceUsd = null,Object? newSalePriceUsd = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as int,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,unitOfMeasure: null == unitOfMeasure ? _self.unitOfMeasure : unitOfMeasure // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Decimal,unitCostInput: null == unitCostInput ? _self.unitCostInput : unitCostInput // ignore: cast_nullable_to_non_nullable
as Decimal,previousCostUsd: null == previousCostUsd ? _self.previousCostUsd : previousCostUsd // ignore: cast_nullable_to_non_nullable
as Decimal,newCostUsd: null == newCostUsd ? _self.newCostUsd : newCostUsd // ignore: cast_nullable_to_non_nullable
as Decimal,costDiffUsd: null == costDiffUsd ? _self.costDiffUsd : costDiffUsd // ignore: cast_nullable_to_non_nullable
as Decimal,costDiffPercent: freezed == costDiffPercent ? _self.costDiffPercent : costDiffPercent // ignore: cast_nullable_to_non_nullable
as Decimal?,subtotalUsd: null == subtotalUsd ? _self.subtotalUsd : subtotalUsd // ignore: cast_nullable_to_non_nullable
as Decimal,costUpdated: null == costUpdated ? _self.costUpdated : costUpdated // ignore: cast_nullable_to_non_nullable
as bool,previousSalePriceUsd: null == previousSalePriceUsd ? _self.previousSalePriceUsd : previousSalePriceUsd // ignore: cast_nullable_to_non_nullable
as Decimal,newSalePriceUsd: freezed == newSalePriceUsd ? _self.newSalePriceUsd : newSalePriceUsd // ignore: cast_nullable_to_non_nullable
as Decimal?,
  ));
}

}


/// Adds pattern-matching-related methods to [PurchaseInvoiceItemDto].
extension PurchaseInvoiceItemDtoPatterns on PurchaseInvoiceItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseInvoiceItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseInvoiceItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseInvoiceItemDto value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseInvoiceItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseInvoiceItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseInvoiceItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int product,  String productName,  String unitOfMeasure, @DecimalConverter()  Decimal quantity, @DecimalConverter()  Decimal unitCostInput, @DecimalConverter()  Decimal previousCostUsd, @DecimalConverter()  Decimal newCostUsd, @DecimalConverter()  Decimal costDiffUsd, @NullableDecimalConverter()  Decimal? costDiffPercent, @DecimalConverter()  Decimal subtotalUsd,  bool costUpdated, @DecimalConverter()  Decimal previousSalePriceUsd, @NullableDecimalConverter()  Decimal? newSalePriceUsd)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseInvoiceItemDto() when $default != null:
return $default(_that.id,_that.product,_that.productName,_that.unitOfMeasure,_that.quantity,_that.unitCostInput,_that.previousCostUsd,_that.newCostUsd,_that.costDiffUsd,_that.costDiffPercent,_that.subtotalUsd,_that.costUpdated,_that.previousSalePriceUsd,_that.newSalePriceUsd);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int product,  String productName,  String unitOfMeasure, @DecimalConverter()  Decimal quantity, @DecimalConverter()  Decimal unitCostInput, @DecimalConverter()  Decimal previousCostUsd, @DecimalConverter()  Decimal newCostUsd, @DecimalConverter()  Decimal costDiffUsd, @NullableDecimalConverter()  Decimal? costDiffPercent, @DecimalConverter()  Decimal subtotalUsd,  bool costUpdated, @DecimalConverter()  Decimal previousSalePriceUsd, @NullableDecimalConverter()  Decimal? newSalePriceUsd)  $default,) {final _that = this;
switch (_that) {
case _PurchaseInvoiceItemDto():
return $default(_that.id,_that.product,_that.productName,_that.unitOfMeasure,_that.quantity,_that.unitCostInput,_that.previousCostUsd,_that.newCostUsd,_that.costDiffUsd,_that.costDiffPercent,_that.subtotalUsd,_that.costUpdated,_that.previousSalePriceUsd,_that.newSalePriceUsd);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int product,  String productName,  String unitOfMeasure, @DecimalConverter()  Decimal quantity, @DecimalConverter()  Decimal unitCostInput, @DecimalConverter()  Decimal previousCostUsd, @DecimalConverter()  Decimal newCostUsd, @DecimalConverter()  Decimal costDiffUsd, @NullableDecimalConverter()  Decimal? costDiffPercent, @DecimalConverter()  Decimal subtotalUsd,  bool costUpdated, @DecimalConverter()  Decimal previousSalePriceUsd, @NullableDecimalConverter()  Decimal? newSalePriceUsd)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseInvoiceItemDto() when $default != null:
return $default(_that.id,_that.product,_that.productName,_that.unitOfMeasure,_that.quantity,_that.unitCostInput,_that.previousCostUsd,_that.newCostUsd,_that.costDiffUsd,_that.costDiffPercent,_that.subtotalUsd,_that.costUpdated,_that.previousSalePriceUsd,_that.newSalePriceUsd);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseInvoiceItemDto extends PurchaseInvoiceItemDto {
  const _PurchaseInvoiceItemDto({required this.id, required this.product, required this.productName, required this.unitOfMeasure, @DecimalConverter() required this.quantity, @DecimalConverter() required this.unitCostInput, @DecimalConverter() required this.previousCostUsd, @DecimalConverter() required this.newCostUsd, @DecimalConverter() required this.costDiffUsd, @NullableDecimalConverter() this.costDiffPercent, @DecimalConverter() required this.subtotalUsd, required this.costUpdated, @DecimalConverter() required this.previousSalePriceUsd, @NullableDecimalConverter() this.newSalePriceUsd}): super._();
  factory _PurchaseInvoiceItemDto.fromJson(Map<String, dynamic> json) => _$PurchaseInvoiceItemDtoFromJson(json);

@override final  int id;
@override final  int product;
@override final  String productName;
@override final  String unitOfMeasure;
@override@DecimalConverter() final  Decimal quantity;
@override@DecimalConverter() final  Decimal unitCostInput;
@override@DecimalConverter() final  Decimal previousCostUsd;
@override@DecimalConverter() final  Decimal newCostUsd;
@override@DecimalConverter() final  Decimal costDiffUsd;
@override@NullableDecimalConverter() final  Decimal? costDiffPercent;
@override@DecimalConverter() final  Decimal subtotalUsd;
@override final  bool costUpdated;
@override@DecimalConverter() final  Decimal previousSalePriceUsd;
@override@NullableDecimalConverter() final  Decimal? newSalePriceUsd;

/// Create a copy of PurchaseInvoiceItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseInvoiceItemDtoCopyWith<_PurchaseInvoiceItemDto> get copyWith => __$PurchaseInvoiceItemDtoCopyWithImpl<_PurchaseInvoiceItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseInvoiceItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseInvoiceItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.product, product) || other.product == product)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.unitOfMeasure, unitOfMeasure) || other.unitOfMeasure == unitOfMeasure)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitCostInput, unitCostInput) || other.unitCostInput == unitCostInput)&&(identical(other.previousCostUsd, previousCostUsd) || other.previousCostUsd == previousCostUsd)&&(identical(other.newCostUsd, newCostUsd) || other.newCostUsd == newCostUsd)&&(identical(other.costDiffUsd, costDiffUsd) || other.costDiffUsd == costDiffUsd)&&(identical(other.costDiffPercent, costDiffPercent) || other.costDiffPercent == costDiffPercent)&&(identical(other.subtotalUsd, subtotalUsd) || other.subtotalUsd == subtotalUsd)&&(identical(other.costUpdated, costUpdated) || other.costUpdated == costUpdated)&&(identical(other.previousSalePriceUsd, previousSalePriceUsd) || other.previousSalePriceUsd == previousSalePriceUsd)&&(identical(other.newSalePriceUsd, newSalePriceUsd) || other.newSalePriceUsd == newSalePriceUsd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,product,productName,unitOfMeasure,quantity,unitCostInput,previousCostUsd,newCostUsd,costDiffUsd,costDiffPercent,subtotalUsd,costUpdated,previousSalePriceUsd,newSalePriceUsd);

@override
String toString() {
  return 'PurchaseInvoiceItemDto(id: $id, product: $product, productName: $productName, unitOfMeasure: $unitOfMeasure, quantity: $quantity, unitCostInput: $unitCostInput, previousCostUsd: $previousCostUsd, newCostUsd: $newCostUsd, costDiffUsd: $costDiffUsd, costDiffPercent: $costDiffPercent, subtotalUsd: $subtotalUsd, costUpdated: $costUpdated, previousSalePriceUsd: $previousSalePriceUsd, newSalePriceUsd: $newSalePriceUsd)';
}


}

/// @nodoc
abstract mixin class _$PurchaseInvoiceItemDtoCopyWith<$Res> implements $PurchaseInvoiceItemDtoCopyWith<$Res> {
  factory _$PurchaseInvoiceItemDtoCopyWith(_PurchaseInvoiceItemDto value, $Res Function(_PurchaseInvoiceItemDto) _then) = __$PurchaseInvoiceItemDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, int product, String productName, String unitOfMeasure,@DecimalConverter() Decimal quantity,@DecimalConverter() Decimal unitCostInput,@DecimalConverter() Decimal previousCostUsd,@DecimalConverter() Decimal newCostUsd,@DecimalConverter() Decimal costDiffUsd,@NullableDecimalConverter() Decimal? costDiffPercent,@DecimalConverter() Decimal subtotalUsd, bool costUpdated,@DecimalConverter() Decimal previousSalePriceUsd,@NullableDecimalConverter() Decimal? newSalePriceUsd
});




}
/// @nodoc
class __$PurchaseInvoiceItemDtoCopyWithImpl<$Res>
    implements _$PurchaseInvoiceItemDtoCopyWith<$Res> {
  __$PurchaseInvoiceItemDtoCopyWithImpl(this._self, this._then);

  final _PurchaseInvoiceItemDto _self;
  final $Res Function(_PurchaseInvoiceItemDto) _then;

/// Create a copy of PurchaseInvoiceItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? product = null,Object? productName = null,Object? unitOfMeasure = null,Object? quantity = null,Object? unitCostInput = null,Object? previousCostUsd = null,Object? newCostUsd = null,Object? costDiffUsd = null,Object? costDiffPercent = freezed,Object? subtotalUsd = null,Object? costUpdated = null,Object? previousSalePriceUsd = null,Object? newSalePriceUsd = freezed,}) {
  return _then(_PurchaseInvoiceItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as int,productName: null == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String,unitOfMeasure: null == unitOfMeasure ? _self.unitOfMeasure : unitOfMeasure // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Decimal,unitCostInput: null == unitCostInput ? _self.unitCostInput : unitCostInput // ignore: cast_nullable_to_non_nullable
as Decimal,previousCostUsd: null == previousCostUsd ? _self.previousCostUsd : previousCostUsd // ignore: cast_nullable_to_non_nullable
as Decimal,newCostUsd: null == newCostUsd ? _self.newCostUsd : newCostUsd // ignore: cast_nullable_to_non_nullable
as Decimal,costDiffUsd: null == costDiffUsd ? _self.costDiffUsd : costDiffUsd // ignore: cast_nullable_to_non_nullable
as Decimal,costDiffPercent: freezed == costDiffPercent ? _self.costDiffPercent : costDiffPercent // ignore: cast_nullable_to_non_nullable
as Decimal?,subtotalUsd: null == subtotalUsd ? _self.subtotalUsd : subtotalUsd // ignore: cast_nullable_to_non_nullable
as Decimal,costUpdated: null == costUpdated ? _self.costUpdated : costUpdated // ignore: cast_nullable_to_non_nullable
as bool,previousSalePriceUsd: null == previousSalePriceUsd ? _self.previousSalePriceUsd : previousSalePriceUsd // ignore: cast_nullable_to_non_nullable
as Decimal,newSalePriceUsd: freezed == newSalePriceUsd ? _self.newSalePriceUsd : newSalePriceUsd // ignore: cast_nullable_to_non_nullable
as Decimal?,
  ));
}


}


/// @nodoc
mixin _$PurchaseInvoiceDto {

 int get id; String get branch; String get supplierName; String get invoiceNumber; String get invoiceDate; String get currency;@NullableDecimalConverter() Decimal? get exchangeRateUsed;@DecimalConverter() Decimal get totalUsd;@DecimalConverter() Decimal get totalVes; String get notes; int get createdBy; DateTime get createdAt; List<PurchaseInvoiceItemDto> get items;
/// Create a copy of PurchaseInvoiceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseInvoiceDtoCopyWith<PurchaseInvoiceDto> get copyWith => _$PurchaseInvoiceDtoCopyWithImpl<PurchaseInvoiceDto>(this as PurchaseInvoiceDto, _$identity);

  /// Serializes this PurchaseInvoiceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseInvoiceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.supplierName, supplierName) || other.supplierName == supplierName)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.invoiceDate, invoiceDate) || other.invoiceDate == invoiceDate)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.exchangeRateUsed, exchangeRateUsed) || other.exchangeRateUsed == exchangeRateUsed)&&(identical(other.totalUsd, totalUsd) || other.totalUsd == totalUsd)&&(identical(other.totalVes, totalVes) || other.totalVes == totalVes)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,branch,supplierName,invoiceNumber,invoiceDate,currency,exchangeRateUsed,totalUsd,totalVes,notes,createdBy,createdAt,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'PurchaseInvoiceDto(id: $id, branch: $branch, supplierName: $supplierName, invoiceNumber: $invoiceNumber, invoiceDate: $invoiceDate, currency: $currency, exchangeRateUsed: $exchangeRateUsed, totalUsd: $totalUsd, totalVes: $totalVes, notes: $notes, createdBy: $createdBy, createdAt: $createdAt, items: $items)';
}


}

/// @nodoc
abstract mixin class $PurchaseInvoiceDtoCopyWith<$Res>  {
  factory $PurchaseInvoiceDtoCopyWith(PurchaseInvoiceDto value, $Res Function(PurchaseInvoiceDto) _then) = _$PurchaseInvoiceDtoCopyWithImpl;
@useResult
$Res call({
 int id, String branch, String supplierName, String invoiceNumber, String invoiceDate, String currency,@NullableDecimalConverter() Decimal? exchangeRateUsed,@DecimalConverter() Decimal totalUsd,@DecimalConverter() Decimal totalVes, String notes, int createdBy, DateTime createdAt, List<PurchaseInvoiceItemDto> items
});




}
/// @nodoc
class _$PurchaseInvoiceDtoCopyWithImpl<$Res>
    implements $PurchaseInvoiceDtoCopyWith<$Res> {
  _$PurchaseInvoiceDtoCopyWithImpl(this._self, this._then);

  final PurchaseInvoiceDto _self;
  final $Res Function(PurchaseInvoiceDto) _then;

/// Create a copy of PurchaseInvoiceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? branch = null,Object? supplierName = null,Object? invoiceNumber = null,Object? invoiceDate = null,Object? currency = null,Object? exchangeRateUsed = freezed,Object? totalUsd = null,Object? totalVes = null,Object? notes = null,Object? createdBy = null,Object? createdAt = null,Object? items = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,supplierName: null == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,invoiceDate: null == invoiceDate ? _self.invoiceDate : invoiceDate // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,exchangeRateUsed: freezed == exchangeRateUsed ? _self.exchangeRateUsed : exchangeRateUsed // ignore: cast_nullable_to_non_nullable
as Decimal?,totalUsd: null == totalUsd ? _self.totalUsd : totalUsd // ignore: cast_nullable_to_non_nullable
as Decimal,totalVes: null == totalVes ? _self.totalVes : totalVes // ignore: cast_nullable_to_non_nullable
as Decimal,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PurchaseInvoiceItemDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [PurchaseInvoiceDto].
extension PurchaseInvoiceDtoPatterns on PurchaseInvoiceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseInvoiceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseInvoiceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseInvoiceDto value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseInvoiceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseInvoiceDto value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseInvoiceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String branch,  String supplierName,  String invoiceNumber,  String invoiceDate,  String currency, @NullableDecimalConverter()  Decimal? exchangeRateUsed, @DecimalConverter()  Decimal totalUsd, @DecimalConverter()  Decimal totalVes,  String notes,  int createdBy,  DateTime createdAt,  List<PurchaseInvoiceItemDto> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseInvoiceDto() when $default != null:
return $default(_that.id,_that.branch,_that.supplierName,_that.invoiceNumber,_that.invoiceDate,_that.currency,_that.exchangeRateUsed,_that.totalUsd,_that.totalVes,_that.notes,_that.createdBy,_that.createdAt,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String branch,  String supplierName,  String invoiceNumber,  String invoiceDate,  String currency, @NullableDecimalConverter()  Decimal? exchangeRateUsed, @DecimalConverter()  Decimal totalUsd, @DecimalConverter()  Decimal totalVes,  String notes,  int createdBy,  DateTime createdAt,  List<PurchaseInvoiceItemDto> items)  $default,) {final _that = this;
switch (_that) {
case _PurchaseInvoiceDto():
return $default(_that.id,_that.branch,_that.supplierName,_that.invoiceNumber,_that.invoiceDate,_that.currency,_that.exchangeRateUsed,_that.totalUsd,_that.totalVes,_that.notes,_that.createdBy,_that.createdAt,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String branch,  String supplierName,  String invoiceNumber,  String invoiceDate,  String currency, @NullableDecimalConverter()  Decimal? exchangeRateUsed, @DecimalConverter()  Decimal totalUsd, @DecimalConverter()  Decimal totalVes,  String notes,  int createdBy,  DateTime createdAt,  List<PurchaseInvoiceItemDto> items)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseInvoiceDto() when $default != null:
return $default(_that.id,_that.branch,_that.supplierName,_that.invoiceNumber,_that.invoiceDate,_that.currency,_that.exchangeRateUsed,_that.totalUsd,_that.totalVes,_that.notes,_that.createdBy,_that.createdAt,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseInvoiceDto extends PurchaseInvoiceDto {
  const _PurchaseInvoiceDto({required this.id, required this.branch, this.supplierName = '', this.invoiceNumber = '', required this.invoiceDate, required this.currency, @NullableDecimalConverter() this.exchangeRateUsed, @DecimalConverter() required this.totalUsd, @DecimalConverter() required this.totalVes, this.notes = '', required this.createdBy, required this.createdAt, required final  List<PurchaseInvoiceItemDto> items}): _items = items,super._();
  factory _PurchaseInvoiceDto.fromJson(Map<String, dynamic> json) => _$PurchaseInvoiceDtoFromJson(json);

@override final  int id;
@override final  String branch;
@override@JsonKey() final  String supplierName;
@override@JsonKey() final  String invoiceNumber;
@override final  String invoiceDate;
@override final  String currency;
@override@NullableDecimalConverter() final  Decimal? exchangeRateUsed;
@override@DecimalConverter() final  Decimal totalUsd;
@override@DecimalConverter() final  Decimal totalVes;
@override@JsonKey() final  String notes;
@override final  int createdBy;
@override final  DateTime createdAt;
 final  List<PurchaseInvoiceItemDto> _items;
@override List<PurchaseInvoiceItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of PurchaseInvoiceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseInvoiceDtoCopyWith<_PurchaseInvoiceDto> get copyWith => __$PurchaseInvoiceDtoCopyWithImpl<_PurchaseInvoiceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseInvoiceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseInvoiceDto&&(identical(other.id, id) || other.id == id)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.supplierName, supplierName) || other.supplierName == supplierName)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.invoiceDate, invoiceDate) || other.invoiceDate == invoiceDate)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.exchangeRateUsed, exchangeRateUsed) || other.exchangeRateUsed == exchangeRateUsed)&&(identical(other.totalUsd, totalUsd) || other.totalUsd == totalUsd)&&(identical(other.totalVes, totalVes) || other.totalVes == totalVes)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,branch,supplierName,invoiceNumber,invoiceDate,currency,exchangeRateUsed,totalUsd,totalVes,notes,createdBy,createdAt,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'PurchaseInvoiceDto(id: $id, branch: $branch, supplierName: $supplierName, invoiceNumber: $invoiceNumber, invoiceDate: $invoiceDate, currency: $currency, exchangeRateUsed: $exchangeRateUsed, totalUsd: $totalUsd, totalVes: $totalVes, notes: $notes, createdBy: $createdBy, createdAt: $createdAt, items: $items)';
}


}

/// @nodoc
abstract mixin class _$PurchaseInvoiceDtoCopyWith<$Res> implements $PurchaseInvoiceDtoCopyWith<$Res> {
  factory _$PurchaseInvoiceDtoCopyWith(_PurchaseInvoiceDto value, $Res Function(_PurchaseInvoiceDto) _then) = __$PurchaseInvoiceDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String branch, String supplierName, String invoiceNumber, String invoiceDate, String currency,@NullableDecimalConverter() Decimal? exchangeRateUsed,@DecimalConverter() Decimal totalUsd,@DecimalConverter() Decimal totalVes, String notes, int createdBy, DateTime createdAt, List<PurchaseInvoiceItemDto> items
});




}
/// @nodoc
class __$PurchaseInvoiceDtoCopyWithImpl<$Res>
    implements _$PurchaseInvoiceDtoCopyWith<$Res> {
  __$PurchaseInvoiceDtoCopyWithImpl(this._self, this._then);

  final _PurchaseInvoiceDto _self;
  final $Res Function(_PurchaseInvoiceDto) _then;

/// Create a copy of PurchaseInvoiceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? branch = null,Object? supplierName = null,Object? invoiceNumber = null,Object? invoiceDate = null,Object? currency = null,Object? exchangeRateUsed = freezed,Object? totalUsd = null,Object? totalVes = null,Object? notes = null,Object? createdBy = null,Object? createdAt = null,Object? items = null,}) {
  return _then(_PurchaseInvoiceDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,supplierName: null == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,invoiceDate: null == invoiceDate ? _self.invoiceDate : invoiceDate // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,exchangeRateUsed: freezed == exchangeRateUsed ? _self.exchangeRateUsed : exchangeRateUsed // ignore: cast_nullable_to_non_nullable
as Decimal?,totalUsd: null == totalUsd ? _self.totalUsd : totalUsd // ignore: cast_nullable_to_non_nullable
as Decimal,totalVes: null == totalVes ? _self.totalVes : totalVes // ignore: cast_nullable_to_non_nullable
as Decimal,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PurchaseInvoiceItemDto>,
  ));
}


}

// dart format on
