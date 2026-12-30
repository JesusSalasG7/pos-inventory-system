// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_invoice_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(purchaseInvoiceRepository)
final purchaseInvoiceRepositoryProvider = PurchaseInvoiceRepositoryProvider._();

final class PurchaseInvoiceRepositoryProvider
    extends
        $FunctionalProvider<
          PurchaseInvoiceRepository,
          PurchaseInvoiceRepository,
          PurchaseInvoiceRepository
        >
    with $Provider<PurchaseInvoiceRepository> {
  PurchaseInvoiceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'purchaseInvoiceRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$purchaseInvoiceRepositoryHash();

  @$internal
  @override
  $ProviderElement<PurchaseInvoiceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PurchaseInvoiceRepository create(Ref ref) {
    return purchaseInvoiceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PurchaseInvoiceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PurchaseInvoiceRepository>(value),
    );
  }
}

String _$purchaseInvoiceRepositoryHash() =>
    r'8415d772ba00ff666c2f7078df9d053223629586';
