import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_app/app/router/route_names.dart';
import 'package:pos_app/core/currency/money_formatter.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/formatting/date_formatter.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/network/paged_list.dart';
import 'package:pos_app/core/theme/app_colors.dart';
import 'package:pos_app/core/theme/app_spacing.dart';
import 'package:pos_app/core/theme/app_typography.dart';
import 'package:pos_app/core/widgets/async_value_view.dart';
import 'package:pos_app/core/widgets/empty_state.dart';
import 'package:pos_app/core/widgets/section_card.dart';
import 'package:pos_app/features/purchases/domain/entities/purchase_invoice.dart';
import 'package:pos_app/features/purchases/presentation/providers/purchase_invoice_providers.dart';

/// Historial de facturas de compra de la sucursal activa (solo MANAGER).
class PurchaseInvoicesScreen extends ConsumerWidget {
  const PurchaseInvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoices = ref.watch(purchaseInvoiceHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.purchaseInvoicesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RouteNames.purchaseInvoiceForm),
        icon: const Icon(Icons.add_rounded),
        label: const Text(Strings.addInvoice),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(purchaseInvoiceHistoryProvider.future),
        child: AsyncValueView<PagedList<PurchaseInvoice>>(
          value: invoices,
          onRetry: () => ref.invalidate(purchaseInvoiceHistoryProvider),
          isEmpty: (list) => list.items.isEmpty,
          empty: const ScrollableEmptyState(
            icon: Icons.receipt_long_outlined,
            title: Strings.emptyInvoicesTitle,
            message: Strings.emptyInvoicesMessage,
          ),
          data: (list) => ListView.separated(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 96),
            itemCount: list.items.length + (list.hasMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              if (index == list.items.length) {
                return LoadMoreButton(
                  label: Strings.loadMore,
                  onLoadMore: ref.read(purchaseInvoiceHistoryProvider.notifier).loadMore,
                );
              }
              final invoice = list.items[index];
              return _InvoiceCard(
                invoice: invoice,
                onTap: () => context.push(RouteNames.purchaseInvoiceDetail, extra: invoice),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.invoice, required this.onTap});

  final PurchaseInvoice invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final summary = Strings.costChangeSummary(invoice.increasedCount, invoice.decreasedCount);
    final hasIncrease = invoice.increasedCount > 0;
    final subtitleParts = [
      if (invoice.supplierName.isNotEmpty) invoice.supplierName,
      DateFormatter.calendarDate(invoice.invoiceDate),
      Strings.cartItems(invoice.items.length),
    ];

    return SectionCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Strings.invoiceTitleOf(invoice.invoiceNumber, invoice.id),
                  style: AppTypography.subtitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitleParts.join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  summary,
                  style: AppTypography.label.copyWith(
                    color: hasIncrease
                        ? AppColors.error
                        : invoice.decreasedCount > 0
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                MoneyFormatter.usd(invoice.totalUsd),
                style: AppTypography.amount(16),
              ),
              if (invoice.currency == Currency.ves)
                Text(
                  MoneyFormatter.ves(invoice.totalVes),
                  style: AppTypography.amountSecondary(12),
                ),
            ],
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
