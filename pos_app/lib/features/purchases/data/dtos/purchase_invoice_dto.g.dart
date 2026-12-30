// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_invoice_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PurchaseInvoiceItemDto _$PurchaseInvoiceItemDtoFromJson(
  Map<String, dynamic> json,
) => _PurchaseInvoiceItemDto(
  id: (json['id'] as num).toInt(),
  product: (json['product'] as num).toInt(),
  productName: json['product_name'] as String,
  unitOfMeasure: json['unit_of_measure'] as String,
  quantity: const DecimalConverter().fromJson(json['quantity'] as String),
  unitCostInput: const DecimalConverter().fromJson(
    json['unit_cost_input'] as String,
  ),
  previousCostUsd: const DecimalConverter().fromJson(
    json['previous_cost_usd'] as String,
  ),
  newCostUsd: const DecimalConverter().fromJson(json['new_cost_usd'] as String),
  costDiffUsd: const DecimalConverter().fromJson(
    json['cost_diff_usd'] as String,
  ),
  costDiffPercent: const NullableDecimalConverter().fromJson(
    json['cost_diff_percent'] as String?,
  ),
  subtotalUsd: const DecimalConverter().fromJson(
    json['subtotal_usd'] as String,
  ),
  costUpdated: json['cost_updated'] as bool,
  previousSalePriceUsd: const DecimalConverter().fromJson(
    json['previous_sale_price_usd'] as String,
  ),
  newSalePriceUsd: const NullableDecimalConverter().fromJson(
    json['new_sale_price_usd'] as String?,
  ),
);

Map<String, dynamic> _$PurchaseInvoiceItemDtoToJson(
  _PurchaseInvoiceItemDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'product': instance.product,
  'product_name': instance.productName,
  'unit_of_measure': instance.unitOfMeasure,
  'quantity': const DecimalConverter().toJson(instance.quantity),
  'unit_cost_input': const DecimalConverter().toJson(instance.unitCostInput),
  'previous_cost_usd': const DecimalConverter().toJson(
    instance.previousCostUsd,
  ),
  'new_cost_usd': const DecimalConverter().toJson(instance.newCostUsd),
  'cost_diff_usd': const DecimalConverter().toJson(instance.costDiffUsd),
  'cost_diff_percent': const NullableDecimalConverter().toJson(
    instance.costDiffPercent,
  ),
  'subtotal_usd': const DecimalConverter().toJson(instance.subtotalUsd),
  'cost_updated': instance.costUpdated,
  'previous_sale_price_usd': const DecimalConverter().toJson(
    instance.previousSalePriceUsd,
  ),
  'new_sale_price_usd': const NullableDecimalConverter().toJson(
    instance.newSalePriceUsd,
  ),
};

_PurchaseInvoiceDto _$PurchaseInvoiceDtoFromJson(Map<String, dynamic> json) =>
    _PurchaseInvoiceDto(
      id: (json['id'] as num).toInt(),
      branch: json['branch'] as String,
      supplierName: json['supplier_name'] as String? ?? '',
      invoiceNumber: json['invoice_number'] as String? ?? '',
      invoiceDate: json['invoice_date'] as String,
      currency: json['currency'] as String,
      exchangeRateUsed: const NullableDecimalConverter().fromJson(
        json['exchange_rate_used'] as String?,
      ),
      totalUsd: const DecimalConverter().fromJson(json['total_usd'] as String),
      totalVes: const DecimalConverter().fromJson(json['total_ves'] as String),
      notes: json['notes'] as String? ?? '',
      createdBy: (json['created_by'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
      items: (json['items'] as List<dynamic>)
          .map(
            (e) => PurchaseInvoiceItemDto.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );

Map<String, dynamic> _$PurchaseInvoiceDtoToJson(_PurchaseInvoiceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'branch': instance.branch,
      'supplier_name': instance.supplierName,
      'invoice_number': instance.invoiceNumber,
      'invoice_date': instance.invoiceDate,
      'currency': instance.currency,
      'exchange_rate_used': const NullableDecimalConverter().toJson(
        instance.exchangeRateUsed,
      ),
      'total_usd': const DecimalConverter().toJson(instance.totalUsd),
      'total_ves': const DecimalConverter().toJson(instance.totalVes),
      'notes': instance.notes,
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
      'items': instance.items.map((e) => e.toJson()).toList(),
    };
