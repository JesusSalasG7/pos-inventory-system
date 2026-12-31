import 'package:decimal/decimal.dart';
import 'package:pos_app/core/domain/category.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/network/paginated.dart';
import 'package:pos_app/features/inventory/domain/entities/inventory_movement.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';

/// Contrato de catálogo, categorías, existencias y Kardex por tienda.
abstract interface class InventoryRepository {
  /// Todas las categorías de la tienda (también inactivas), ordenadas por nombre.
  Future<List<ProductCategory>> fetchCategories({required String branchCode});

  /// Crea una categoría activa en la tienda (solo MANAGER).
  Future<ProductCategory> createCategory(
    String name, {
    required String branchCode,
    String icon = '',
  });

  /// Cambia el nombre, el sticker o el estado de una categoría de la tienda (solo MANAGER).
  Future<ProductCategory> updateCategory(
    int categoryId, {
    required String branchCode,
    String? name,
    String? icon,
    bool? active,
  });

  /// Todas las subcategorías de la tienda (también inactivas), ordenadas por nombre.
  Future<List<ProductSubcategory>> fetchSubcategories({required String branchCode});

  /// Crea una subcategoría activa dentro de una categoría de la tienda (solo MANAGER).
  Future<ProductSubcategory> createSubcategory({
    required String branchCode,
    required int categoryId,
    required String name,
  });

  /// Cambia el nombre o el estado de una subcategoría de la tienda (solo MANAGER).
  Future<ProductSubcategory> updateSubcategory(
    int subcategoryId, {
    required String branchCode,
    String? name,
    bool? active,
  });

  /// Cantidad de productos activos de la tienda en o por debajo de su stock mínimo.
  Future<int> fetchLowStockCount({required String branchCode});

  /// Catálogo completo de la tienda (todas las páginas), ordenado por nombre.
  Future<List<Product>> fetchProducts({required String branchCode, bool onlyActive = false});

  /// Existencias de la tienda (todas las páginas).
  Future<List<BranchStock>> fetchBranchStock({required String branchCode});

  /// Da de alta un producto en la tienda (solo MANAGER).
  Future<Product> createProduct(ProductDraft draft, {required String branchCode});

  /// Modifica un producto de la tienda (solo MANAGER).
  Future<Product> updateProduct(int productId, ProductDraft draft, {required String branchCode});

  /// Activa o desactiva un producto de la tienda (solo MANAGER).
  Future<Product> toggleProductActive(int productId, {required String branchCode});

  /// Configuración de cómo se calcula el stock mínimo en la tienda.
  Future<InventorySettings> fetchInventorySettings({required String branchCode});

  /// Cambia entre stock mínimo manual y dinámico en la tienda (solo MANAGER).
  Future<InventorySettings> updateInventorySettings({
    required String branchCode,
    required MinimumStockMode minimumStockMode,
  });

  /// Cambia el stock mínimo de un producto en la tienda (solo MANAGER).
  Future<BranchStock> setMinimumStock({
    required String branchCode,
    required int productId,
    required Decimal minimumStock,
  });

  /// Página del Kardex de la tienda, del movimiento más reciente al más antiguo.
  Future<Paginated<InventoryMovement>> fetchMovements({
    required String branchCode,
    required int page,
    int? productId,
    MovementType? type,
  });

  /// Registra una entrada, una merma o un ajuste en la tienda.
  Future<InventoryMovement?> registerMovement({
    required String branchCode,
    required int productId,
    required MovementType type,
    required Decimal quantity,
    String notes = '',
  });
}
