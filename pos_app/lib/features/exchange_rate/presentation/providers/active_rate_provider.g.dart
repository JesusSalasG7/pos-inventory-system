// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_rate_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tasa activa de la tienda actual con su origen y día; `null` si aún no tiene.
///
/// Reutiliza el caché local por tienda dentro de [cacheTtl] para evitar
/// consultas repetidas. Si falla la red, devuelve la última guardada marcada
/// con `isStale: true`.

@ProviderFor(ActiveExchangeRate)
final activeExchangeRateProvider = ActiveExchangeRateProvider._();

/// Tasa activa de la tienda actual con su origen y día; `null` si aún no tiene.
///
/// Reutiliza el caché local por tienda dentro de [cacheTtl] para evitar
/// consultas repetidas. Si falla la red, devuelve la última guardada marcada
/// con `isStale: true`.
final class ActiveExchangeRateProvider
    extends $AsyncNotifierProvider<ActiveExchangeRate, ExchangeRate?> {
  /// Tasa activa de la tienda actual con su origen y día; `null` si aún no tiene.
  ///
  /// Reutiliza el caché local por tienda dentro de [cacheTtl] para evitar
  /// consultas repetidas. Si falla la red, devuelve la última guardada marcada
  /// con `isStale: true`.
  ActiveExchangeRateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeExchangeRateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeExchangeRateHash();

  @$internal
  @override
  ActiveExchangeRate create() => ActiveExchangeRate();
}

String _$activeExchangeRateHash() =>
    r'7753892336f1ebb4368a7655f99b82f3e1c83832';

/// Tasa activa de la tienda actual con su origen y día; `null` si aún no tiene.
///
/// Reutiliza el caché local por tienda dentro de [cacheTtl] para evitar
/// consultas repetidas. Si falla la red, devuelve la última guardada marcada
/// con `isStale: true`.

abstract class _$ActiveExchangeRate extends $AsyncNotifier<ExchangeRate?> {
  FutureOr<ExchangeRate?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ExchangeRate?>, ExchangeRate?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ExchangeRate?>, ExchangeRate?>,
              AsyncValue<ExchangeRate?>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Valor de la tasa activa de la tienda actual (VES por 1 USD); `null` si no hay.

@ProviderFor(ActiveRate)
final activeRateProvider = ActiveRateProvider._();

/// Valor de la tasa activa de la tienda actual (VES por 1 USD); `null` si no hay.
final class ActiveRateProvider
    extends $AsyncNotifierProvider<ActiveRate, Decimal?> {
  /// Valor de la tasa activa de la tienda actual (VES por 1 USD); `null` si no hay.
  ActiveRateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeRateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeRateHash();

  @$internal
  @override
  ActiveRate create() => ActiveRate();
}

String _$activeRateHash() => r'feda224e2e4d1077893bc706fb412e9978006aed';

/// Valor de la tasa activa de la tienda actual (VES por 1 USD); `null` si no hay.

abstract class _$ActiveRate extends $AsyncNotifier<Decimal?> {
  FutureOr<Decimal?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Decimal?>, Decimal?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Decimal?>, Decimal?>,
              AsyncValue<Decimal?>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
