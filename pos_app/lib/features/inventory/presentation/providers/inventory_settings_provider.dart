import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/features/auth/presentation/providers/session_controller.dart';
import 'package:pos_app/features/home/presentation/providers/dashboard_providers.dart';
import 'package:pos_app/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';
import 'package:pos_app/features/inventory/presentation/providers/catalog_providers.dart';
import 'package:pos_app/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'inventory_settings_provider.g.dart';

/// Configuración global de inventario: stock mínimo manual o dinámico.
/// La cambia un MANAGER; al cambiarla se recargan catálogo y alertas.
@Riverpod(keepAlive: true)
class InventorySettingsController extends _$InventorySettingsController {
  @override
  Future<InventorySettings> build() async {
    final status = ref.watch(sessionControllerProvider.select((session) => session.status));
    if (status != SessionStatus.ready) return const InventorySettings();
    return ref.watch(inventoryRepositoryProvider).fetchInventorySettings();
  }

  /// Cambia entre stock mínimo manual y dinámico para todo el negocio. Lanza `Failure`.
  Future<void> setMinimumStockMode(MinimumStockMode mode) async {
    final saved = await ref
        .read(inventoryRepositoryProvider)
        .updateInventorySettings(minimumStockMode: mode);
    state = AsyncData(saved);
    ref
      ..invalidate(inventoryCatalogProvider)
      ..invalidate(sellableCatalogProvider)
      ..invalidate(lowStockCountProvider);
  }
}
