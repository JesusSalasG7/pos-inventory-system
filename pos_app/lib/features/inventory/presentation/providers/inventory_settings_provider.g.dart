// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Configuración global de inventario: stock mínimo manual o dinámico.
/// La cambia un MANAGER; al cambiarla se recargan catálogo y alertas.

@ProviderFor(InventorySettingsController)
final inventorySettingsControllerProvider =
    InventorySettingsControllerProvider._();

/// Configuración global de inventario: stock mínimo manual o dinámico.
/// La cambia un MANAGER; al cambiarla se recargan catálogo y alertas.
final class InventorySettingsControllerProvider
    extends
        $AsyncNotifierProvider<InventorySettingsController, InventorySettings> {
  /// Configuración global de inventario: stock mínimo manual o dinámico.
  /// La cambia un MANAGER; al cambiarla se recargan catálogo y alertas.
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
    r'1acf5406323c3bece6301558f57e1cfc20f48b68';

/// Configuración global de inventario: stock mínimo manual o dinámico.
/// La cambia un MANAGER; al cambiarla se recargan catálogo y alertas.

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
