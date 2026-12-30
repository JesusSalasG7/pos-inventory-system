import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:pos_app/core/domain/enums.dart';

/// Tendencia de costo comparando el nuevo costo con el registrado en el catálogo.
enum CostTrend { up, down, unchanged }

@immutable
class PurchaseInvoiceItem {
  const PurchaseInvoiceItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.unitCostInput,
    required this.previousCostUsd,
    required this.newCostUsd,
    required this.costDiffUsd,
    required this.subtotalUsd,
    required this.costUpdated,
    required this.previousSalePriceUsd,
    this.costDiffPercent,
    this.newSalePriceUsd,
  });

  final int id;
  final int productId;
  final String productName;
  final UnitOfMeasure unit;
  final Decimal quantity;
  final Decimal unitCostInput;
  final Decimal previousCostUsd;
  final Decimal newCostUsd;
  final Decimal costDiffUsd;
  final Decimal? costDiffPercent;
  final Decimal subtotalUsd;
  final bool costUpdated;
  final Decimal previousSalePriceUsd;
  final Decimal? newSalePriceUsd;

  CostTrend get trend {
    if (costDiffUsd > Decimal.zero) return CostTrend.up;
    if (costDiffUsd < Decimal.zero) return CostTrend.down;
    return CostTrend.unchanged;
  }
}

@immutable
class PurchaseInvoice {
  const PurchaseInvoice({
    required this.id,
    required this.branchCode,
    required this.supplierName,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.currency,
    required this.totalUsd,
    required this.totalVes,
    required this.notes,
    required this.createdById,
    required this.createdAt,
    required this.items,
    this.exchangeRateUsed,
  });

  final int id;
  final String branchCode;
  final String supplierName;
  final String invoiceNumber;
  final DateTime invoiceDate;
  final Currency currency;
  final Decimal? exchangeRateUsed;
  final Decimal totalUsd;
  final Decimal totalVes;
  final String notes;
  final int createdById;
  final DateTime createdAt;
  final List<PurchaseInvoiceItem> items;

  int get increasedCount => items.where((item) => item.trend == CostTrend.up).length;
  int get decreasedCount => items.where((item) => item.trend == CostTrend.down).length;
}

@immutable
class PurchaseInvoiceItemDraft {
  const PurchaseInvoiceItemDraft({
    required this.productId,
    required this.quantity,
    required this.unitCost,
    this.updateCost = true,
    this.newSalePriceUsd,
  });

  final int productId;
  final Decimal quantity;
  final Decimal unitCost;
  final bool updateCost;
  final Decimal? newSalePriceUsd;
}

@immutable
class PurchaseInvoiceDraft {
  const PurchaseInvoiceDraft({
    required this.branchCode,
    required this.currency,
    required this.invoiceDate,
    required this.items,
    this.supplierName = '',
    this.invoiceNumber = '',
    this.notes = '',
  });

  final String branchCode;
  final Currency currency;
  final DateTime invoiceDate;
  final String supplierName;
  final String invoiceNumber;
  final String notes;
  final List<PurchaseInvoiceItemDraft> items;
}
