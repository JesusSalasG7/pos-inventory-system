import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pos_app/core/domain/category.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';
import 'package:pos_app/features/statistics/domain/entities/statistics.dart';
import 'package:pos_app/features/statistics/domain/weekly_summary_plan.dart';

void main() {
  setUpAll(initializeDateFormatting);

  Decimal dec(String value) => Decimal.parse(value);

  ProductPerformance product(int id, String name, String units, String revenue, UnitOfMeasure unit) =>
      ProductPerformance(
        productId: id,
        name: name,
        unit: unit,
        categoryName: 'Limpieza',
        units: dec(units),
        revenue: dec(revenue),
        profit: dec('10'),
        margin: dec('40'),
      );

  group('WeeklySummaryPlan.lastCompletedWeek', () {
    test('en martes devuelve el lunes–domingo de la semana pasada', () {
      final period = WeeklySummaryPlan.lastCompletedWeek(DateTime(2026, 12, 29));
      expect(period.from, DateTime(2026, 12, 21));
      expect(period.to, DateTime(2026, 12, 27));
    });

    test('en lunes devuelve la semana recién cerrada (no incluye hoy)', () {
      final period = WeeklySummaryPlan.lastCompletedWeek(DateTime(2026, 12, 28));
      expect(period.from, DateTime(2026, 12, 21));
      expect(period.to, DateTime(2026, 12, 27));
    });

    test('en domingo devuelve la semana anterior', () {
      final period = WeeklySummaryPlan.lastCompletedWeek(DateTime(2026, 12, 27));
      expect(period.from, DateTime(2026, 12, 14));
      expect(period.to, DateTime(2026, 12, 20));
    });
  });

  group('WeeklySummaryPlan.nextMondayAtNine', () {
    test('en martes programa el lunes siguiente a las 9:00', () {
      expect(
        WeeklySummaryPlan.nextMondayAtNine(DateTime(2026, 12, 29, 20, 50)),
        DateTime(2027, 1, 4, 9),
      );
    });

    test('en lunes antes de las 9:00 programa ese mismo día a las 9:00', () {
      expect(
        WeeklySummaryPlan.nextMondayAtNine(DateTime(2026, 12, 28, 8, 30)),
        DateTime(2026, 12, 28, 9),
      );
    });

    test('en lunes a las 9:00 exactas salta al lunes siguiente', () {
      expect(
        WeeklySummaryPlan.nextMondayAtNine(DateTime(2026, 12, 28, 9)),
        DateTime(2027, 1, 4, 9),
      );
    });
  });

  StockedProduct stockedItem(
    int id,
    String name,
    String stock,
    String min, {
    UnitOfMeasure unit = UnitOfMeasure.liter,
    bool active = true,
  }) => StockedProduct(
    product: Product(
      id: id,
      name: name,
      category: const ProductCategory(id: 1, name: 'Limpieza'),
      unit: unit,
      costPriceUsd: dec('1'),
      salePriceUsd: dec('2'),
      active: active,
    ),
    currentStock: dec(stock),
    minimumStock: dec(min),
  );

  group('formato del texto', () {
    test('arma resumen, Top 3 vendido y Top 3 por reponer con faltante exacto', () {
      final restock = WeeklySummaryPlan.pickTopRestock([
        stockedItem(1, 'Cloro Doméstico', '23.5', '81.5'),
        stockedItem(2, 'Cloro Jabonoso', '8.1', '47.9'),
        stockedItem(3, 'Jabón Azul', '1.1', '36.9'),
        stockedItem(4, 'Brisol', '7.86', '43.14'),
        stockedItem(5, 'Inactivo', '0', '50', active: false),
        stockedItem(6, 'Exacto al mínimo', '5', '5'),
      ]);

      final plan = WeeklySummaryPlan(
        branchName: 'STA_BARBARA',
        period: StatsPeriod(from: DateTime(2026, 12, 21), to: DateTime(2026, 12, 27)),
        salesCount: 131,
        revenue: dec('313.92'),
        profit: dec('126.51'),
        margin: dec('40.30'),
        topProducts: [
          product(1, 'Cloro Doméstico', '32.500', '29.25', UnitOfMeasure.liter),
          product(2, 'Cloro Jabonoso', '23.400', '31.36', UnitOfMeasure.liter),
          product(3, 'Brisol', '21.500', '45.15', UnitOfMeasure.liter),
        ],
        restockItems: restock,
      );

      expect(plan.title, 'Resumen semanal · STA_BARBARA');
      expect(plan.periodLabel, '21–27 dic');
      expect(
        plan.compactBody,
        r'131 ventas · Ingresos: $ 313,92 · Ganancia: $ 126,51 (40,3%)',
      );
      expect(
        plan.expandedBody,
        '131 ventas · Ingresos: \$ 313,92 · Ganancia: \$ 126,51 (40,3%)\n'
        'Top 3 más vendidos:\n'
        '1. Cloro Doméstico — 32,5 L (\$ 29,25)\n'
        '2. Cloro Jabonoso — 23,4 L (\$ 31,36)\n'
        '3. Brisol — 21,5 L (\$ 45,15)\n'
        'Top 3 por reponer:\n'
        '1. Cloro Doméstico — faltan 58 L\n'
        '2. Cloro Jabonoso — faltan 39,8 L\n'
        '3. Jabón Azul — faltan 35,8 L',
      );
    });

    test('maneja semanas sin ventas y rangos entre dos meses', () {
      final plan = WeeklySummaryPlan(
        branchName: 'Principal',
        period: StatsPeriod(from: DateTime(2026, 12, 28), to: DateTime(2027, 1, 3)),
        salesCount: 0,
        revenue: Decimal.zero,
        profit: Decimal.zero,
        margin: Decimal.zero,
        topProducts: const [],
        restockItems: WeeklySummaryPlan.pickTopRestock([
          stockedItem(7, 'Escoba', '2', '3', unit: UnitOfMeasure.unit),
        ]),
      );

      expect(plan.periodLabel, '28 dic – 3 ene');
      expect(
        plan.expandedBody,
        'Sin ventas registradas en esta semana.\n'
        'Top 3 por reponer:\n'
        '1. Escoba — falta 1 und',
      );
    });
  });
}
