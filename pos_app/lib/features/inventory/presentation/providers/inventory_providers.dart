import 'package:decimal/decimal.dart';
import 'package:pos_app/core/domain/category.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/network/paged_list.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/features/home/presentation/providers/dashboard_providers.dart';
import 'package:pos_app/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:pos_app/features/inventory/domain/entities/inventory_movement.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';
import 'package:pos_app/features/inventory/presentation/providers/catalog_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'inventory_providers.g.dart';

/// Todas las categorías de la tienda activa (también las inactivas), por nombre.
@riverpod
class Categories extends _$Categories {
  @override
  Future<List<ProductCategory>> build() async {
    final branch = ref.watch(activeBranchProvider);
    if (branch == null) return const [];
    final categories = await ref
        .watch(inventoryRepositoryProvider)
        .fetchCategories(branchCode: branch.code);
    ref.keepAlive();
    return categories;
  }

  /// Los productos llevan el nombre de su categoría: hay que volver a pedirlos.
  void _refreshDependents() {
    ref
      ..invalidateSelf()
      ..invalidate(inventoryCatalogProvider)
      ..invalidate(sellableCatalogProvider);
  }

  /// Crea una categoría en la tienda activa. Lanza `Failure`.
  Future<ProductCategory> create(String name, {String icon = ''}) async {
    final branch = ref.read(activeBranchProvider)!;
    final category = await ref
        .read(inventoryRepositoryProvider)
        .createCategory(name, branchCode: branch.code, icon: icon);
    _refreshDependents();
    return category;
  }

  /// Cambia el nombre y el sticker de una categoría de la tienda activa. Lanza `Failure`.
  Future<ProductCategory> save(int categoryId, {required String name, required String icon}) async {
    final branch = ref.read(activeBranchProvider)!;
    final category = await ref
        .read(inventoryRepositoryProvider)
        .updateCategory(categoryId, branchCode: branch.code, name: name, icon: icon);
    _refreshDependents();
    return category;
  }

  /// Activa o desactiva una categoría de la tienda activa. Lanza `Failure`.
  Future<ProductCategory> setActive(int categoryId, {required bool active}) async {
    final branch = ref.read(activeBranchProvider)!;
    final category = await ref
        .read(inventoryRepositoryProvider)
        .updateCategory(categoryId, branchCode: branch.code, active: active);
    _refreshDependents();
    return category;
  }
}

/// Todas las subcategorías de la tienda activa (también las inactivas), por nombre.
@riverpod
class Subcategories extends _$Subcategories {
  @override
  Future<List<ProductSubcategory>> build() async {
    final branch = ref.watch(activeBranchProvider);
    if (branch == null) return const [];
    final subcategories = await ref
        .watch(inventoryRepositoryProvider)
        .fetchSubcategories(branchCode: branch.code);
    ref.keepAlive();
    return subcategories;
  }

  /// Los productos llevan el nombre de su subcategoría: hay que volver a pedirlos.
  void _refreshDependents() {
    ref
      ..invalidateSelf()
      ..invalidate(inventoryCatalogProvider)
      ..invalidate(sellableCatalogProvider);
  }

  /// Crea una subcategoría dentro de una categoría de la tienda activa. Lanza `Failure`.
  Future<ProductSubcategory> create({required int categoryId, required String name}) async {
    final branch = ref.read(activeBranchProvider)!;
    final subcategory = await ref
        .read(inventoryRepositoryProvider)
        .createSubcategory(branchCode: branch.code, categoryId: categoryId, name: name);
    _refreshDependents();
    return subcategory;
  }

  /// Cambia el nombre de una subcategoría de la tienda activa. Lanza `Failure`.
  Future<ProductSubcategory> rename(int subcategoryId, {required String name}) async {
    final branch = ref.read(activeBranchProvider)!;
    final subcategory = await ref
        .read(inventoryRepositoryProvider)
        .updateSubcategory(subcategoryId, branchCode: branch.code, name: name);
    _refreshDependents();
    return subcategory;
  }

