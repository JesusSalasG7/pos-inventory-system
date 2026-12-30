// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Productos activos con su stock en la sucursal activa, para vender.
///
/// Se mantiene en memoria (`keepAlive`) para evitar refetches en cada
/// navegación y se invalida de forma explícita tras ventas o cambios de stock.
/// Si falla la red, devuelve la última copia guardada de la tienda.

@ProviderFor(sellableCatalog)
final sellableCatalogProvider = SellableCatalogProvider._();

/// Productos activos con su stock en la sucursal activa, para vender.
///
/// Se mantiene en memoria (`keepAlive`) para evitar refetches en cada
/// navegación y se invalida de forma explícita tras ventas o cambios de stock.
/// Si falla la red, devuelve la última copia guardada de la tienda.

final class SellableCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<StockedProduct>>,
          List<StockedProduct>,
          FutureOr<List<StockedProduct>>
        >
    with
        $FutureModifier<List<StockedProduct>>,
        $FutureProvider<List<StockedProduct>> {
  /// Productos activos con su stock en la sucursal activa, para vender.
  ///
  /// Se mantiene en memoria (`keepAlive`) para evitar refetches en cada
  /// navegación y se invalida de forma explícita tras ventas o cambios de stock.
  /// Si falla la red, devuelve la última copia guardada de la tienda.
  SellableCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sellableCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sellableCatalogHash();

  @$internal
  @override
  $FutureProviderElement<List<StockedProduct>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<StockedProduct>> create(Ref ref) {
    return sellableCatalog(ref);
  }
}

String _$sellableCatalogHash() => r'c18d5bfd19810e0f25269eceabd6c255c29e3e93';
