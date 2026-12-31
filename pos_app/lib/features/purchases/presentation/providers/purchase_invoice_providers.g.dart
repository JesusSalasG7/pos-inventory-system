// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_invoice_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Historial de facturas de compra de la sucursal activa, página a página.

@ProviderFor(PurchaseInvoiceHistory)
final purchaseInvoiceHistoryProvider = PurchaseInvoiceHistoryProvider._();

/// Historial de facturas de compra de la sucursal activa, página a página.
final class PurchaseInvoiceHistoryProvider
    extends
        $AsyncNotifierProvider<
          PurchaseInvoiceHistory,
          PagedList<PurchaseInvoice>
        > {
  /// Historial de facturas de compra de la sucursal activa, página a página.
  PurchaseInvoiceHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'purchaseInvoiceHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$purchaseInvoiceHistoryHash();

  @$internal
  @override
  PurchaseInvoiceHistory create() => PurchaseInvoiceHistory();
}

String _$purchaseInvoiceHistoryHash() =>
    r'd54062fbe63b60cb393d10ef4d5786f323a01919';

/// Historial de facturas de compra de la sucursal activa, página a página.

abstract class _$PurchaseInvoiceHistory
    extends $AsyncNotifier<PagedList<PurchaseInvoice>> {
  FutureOr<PagedList<PurchaseInvoice>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<PagedList<PurchaseInvoice>>,
              PagedList<PurchaseInvoice>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<PagedList<PurchaseInvoice>>,
                PagedList<PurchaseInvoice>
              >,
              AsyncValue<PagedList<PurchaseInvoice>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