  /// Activa o desactiva una subcategoría de la tienda activa. Lanza `Failure`.
  Future<ProductSubcategory> setActive(int subcategoryId, {required bool active}) async {
    final branch = ref.read(activeBranchProvider)!;
    final subcategory = await ref
        .read(inventoryRepositoryProvider)
        .updateSubcategory(subcategoryId, branchCode: branch.code, active: active);
    _refreshDependents();
    return subcategory;
  }
}

/// Catálogo completo (también productos inactivos) de la tienda activa con su stock.
@riverpod
class InventoryCatalog extends _$InventoryCatalog {
  @override
  Future<List<StockedProduct>> build() async {
    final branch = ref.watch(activeBranchProvider);
    if (branch == null) return const [];
    final repository = ref.watch(inventoryRepositoryProvider);
    final (products, stock) = await (
      repository.fetchProducts(branchCode: branch.code),
      repository.fetchBranchStock(branchCode: branch.code),
    ).wait;

    final stockByProduct = {for (final row in stock) row.productId: row};
    ref.keepAlive();
    return [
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
  }

  /// Vuelve a pedir todo lo que depende del catálogo o del stock de la tienda.
  void _refreshDependents() {
    ref
      ..invalidateSelf()
      ..invalidate(sellableCatalogProvider)
      ..invalidate(lowStockCountProvider)
      ..invalidate(movementHistoryProvider);
  }

  /// Registra una entrada, merma o ajuste en la tienda activa. Lanza `Failure`.
  Future<InventoryMovement?> registerMovement({
    required int productId,
    required MovementType type,
    required Decimal quantity,
    String notes = '',
  }) async {
    final branch = ref.read(activeBranchProvider)!;
    final movement = await ref
        .read(inventoryRepositoryProvider)
        .registerMovement(
          branchCode: branch.code,
          productId: productId,
          type: type,
          quantity: quantity,
          notes: notes,
        );
    _refreshDependents();
    return movement;
  }

  /// Cambia el stock mínimo en la tienda activa (solo MANAGER). Lanza `Failure`.
  Future<void> setMinimumStock({required int productId, required Decimal minimumStock}) async {
    final branch = ref.read(activeBranchProvider)!;
    await ref
        .read(inventoryRepositoryProvider)
        .setMinimumStock(branchCode: branch.code, productId: productId, minimumStock: minimumStock);
    _refreshDependents();
  }

  /// Crea un producto o modifica uno existente en la tienda activa (solo MANAGER).
  Future<Product> saveProduct(ProductDraft draft, {int? productId}) async {
    final branch = ref.read(activeBranchProvider)!;
    final repository = ref.read(inventoryRepositoryProvider);
    final saved = productId == null
        ? await repository.createProduct(draft, branchCode: branch.code)
        : await repository.updateProduct(productId, draft, branchCode: branch.code);
    _refreshDependents();
    return saved;
  }

  /// Activa o desactiva un producto de la tienda activa (solo MANAGER).
  Future<Product> toggleActive(int productId) async {
    final branch = ref.read(activeBranchProvider)!;
    final product = await ref
        .read(inventoryRepositoryProvider)
        .toggleProductActive(productId, branchCode: branch.code);
    _refreshDependents();
    return product;
  }
}

/// Kardex de la tienda activa, cargado página a página.
@riverpod
class MovementHistory extends _$MovementHistory {
  bool _loadingMore = false;
  int? _productId;
  MovementType? _type;

  @override
  Future<PagedList<InventoryMovement>> build({int? productId, MovementType? type}) async {
    _productId = productId;
    _type = type;
    final branch = ref.watch(activeBranchProvider);
    if (branch == null) return const PagedList(items: [], totalCount: 0, nextPage: null);
    final page = await ref
        .watch(inventoryRepositoryProvider)
        .fetchMovements(branchCode: branch.code, page: 1, productId: productId, type: type);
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
          .read(inventoryRepositoryProvider)
          .fetchMovements(
            branchCode: branch.code,
            page: nextPage,
            productId: _productId,
            type: _type,
          );
      state = AsyncData(current.append(page));
    } finally {
      _loadingMore = false;
    }
  }
}
