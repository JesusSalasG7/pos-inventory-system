import 'package:pos_app/core/network/paged_list.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/features/home/presentation/providers/dashboard_providers.dart';
import 'package:pos_app/features/inventory/presentation/providers/catalog_providers.dart';
import 'package:pos_app/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:pos_app/features/purchases/data/repositories/purchase_invoice_repository_impl.dart';
import 'package:pos_app/features/purchases/domain/entities/purchase_invoice.dart';
import 'package:pos_app/features/statistics/presentation/providers/weekly_summary_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'purchase_invoice_providers.g.dart';

/// Historial de facturas de compra de la sucursal activa, página a página.
@riverpod
class PurchaseInvoiceHistory extends _$PurchaseInvoiceHistory {
  bool _loadingMore = false;

  @override
  Future<PagedList<PurchaseInvoice>> build() async {
    final branch = ref.watch(activeBranchProvider);
    if (branch == null) return const PagedList(items: [], totalCount: 0, nextPage: null);
    final page = await ref
        .watch(purchaseInvoiceRepositoryProvider)
        .fetchInvoices(branchCode: branch.code, page: 1);
    return PagedList.first(page);
  }

  Future<void> loadMore() async {
    final current = state.value;
    final nextPage = current?.nextPage;
    final branch = ref.read(activeBranchProvider);
    if (current == null || nextPage == null || branch == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final page = await ref
          .read(purchaseInvoiceRepositoryProvider)
          .fetchInvoices(branchCode: branch.code, page: nextPage);
      state = AsyncData(current.append(page));
    } finally {
      _loadingMore = false;
    }
  }

  /// Registra una factura y refresca catálogo, stock, Kardex y alertas. Lanza `Failure`.
  Future<PurchaseInvoice> create(PurchaseInvoiceDraft draft) async {
    final saved = await ref.read(purchaseInvoiceRepositoryProvider).createInvoice(draft);
    ref
      ..invalidateSelf()
      ..invalidate(inventoryCatalogProvider)
      ..invalidate(sellableCatalogProvider)
      ..invalidate(lowStockCountProvider)
      ..invalidate(movementHistoryProvider)
      ..invalidate(otherBranchesStockProvider)
      ..invalidate(weeklySummaryReminderProvider);
    return saved;
  }
}
