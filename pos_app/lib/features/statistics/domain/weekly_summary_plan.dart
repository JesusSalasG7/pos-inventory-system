import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:pos_app/core/currency/money_formatter.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/formatting/date_formatter.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';
import 'package:pos_app/features/statistics/domain/entities/statistics.dart';

/// Producto urgente por reponer y la cantidad que falta para llegar al mínimo.
@immutable
class RestockAlertItem {
  const RestockAlertItem({
    required this.productId,
    required this.name,
    required this.unit,
    required this.currentStock,
    required this.minimumStock,
    required this.missingQuantity,
  });

  final int productId;
  final String name;
  final UnitOfMeasure unit;
  final Decimal currentStock;
  final Decimal minimumStock;
  final Decimal missingQuantity;
}

/// Resumen semanal listo para mostrarse en la notificación de los lunes a las 9:00 a. m.
@immutable
class WeeklySummaryPlan {
  const WeeklySummaryPlan({
    required this.branchName,
    required this.period,
    required this.salesCount,
    required this.revenue,
    required this.profit,
    required this.margin,
    required this.topProducts,
    this.restockItems = const [],
  });

  /// Hora local de Caracas a la que se envía cada lunes.
  static const int reminderHour = 9;

  final String branchName;
  final StatsPeriod period;
  final int salesCount;
  final Decimal revenue;
  final Decimal profit;
  final Decimal margin;
  final List<ProductPerformance> topProducts;
  final List<RestockAlertItem> restockItems;

  /// Selecciona los `limit` productos activos con mayor déficit frente a su mínimo.
  static List<RestockAlertItem> pickTopRestock(
    Iterable<StockedProduct> items, {
    int limit = 3,
  }) {
    final alerts = [
      for (final item in items)
        if (item.product.active && item.minimumStock > item.currentStock)
          RestockAlertItem(
            productId: item.product.id,
            name: item.product.name,
            unit: item.product.unit,
            currentStock: item.currentStock,
            minimumStock: item.minimumStock,
            missingQuantity: item.minimumStock - item.currentStock,
          ),
    ];
    alerts.sort((a, b) {
      final byMissing = b.missingQuantity.compareTo(a.missingQuantity);
      if (byMissing != 0) return byMissing;
      final byStock = a.currentStock.compareTo(b.currentStock);
      if (byStock != 0) return byStock;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return alerts.take(limit).toList(growable: false);
  }

  /// Última semana cerrada (lunes a domingo) respecto al día local de Caracas.
  static StatsPeriod lastCompletedWeek(DateTime today) {
    final daysSinceMonday = today.weekday - DateTime.monday;
    final lastSunday = DateTime(today.year, today.month, today.day - daysSinceMonday - 1);
    final lastMonday = DateTime(lastSunday.year, lastSunday.month, lastSunday.day - 6);
    return StatsPeriod(from: lastMonday, to: lastSunday);
  }

  /// Próximo lunes a las 9:00 a. m. (estrictamente posterior a `now`).
  static DateTime nextMondayAtNine(DateTime now) {
    final daysUntilMonday = (DateTime.monday - now.weekday + 7) % 7;
    var next = DateTime(now.year, now.month, now.day + daysUntilMonday, reminderHour);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 7));
    return next;
  }

  /// Etiqueta compacta del rango: `21–27 dic` o `28 dic – 3 ene`.
  String get periodLabel {
    final from = period.from;
    final to = period.to;
    String shortMonth(DateTime day) =>
        DateFormat('MMM', DateFormatter.locale).format(day).replaceAll('.', '');
    if (from.year == to.year && from.month == to.month) {
      return '${from.day}–${to.day} ${shortMonth(to)}';
    }
    return '${from.day} ${shortMonth(from)} – ${to.day} ${shortMonth(to)}';
  }

  String get title => Strings.weeklySummaryNotificationTitle(branchName);

  String get summaryLine {
    if (salesCount == 0) return Strings.weeklySummaryNoSales;
    final marginText = margin.toStringAsFixed(1).replaceAll('.', ',');
    return Strings.weeklySummaryMetricsLine(
      salesCount: salesCount,
      revenue: MoneyFormatter.usd(revenue),
      profit: MoneyFormatter.usd(profit),
      margin: '$marginText%',
    );
  }

  /// Texto corto para la notificación contraída.
  String get compactBody => summaryLine;

  /// Texto completo expandible (`BigTextStyleInformation`) con Top 3 vendido y por reponer.
  String get expandedBody {
    final lines = <String>[summaryLine];
    if (salesCount > 0 && topProducts.isNotEmpty) {
      lines.add(Strings.weeklySummaryTopHeader);
      for (final (index, product) in topProducts.take(3).indexed) {
        lines.add(
          Strings.weeklySummaryTopLine(
            position: index + 1,
            name: product.name,
            quantity: Strings.stockOf(
              MoneyFormatter.quantity(product.units),
              Strings.unitShort(product.unit),
            ),
            revenue: MoneyFormatter.usd(product.revenue),
          ),
        );
      }
    }
    if (restockItems.isNotEmpty) {
      lines.add(Strings.weeklySummaryRestockHeader);
      for (final (index, item) in restockItems.take(3).indexed) {
        lines.add(
          Strings.weeklySummaryRestockLine(
            position: index + 1,
            name: item.name,
            missingQuantity: Strings.stockOf(
              MoneyFormatter.quantity(item.missingQuantity),
              Strings.unitShort(item.unit),
            ),
            isSingular: item.missingQuantity == Decimal.one,
          ),
        );
      }
    }
    return lines.join('\n');
  }
}
