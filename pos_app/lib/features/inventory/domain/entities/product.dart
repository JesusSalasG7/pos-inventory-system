import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:pos_app/core/domain/category.dart';
import 'package:pos_app/core/domain/enums.dart';

/// Producto del catálogo global, compartido por todas las sucursales.
@immutable
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.costPriceUsd,
    required this.salePriceUsd,
    required this.active,
    this.subcategory,
  });

  final int id;
  final String name;
  final ProductCategory category;

  /// Opcional. Si la tiene, pertenece a [category].
  final ProductSubcategory? subcategory;
  final UnitOfMeasure unit;
  final Decimal costPriceUsd;
  final Decimal salePriceUsd;
  final bool active;

  @override
  bool operator ==(Object other) =>
      other is Product &&
      other.id == id &&
      other.name == name &&
      other.category == category &&
      other.subcategory == subcategory &&
      other.unit == unit &&
      other.costPriceUsd == costPriceUsd &&
      other.salePriceUsd == salePriceUsd &&
      other.active == active;

  @override
  int get hashCode =>
      Object.hash(id, name, category, subcategory, unit, costPriceUsd, salePriceUsd, active);
}

/// Configuración global del stock mínimo en todo el negocio.
@immutable
class InventorySettings {
  const InventorySettings({this.minimumStockMode = MinimumStockMode.manual});

  final MinimumStockMode minimumStockMode;

  @override
  bool operator ==(Object other) =>
      other is InventorySettings && other.minimumStockMode == minimumStockMode;

  @override
  int get hashCode => minimumStockMode.hashCode;
}

/// Existencias de un producto en una sucursal.
@immutable
class BranchStock {
  const BranchStock({
    required this.productId,
    required this.productName,
    required this.branchCode,
    required this.currentStock,
    required this.minimumStock,
    Decimal? manualMinimumStock,
    this.minimumStockSource = MinimumStockSource.manual,
  }) : manualMinimumStock = manualMinimumStock ?? minimumStock;

  final int productId;
  final String productName;
  final String branchCode;
  final Decimal currentStock;

  /// Stock mínimo efectivo que dispara la alerta de reposición.
  final Decimal minimumStock;

  /// Valor manual guardado en la sucursal (respaldo cuando no hay ventas en 30 días).
  final Decimal manualMinimumStock;

  /// De dónde proviene [minimumStock] (`manual`, `week` o `month`).
  final MinimumStockSource minimumStockSource;
}

/// Producto con su stock en la sucursal activa. El backend los sirve por
/// separado (`products/` e `inventory/`); la app los cruza por `product`.
@immutable
class StockedProduct {
  const StockedProduct({
    required this.product,
    required this.currentStock,
    required this.minimumStock,
    Decimal? manualMinimumStock,
    this.minimumStockSource = MinimumStockSource.manual,
  }) : manualMinimumStock = manualMinimumStock ?? minimumStock;

  final Product product;

  /// Cero si el producto no tiene fila de inventario en la sucursal.
  final Decimal currentStock;

  /// Stock mínimo efectivo que dispara la alerta de reposición.
  final Decimal minimumStock;

  /// Valor manual guardado en la sucursal (respaldo cuando no hay ventas en 30 días).
  final Decimal manualMinimumStock;

  /// De dónde proviene [minimumStock] (`manual`, `week` o `month`).
  final MinimumStockSource minimumStockSource;
}

/// Categorías de los productos de una lista, sin repetir y por nombre: las
/// opciones del filtro por categoría.
List<ProductCategory> categoriesOf(Iterable<StockedProduct> items) {
  final byId = {for (final item in items) item.product.category.id: item.product.category};
  return byId.values.toList()..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
}

/// Datos editables de un producto, para darlo de alta o modificarlo.
@immutable
class ProductDraft {
  const ProductDraft({
    required this.name,
    required this.categoryId,
    required this.unit,
    required this.costPriceUsd,
    required this.salePriceUsd,
    this.subcategoryId,
  });

  final String name;
  final int categoryId;

  /// `null` deja el producto sin subcategoría.
  final int? subcategoryId;
  final UnitOfMeasure unit;
  final Decimal costPriceUsd;
  final Decimal salePriceUsd;
}
