import 'package:flutter/material.dart';
import 'package:pos_app/core/currency/money_formatter.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/formatting/date_formatter.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/theme/app_colors.dart';
import 'package:pos_app/core/theme/app_radius.dart';
import 'package:pos_app/core/theme/app_spacing.dart';
import 'package:pos_app/core/theme/app_typography.dart';
import 'package:pos_app/core/widgets/section_card.dart';
import 'package:pos_app/features/purchases/domain/entities/purchase_invoice.dart';
import 'package:pos_app/features/purchases/presentation/widgets/cost_trend_badge.dart';

/// Detalle de una factura de compra registrada: totales y comparación de costos.
class PurchaseInvoiceDetailScreen extends StatelessWidget {
  const PurchaseInvoiceDetailScreen({required this.invoice, super.key});

  final PurchaseInvoice invoice;

  @override
  Widget build(BuildContext context) {
    final rate = invoice.exchangeRateUsed;
    return Scaffold(
      appBar: AppBar(title: Text(Strings.invoiceTitleOf(invoice.invoiceNumber, invoice.id))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SectionCard(
            color: AppColors.primarySoft,
            title: Strings.invoiceTotal.toUpperCase(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(MoneyFormatter.usd(invoice.totalUsd), style: AppTypography.amount(32)),
                if (invoice.currency == Currency.ves) ...[
                  Text(
                    MoneyFormatter.ves(invoice.totalVes),
                    style: AppTypography.amountSecondary(16),
                  ),
                  if (rate != null)
                    Text(
                      Strings.bcvRateToday(MoneyFormatter.rate(rate)),
                      style: AppTypography.bodySmall,
                    ),
                ],
                const Divider(height: AppSpacing.xl),
                if (invoice.supplierName.isNotEmpty)
                  Text(invoice.supplierName, style: AppTypography.subtitle),
                Text(
                  '${DateFormatter.calendarDate(invoice.invoiceDate)} · '
                  '${Strings.costChangeSummary(invoice.increasedCount, invoice.decreasedCount)}',
                  style: AppTypography.bodySmall,
                ),
                if (invoice.notes.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(invoice.notes, style: AppTypography.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(Strings.invoiceProductsTitle, style: AppTypography.title),
          const SizedBox(height: AppSpacing.md),
          for (final item in invoice.items) ...[
            _InvoiceItemDetailCard(item: item, currency: invoice.currency),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _InvoiceItemDetailCard extends StatelessWidget {
  const _InvoiceItemDetailCard({required this.item, required this.currency});

  final PurchaseInvoiceItem item;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final unitShort = Strings.unitShort(item.unit);
    final qty = Strings.stockOf(MoneyFormatter.quantity(item.quantity), unitShort);
    final newSale = item.newSalePriceUsd;

    return SectionCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.productName, style: AppTypography.subtitle)),
              Text(MoneyFormatter.usd(item.subtotalUsd), style: AppTypography.amount(16)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            currency == Currency.ves
                ? '+$qty · ${MoneyFormatter.ves(item.unitCostInput)} / $unitShort '
                      '(${MoneyFormatter.usd(item.newCostUsd)})'
                : '+$qty · ${MoneyFormatter.usd(item.newCostUsd)} / $unitShort',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${MoneyFormatter.usd(item.previousCostUsd)} → ${MoneyFormatter.usd(item.newCostUsd)}',
            style: AppTypography.body.copyWith(fontFeatures: AppTypography.tabular),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              CostTrendBadge(
                previousCostUsd: item.previousCostUsd,
                newCostUsd: item.newCostUsd,
              ),
              if (item.costUpdated)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Text(
                    Strings.costUpdatedBadge,
                    style: AppTypography.label.copyWith(color: AppColors.primaryDark),
                  ),
                ),
              if (newSale != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Text(
                    Strings.salePriceChanged(
                      MoneyFormatter.usd(item.previousSalePriceUsd),
                      MoneyFormatter.usd(newSale),
                    ),
                    style: AppTypography.label.copyWith(color: AppColors.textPrimary),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
