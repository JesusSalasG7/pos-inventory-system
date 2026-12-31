// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Todas las categorías de la tienda activa (también las inactivas), por nombre.

@ProviderFor(Categories)
final categoriesProvider = CategoriesProvider._();

/// Todas las categorías de la tienda activa (también las inactivas), por nombre.
final class CategoriesProvider
    extends $AsyncNotifierProvider<Categories, List<ProductCategory>> {
  /// Todas las categorías de la tienda activa (también las inactivas), por nombre.
  CategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'categoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoriesHash();

  @$internal
  @override
  Categories create() => Categories();
}

String _$categoriesHash() => r'40b82269848f67a85ee3b59f03987cb24f844436';

/// Todas las categorías de la tienda activa (también las inactivas), por nombre.

abstract class _$Categories extends $AsyncNotifier<List<ProductCategory>> {
  FutureOr<List<ProductCategory>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<List<ProductCategory>>, List<ProductCategory>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<ProductCategory>>,
                List<ProductCategory>
              >,
              AsyncValue<List<ProductCategory>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Todas las subcategorías de la tienda activa (también las inactivas), por nombre.

@ProviderFor(Subcategories)
final subcategoriesProvider = SubcategoriesProvider._();

/// Todas las subcategorías de la tienda activa (también las inactivas), por nombre.
final class SubcategoriesProvider
    extends $AsyncNotifierProvider<Subcategories, List<ProductSubcategory>> {
  /// Todas las subcategorías de la tienda activa (también las inactivas), por nombre.
  SubcategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subcategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subcategoriesHash();

  @$internal
  @override
  Subcategories create() => Subcategories();
}

String _$subcategoriesHash() => r'0bfb82718550d3f4cf61056d4242ff6090c916af';

/// Todas las subcategorías de la tienda activa (también las inactivas), por nombre.

abstract class _$Subcategories
    extends $AsyncNotifier<List<ProductSubcategory>> {
  FutureOr<List<ProductSubcategory>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<List<ProductSubcategory>>,
              List<ProductSubcategory>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<ProductSubcategory>>,
                List<ProductSubcategory>
              >,
              AsyncValue<List<ProductSubcategory>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Catálogo completo (también productos inactivos) de la tienda activa con su stock.

@ProviderFor(InventoryCatalog)
final inventoryCatalogProvider = InventoryCatalogProvider._();

/// Catálogo completo (también productos inactivos) de la tienda activa con su stock.
final class InventoryCatalogProvider
    extends $AsyncNotifierProvider<InventoryCatalog, List<StockedProduct>> {
  /// Catálogo completo (también productos inactivos) de la tienda activa con su stock.
  InventoryCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventoryCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventoryCatalogHash();

  @$internal
  @override
  InventoryCatalog create() => InventoryCatalog();
}

String _$inventoryCatalogHash() => r'29fe7415ccb4ead1f36f21c99472e2cb02b757e8';

/// Catálogo completo (también productos inactivos) de la tienda activa con su stock.

abstract class _$InventoryCatalog extends $AsyncNotifier<List<StockedProduct>> {
  FutureOr<List<StockedProduct>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<List<StockedProduct>>, List<StockedProduct>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<StockedProduct>>,
                List<StockedProduct>
              >,
              AsyncValue<List<StockedProduct>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Kardex de la tienda activa, cargado página a página.

@ProviderFor(MovementHistory)
final movementHistoryProvider = MovementHistoryFamily._();

/// Kardex de la tienda activa, cargado página a página.
final class MovementHistoryProvider
    extends
        $AsyncNotifierProvider<MovementHistory, PagedList<InventoryMovement>> {
  /// Kardex de la tienda activa, cargado página a página.
  MovementHistoryProvider._({
    required MovementHistoryFamily super.from,
    required ({int? productId, MovementType? type}) super.argument,
  }) : super(
         retry: null,
         name: r'movementHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$movementHistoryHash();

  @override
  String toString() {
    return r'movementHistoryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  MovementHistory create() => MovementHistory();

  @override
  bool operator ==(Object other) {
    return other is MovementHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$movementHistoryHash() => r'd4e7a3400645402efe02cbc21f8938102321d0cf';

/// Kardex de la tienda activa, cargado página a página.

final class MovementHistoryFamily extends $Family
    with
        $ClassFamilyOverride<
          MovementHistory,
          AsyncValue<PagedList<InventoryMovement>>,
          PagedList<InventoryMovement>,
          FutureOr<PagedList<InventoryMovement>>,
          ({int? productId, MovementType? type})
        > {
  MovementHistoryFamily._()
    : super(
        retry: null,
        name: r'movementHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Kardex de la tienda activa, cargado página a página.

  MovementHistoryProvider call({int? productId, MovementType? type}) =>
      MovementHistoryProvider._(
        argument: (productId: productId, type: type),
        from: this,
      );

  @override
  String toString() => r'movementHistoryProvider';
}

/// Kardex de la tienda activa, cargado página a página.

abstract class _$MovementHistory
    extends $AsyncNotifier<PagedList<InventoryMovement>> {
  late final _$args = ref.$arg as ({int? productId, MovementType? type});
  int? get productId => _$args.productId;
  MovementType? get type => _$args.type;

  FutureOr<PagedList<InventoryMovement>> build({
    int? productId,
    MovementType? type,
  });
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<PagedList<InventoryMovement>>,
              PagedList<InventoryMovement>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<PagedList<InventoryMovement>>,
                PagedList<InventoryMovement>
              >,
              AsyncValue<PagedList<InventoryMovement>>,
              Object?,
              Object?
            >;
    element.handleCreate(
      ref,
      () => build(productId: _$args.productId, type: _$args.type),
    );
  }
}
