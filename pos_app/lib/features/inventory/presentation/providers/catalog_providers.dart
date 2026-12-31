import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:pos_app/core/currency/money.dart';
import 'package:pos_app/core/domain/category.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/errors/failure.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/rate_change_notice_provider.dart';
import 'package:pos_app/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'catalog_providers.g.dart';

String _catalogCacheKey(String branchCode) => 'cached_catalog_$branchCode';

String _encodeCatalog(List<StockedProduct> items) => jsonEncode([
  for (final item in items)
    {
      'id': item.product.id,
      'name': item.product.name,
      'category': {
        'id': item.product.category.id,
        'name': item.product.category.name,
        'icon': item.product.category.icon,
        'active': item.product.category.active,
      },
      if (item.product.subcategory != null)
        'subcategory': {
          'id': item.product.subcategory!.id,
          'category_id': item.product.subcategory!.categoryId,
          'name': item.product.subcategory!.name,
          'active': item.product.subcategory!.active,
        },
      'unit': item.product.unit.apiValue,
      'cost_usd': moneyToApi(item.product.costPriceUsd),
      'price_usd': moneyToApi(item.product.salePriceUsd),
      'active': item.product.active,
      'stock': quantityToApi(item.currentStock),
      'min_stock': quantityToApi(item.minimumStock),
      'manual_min_stock': quantityToApi(item.manualMinimumStock),
      'min_stock_source': item.minimumStockSource.apiValue,
    },
]);

List<StockedProduct>? _decodeCatalog(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  try {
    final list = jsonDecode(raw);
    if (list is! List) return null;
    final items = <StockedProduct>[];
    for (final entry in list) {
      if (entry is! Map<String, dynamic>) continue;
      final categoryMap = entry['category'] as Map<String, dynamic>;
      final subMap = entry['subcategory'] as Map<String, dynamic>?;
      final category = ProductCategory(
        id: categoryMap['id'] as int,
        name: categoryMap['name'] as String,
        icon: categoryMap['icon'] as String? ?? '',
        active: categoryMap['active'] as bool? ?? true,
      );
      items.add(
        StockedProduct(
          product: Product(
            id: entry['id'] as int,
            name: entry['name'] as String,
            category: category,
            subcategory: subMap == null
                ? null
                : ProductSubcategory(
                    id: subMap['id'] as int,
                    categoryId: subMap['category_id'] as int,
                    name: subMap['name'] as String,
                    active: subMap['active'] as bool? ?? true,
                  ),
            unit: UnitOfMeasure.fromApi(entry['unit'] as String),
            costPriceUsd: Decimal.parse(entry['cost_usd'] as String),
            salePriceUsd: Decimal.parse(entry['price_usd'] as String),
            active: entry['active'] as bool? ?? true,
          ),
          currentStock: Decimal.parse(entry['stock'] as String),
          minimumStock: Decimal.parse(entry['min_stock'] as String),
          manualMinimumStock: entry['manual_min_stock'] == null
              ? null
              : Decimal.parse(entry['manual_min_stock'] as String),
          minimumStockSource: MinimumStockSource.fromApi(
            entry['min_stock_source'] as String? ?? 'MANUAL',
          ),
        ),
      );
    }
    return items;
  } on Object {
    return null;
  }
}

/// Productos activos con su stock en la sucursal activa, para vender.
///
/// Se mantiene en memoria (`keepAlive`) para evitar refetches en cada
/// navegación y se invalida de forma explícita tras ventas o cambios de stock.
/// Si falla la red, devuelve la última copia guardada de la tienda.
@riverpod
Future<List<StockedProduct>> sellableCatalog(Ref ref) async {
  final branch = ref.watch(activeBranchProvider);
  if (branch == null) return const [];
  final repository = ref.watch(inventoryRepositoryProvider);
  final storage = ref.read(rateNoticeStorageProvider);
  try {
    final (products, stock) = await (
      repository.fetchProducts(branchCode: branch.code, onlyActive: true),
      repository.fetchBranchStock(branchCode: branch.code),
    ).wait;

    final stockByProduct = {for (final row in stock) row.productId: row};
    final result = [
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
    ref.keepAlive();
    await storage.saveCachedJson(_catalogCacheKey(branch.code), _encodeCatalog(result));
    return result;
  } on Failure catch (failure) {
    if (failure.isOffline) {
      final cached = _decodeCatalog(await storage.readCachedJson(_catalogCacheKey(branch.code)));
      if (cached != null) return cached;
    }
    rethrow;
  }
}
