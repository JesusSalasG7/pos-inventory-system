// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductDto _$ProductDtoFromJson(Map<String, dynamic> json) => _ProductDto(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  category: (json['category'] as num).toInt(),
  categoryName: json['category_name'] as String,
  categoryIcon: json['category_icon'] as String? ?? '',
  subcategory: (json['subcategory'] as num?)?.toInt(),
  subcategoryName: json['subcategory_name'] as String?,
  unitOfMeasure: json['unit_of_measure'] as String,
  costPriceUsd: const DecimalConverter().fromJson(
    json['cost_price_usd'] as String,
  ),
  salePriceUsd: const DecimalConverter().fromJson(
    json['sale_price_usd'] as String,
  ),
  active: json['active'] as bool,
);

Map<String, dynamic> _$ProductDtoToJson(_ProductDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'category': instance.category,
      'category_name': instance.categoryName,
      'category_icon': instance.categoryIcon,
      'subcategory': instance.subcategory,
      'subcategory_name': instance.subcategoryName,
      'unit_of_measure': instance.unitOfMeasure,
      'cost_price_usd': const DecimalConverter().toJson(instance.costPriceUsd),
      'sale_price_usd': const DecimalConverter().toJson(instance.salePriceUsd),
      'active': instance.active,
    };

_InventorySettingsDto _$InventorySettingsDtoFromJson(
  Map<String, dynamic> json,
) => _InventorySettingsDto(
  minimumStockMode: json['minimum_stock_mode'] as String,
);

Map<String, dynamic> _$InventorySettingsDtoToJson(
  _InventorySettingsDto instance,
) => <String, dynamic>{'minimum_stock_mode': instance.minimumStockMode};

_BranchStockDto _$BranchStockDtoFromJson(Map<String, dynamic> json) =>
    _BranchStockDto(
      id: (json['id'] as num).toInt(),
      product: (json['product'] as num).toInt(),
      productName: json['product_name'] as String,
      branch: json['branch'] as String,
      currentStock: const DecimalConverter().fromJson(
        json['current_stock'] as String,
      ),
      minimumStock: const DecimalConverter().fromJson(
        json['minimum_stock'] as String,
      ),
      manualMinimumStock: _$JsonConverterFromJson<String, Decimal>(
        json['manual_minimum_stock'],
        const DecimalConverter().fromJson,
      ),
      minimumStockSource: json['minimum_stock_source'] as String? ?? 'MANUAL',
    );

Map<String, dynamic> _$BranchStockDtoToJson(_BranchStockDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'product': instance.product,
      'product_name': instance.productName,
      'branch': instance.branch,
      'current_stock': const DecimalConverter().toJson(instance.currentStock),
      'minimum_stock': const DecimalConverter().toJson(instance.minimumStock),
      'manual_minimum_stock': _$JsonConverterToJson<String, Decimal>(
        instance.manualMinimumStock,
        const DecimalConverter().toJson,
      ),
      'minimum_stock_source': instance.minimumStockSource,
    };

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

_CategoryDto _$CategoryDtoFromJson(Map<String, dynamic> json) => _CategoryDto(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  active: json['active'] as bool,
  icon: json['icon'] as String? ?? '',
);

Map<String, dynamic> _$CategoryDtoToJson(_CategoryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'active': instance.active,
      'icon': instance.icon,
    };

_SubcategoryDto _$SubcategoryDtoFromJson(Map<String, dynamic> json) =>
    _SubcategoryDto(
      id: (json['id'] as num).toInt(),
      category: (json['category'] as num).toInt(),
      name: json['name'] as String,
      active: json['active'] as bool,
    );

Map<String, dynamic> _$SubcategoryDtoToJson(_SubcategoryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': instance.category,
      'name': instance.name,
      'active': instance.active,
    };
