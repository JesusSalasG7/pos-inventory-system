// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Configuración de inventario de la tienda activa: stock mínimo manual o dinámico.

@ProviderFor(InventorySettingsController)
final inventorySettingsControllerProvider =
    InventorySettingsControllerProvider._();

/// Configuración de inventario de la tienda activa: stock mínimo manual o dinámico.
final class InventorySettingsControllerProvider
    extends
        $AsyncNotifierProvider<InventorySettingsController, InventorySettings> {
  /// Configuración de inventario de la tienda activa: stock mínimo manual o dinámico.
  InventorySettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inventorySettingsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inventorySettingsControllerHash();

  @$internal
  @override
  InventorySettingsController create() => InventorySettingsController();
}

String _$inventorySettingsControllerHash() =>
    r'4202a341900f6d5a433a4e5d77880ab45a8474ef';

/// Configuración de inventario de la tienda activa: stock mínimo manual o dinámico.

abstract class _$InventorySettingsController
    extends $AsyncNotifier<InventorySettings> {
  FutureOr<InventorySettings> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<InventorySettings>, InventorySettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<InventorySettings>, InventorySettings>,
              AsyncValue<InventorySettings>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
