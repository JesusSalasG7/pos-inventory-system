import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/formatting/date_formatter.dart';
import 'package:pos_app/core/network/paged_list.dart';
import 'package:pos_app/core/network/paginated.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/features/cash_session/presentation/providers/current_session_provider.dart';
import 'package:pos_app/features/credits/presentation/providers/credits_providers.dart';
import 'package:pos_app/features/home/presentation/providers/dashboard_providers.dart';
import 'package:pos_app/features/inventory/presentation/providers/catalog_providers.dart';
import 'package:pos_app/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:pos_app/features/sales/data/repositories/sales_repository_impl.dart';
import 'package:pos_app/features/sales/domain/entities/sale.dart';
import 'package:pos_app/features/sales/domain/entities/sales_summary.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sales_history_providers.g.dart';

/// Acción para eliminar (anular) una venta del día actual y refrescar todo lo
/// que depende de ella: inventario, Kardex, historial, caja y deudas.
final deleteSaleActionProvider = Provider<Future<void> Function(Sale)>((ref) {
  return (Sale sale) async {
    await ref.read(salesRepositoryProvider).deleteSale(sale.id);
    ref
      ..invalidate(sellableCatalogProvider)
      ..invalidate(inventoryCatalogProvider)
      ..invalidate(movementHistoryProvider)
      ..invalidate(todaySalesSummaryProvider)
      ..invalidate(salesHistoryProvider)
      ..invalidate(daySalesSummaryProvider)
      ..invalidate(lowStockCountProvider)
      ..invalidate(sessionSummaryProvider(sale.cashSessionId))
      ..invalidate(sessionSalesReportProvider(sale.cashSessionId));
    if (sale.customerId != null) debtsChanged(ref, customerId: sale.customerId);
  };
});

/// Número de ventas y totales de la tienda activa en un día de Caracas.
/// `day` es una fecha de calendario (sin hora).
@riverpod
Future<SalesSummary> daySalesSummary(Ref ref, DateTime day) async {
  final branch = ref.watch(activeBranchProvider);
  if (branch == null) {
    return SalesSummary(salesCount: 0, totalUsd: Decimal.zero, totalVes: Decimal.zero);
  }
  return ref
      .watch(salesRepositoryProvider)
      .fetchSummary(
        branchCode: branch.code,
        dateFrom: DateFormatter.startOfCalendarDay(day),
        dateTo: DateFormatter.endOfCalendarDay(day),
      );
}

/// Ventas de la tienda activa en un día de Caracas, de la más reciente a la
/// más antigua, cargadas página a página.
@riverpod
class SalesHistory extends _$SalesHistory {
  bool _loadingMore = false;
  late DateTime _day;

  @override
  Future<PagedList<Sale>> build(DateTime day) async {
    _day = day;
    final branch = ref.watch(activeBranchProvider);
    if (branch == null) return const PagedList(items: [], totalCount: 0, nextPage: null);
    final page = await _fetch(branch.code, 1);
    return PagedList.first(page);
  }

  Future<Paginated<Sale>> _fetch(String branchCode, int page) => ref
      .read(salesRepositoryProvider)
      .fetchSales(
        branchCode: branchCode,
        page: page,
        dateFrom: DateFormatter.startOfCalendarDay(_day),
        dateTo: DateFormatter.endOfCalendarDay(_day),
      );

  Future<void> loadMore() async {
    final current = state.value;
    final nextPage = current?.nextPage;
    final branch = ref.read(activeBranchProvider);
    if (current == null || nextPage == null || branch == null || _loadingMore) return;
    _loadingMore = true;
    try {
      state = AsyncData(current.append(await _fetch(branch.code, nextPage)));
    } finally {
      _loadingMore = false;
    }
  }
}
