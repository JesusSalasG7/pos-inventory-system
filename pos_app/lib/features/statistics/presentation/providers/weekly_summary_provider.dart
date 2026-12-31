import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/formatting/date_formatter.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/core/session/current_user_provider.dart';
import 'package:pos_app/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';
import 'package:pos_app/features/statistics/data/repositories/statistics_repository_impl.dart';
import 'package:pos_app/features/statistics/data/weekly_summary_notifier.dart';
import 'package:pos_app/features/statistics/domain/entities/statistics.dart';
import 'package:pos_app/features/statistics/domain/weekly_summary_plan.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'weekly_summary_provider.g.dart';

@Riverpod(keepAlive: true)
WeeklySummaryNotifier weeklySummaryNotifications(Ref ref) => LocalWeeklySummaryNotifier();

/// Mantiene programada la notificación del resumen semanal (lunes 9:00 a. m.)
/// para un MANAGER. Si el usuario es supervisor o no hay tienda activa, cancela
/// cualquier aviso semanal pendiente.
@Riverpod(keepAlive: true)
class WeeklySummaryReminder extends _$WeeklySummaryReminder {
  @override
  Future<WeeklySummaryPlan?> build() async {
    final user = ref.watch(currentUserProvider);
    final branch = ref.watch(activeBranchProvider);
    final notifier = ref.read(weeklySummaryNotificationsProvider);

    if (user == null || !user.isManager || branch == null) {
      try {
        await notifier.cancel();
      } on Object catch (error) {
        debugPrint('No se pudo cancelar el resumen semanal: $error');
      }
      return null;
    }

    try {
      final plan = await _fetchPlan(branchCode: branch.code, branchName: branch.name);
      await notifier.schedule(plan);
      return plan;
    } on Object catch (error) {
      // Un fallo de red o del sistema de avisos no debe romper la app.
      debugPrint('No se pudo programar el resumen semanal: $error');
      return null;
    }
  }

  /// Obtiene la última semana cerrada, la deja programada y la muestra ahora.
  /// Lanza `Failure` si el backend no responde.
  Future<WeeklySummaryPlan?> sendTestNotification() async {
    final user = ref.read(currentUserProvider);
    final branch = ref.read(activeBranchProvider);
    if (user == null || !user.isManager || branch == null) return null;

    final plan = await _fetchPlan(branchCode: branch.code, branchName: branch.name);
    final notifier = ref.read(weeklySummaryNotificationsProvider);
    await notifier.schedule(plan);
    await notifier.showNow(plan);
    state = AsyncData(plan);
    return plan;
  }

  Future<WeeklySummaryPlan> _fetchPlan({
    required String branchCode,
    required String branchName,
  }) async {
    final today = DateFormatter.caracasDay(DateTime.now());
    final period = WeeklySummaryPlan.lastCompletedWeek(today);
    final filter = StatsFilter(range: StatsRange.custom, period: period);
    final repository = ref.read(statisticsRepositoryProvider);
    final inventoryRepository = ref.read(inventoryRepositoryProvider);

    final (summary, ranking, products, stock) = await (
      repository.fetchSummary(branchCode: branchCode, filter: filter),
      repository.fetchRanking(
        branchCode: branchCode,
        filter: filter,
        order: RankingOrder.units,
        limit: 3,
      ),
      inventoryRepository.fetchProducts(branchCode: branchCode, onlyActive: true),
      inventoryRepository.fetchBranchStock(branchCode: branchCode),
    ).wait;

    final stockByProduct = {for (final row in stock) row.productId: row};
    final stockedItems = [
      for (final product in products)
        StockedProduct(
          product: product,
          currentStock: stockByProduct[product.id]?.currentStock ?? Decimal.zero,
          minimumStock: stockByProduct[product.id]?.minimumStock ?? Decimal.zero,
          manualMinimumStock: stockByProduct[product.id]?.manualMinimumStock,
          minimumStockSource:
              stockByProduct[product.id]?.minimumStockSource ?? MinimumStockSource.manual,
        ),
    ];

    return WeeklySummaryPlan(
      branchName: branchName,
      period: period,
      salesCount: summary.current.salesCount,
      revenue: summary.current.revenue,
      profit: summary.current.profit,
      margin: summary.current.margin,
      topProducts: ranking,
      restockItems: WeeklySummaryPlan.pickTopRestock(stockedItems),
    );
  }
}
