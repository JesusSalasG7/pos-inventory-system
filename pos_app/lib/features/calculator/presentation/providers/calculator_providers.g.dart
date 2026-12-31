// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calculator_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CalculatorCustomRate)
final calculatorCustomRateProvider = CalculatorCustomRateProvider._();

final class CalculatorCustomRateProvider
    extends $AsyncNotifierProvider<CalculatorCustomRate, Decimal?> {
  CalculatorCustomRateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calculatorCustomRateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calculatorCustomRateHash();

  @$internal
  @override
  CalculatorCustomRate create() => CalculatorCustomRate();
}

String _$calculatorCustomRateHash() =>
    r'569e2d32e35063d2ddbb3e43453836e42c55c078';

abstract class _$CalculatorCustomRate extends $AsyncNotifier<Decimal?> {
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
