// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rate_history_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tasa oficial del BCV, solo como referencia. Reutiliza el caché local durante
/// [bcvRateCacheTtl] y, si falla la red, devuelve la última guardada marcada como
/// desactualizada (`isStale: true`).

@ProviderFor(bcvRate)
final bcvRateProvider = BcvRateProvider._();

/// Tasa oficial del BCV, solo como referencia. Reutiliza el caché local durante
/// [bcvRateCacheTtl] y, si falla la red, devuelve la última guardada marcada como
/// desactualizada (`isStale: true`).

final class BcvRateProvider
    extends $FunctionalProvider<AsyncValue<BcvRate>, BcvRate, FutureOr<BcvRate>>
    with $FutureModifier<BcvRate>, $FutureProvider<BcvRate> {
  /// Tasa oficial del BCV, solo como referencia. Reutiliza el caché local durante
  /// [bcvRateCacheTtl] y, si falla la red, devuelve la última guardada marcada como
  /// desactualizada (`isStale: true`).
  BcvRateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bcvRateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bcvRateHash();

  @$internal
  @override
  $FutureProviderElement<BcvRate> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<BcvRate> create(Ref ref) {
    return bcvRate(ref);
  }
}

String _$bcvRateHash() => r'26306a16bcfcd5893efe6fe8e907347f1d05d3cc';

/// Histórico de tasas, cargado página a página.

@ProviderFor(RateHistory)
final rateHistoryProvider = RateHistoryProvider._();

/// Histórico de tasas, cargado página a página.
final class RateHistoryProvider
    extends $AsyncNotifierProvider<RateHistory, PagedList<ExchangeRate>> {
  /// Histórico de tasas, cargado página a página.
  RateHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rateHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rateHistoryHash();

  @$internal
  @override
  RateHistory create() => RateHistory();
}

String _$rateHistoryHash() => r'019774b47e17407afcac131bfb91158f4422bc65';

/// Histórico de tasas, cargado página a página.

abstract class _$RateHistory extends $AsyncNotifier<PagedList<ExchangeRate>> {
  FutureOr<PagedList<ExchangeRate>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<PagedList<ExchangeRate>>,
              PagedList<ExchangeRate>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<PagedList<ExchangeRate>>,
                PagedList<ExchangeRate>
              >,
              AsyncValue<PagedList<ExchangeRate>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
