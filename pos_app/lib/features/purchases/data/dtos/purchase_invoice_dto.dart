import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pos_app/core/currency/decimal_converter.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/features/purchases/domain/entities/purchase_invoice.dart';

part 'purchase_invoice_dto.freezed.dart';
part 'purchase_invoice_dto.g.dart';

@freezed
abstract class PurchaseInvoiceItemDto with _$PurchaseInvoiceItemDto {
  const factory PurchaseInvoiceItemDto({
    required int id,
    required int product,
    required String productName,
    required String unitOfMeasure,
    @DecimalConverter() required Decimal quantity,
    @DecimalConverter() required Decimal unitCostInput,
    @DecimalConverter() required Decimal previousCostUsd,
    @DecimalConverter() required Decimal newCostUsd,
    @DecimalConverter() required Decimal costDiffUsd,
    @NullableDecimalConverter() Decimal? costDiffPercent,
    @DecimalConverter() required Decimal subtotalUsd,
    required bool costUpdated,
    @DecimalConverter() required Decimal previousSalePriceUsd,
    @NullableDecimalConverter() Decimal? newSalePriceUsd,
  }) = _PurchaseInvoiceItemDto;

  const PurchaseInvoiceItemDto._();

  factory PurchaseInvoiceItemDto.fromJson(Map<String, dynamic> json) =>
      _$PurchaseInvoiceItemDtoFromJson(json);

  PurchaseInvoiceItem toEntity() => PurchaseInvoiceItem(
    id: id,
    productId: product,
    productName: productName,
    unit: UnitOfMeasure.fromApi(unitOfMeasure),
    quantity: quantity,
    unitCostInput: unitCostInput,
    previousCostUsd: previousCostUsd,
    newCostUsd: newCostUsd,
    costDiffUsd: costDiffUsd,
    costDiffPercent: costDiffPercent,
    subtotalUsd: subtotalUsd,
    costUpdated: costUpdated,
    previousSalePriceUsd: previousSalePriceUsd,
    newSalePriceUsd: newSalePriceUsd,
  );
}

@freezed
abstract class PurchaseInvoiceDto with _$PurchaseInvoiceDto {
  const factory PurchaseInvoiceDto({
    required int id,
    required String branch,
    @Default('') String supplierName,
    @Default('') String invoiceNumber,
    required String invoiceDate,
    required String currency,
    @NullableDecimalConverter() Decimal? exchangeRateUsed,
    @DecimalConverter() required Decimal totalUsd,
    @DecimalConverter() required Decimal totalVes,
    @Default('') String notes,
    required int createdBy,
    required DateTime createdAt,
    required List<PurchaseInvoiceItemDto> items,
  }) = _PurchaseInvoiceDto;

  const PurchaseInvoiceDto._();

  factory PurchaseInvoiceDto.fromJson(Map<String, dynamic> json) =>
      _$PurchaseInvoiceDtoFromJson(json);

  PurchaseInvoice toEntity() => PurchaseInvoice(
    id: id,
    branchCode: branch,
    supplierName: supplierName,
    invoiceNumber: invoiceNumber,
    invoiceDate: DateTime.parse(invoiceDate),
    currency: Currency.fromApi(currency),
    exchangeRateUsed: exchangeRateUsed,
    totalUsd: totalUsd,
    totalVes: totalVes,
    notes: notes,
    createdById: createdBy,
    createdAt: createdAt,
    items: [for (final item in items) item.toEntity()],
  );
}
