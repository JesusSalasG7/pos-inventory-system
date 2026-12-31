import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/features/auth/presentation/providers/session_controller.dart';
import 'package:pos_app/features/home/presentation/providers/dashboard_providers.dart';
import 'package:pos_app/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';
import 'package:pos_app/features/inventory/presentation/providers/catalog_providers.dart';
import 'package:pos_app/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'inventory_settings_provider.g.dart';

/// Configuración de inventario de la tienda activa: stock mínimo manual o dinámico.
@Riverpod(keepAlive: true)
class InventorySettingsController extends _$InventorySettingsController {
  @override
  Future<InventorySettings> build() async {
    final status = ref.watch(sessionControllerProvider.select((session) => session.status));
    final branch = ref.watch(activeBranchProvider);
    if (status != SessionStatus.ready || branch == null) return const InventorySettings();
    return ref.watch(inventoryRepositoryProvider).fetchInventorySettings(branchCode: branch.code);
  }

  /// Cambia entre stock mínimo manual y dinámico en la tienda activa. Lanza `Failure`.
  Future<void> setMinimumStockMode(MinimumStockMode mode) async {
    final branch = ref.read(activeBranchProvider)!;
    final saved = await ref
        .read(inventoryRepositoryProvider)
        .updateInventorySettings(branchCode: branch.code, minimumStockMode: mode);
    state = AsyncData(saved);
    ref
      ..invalidate(inventoryCatalogProvider)
      ..invalidate(sellableCatalogProvider)
      ..invalidate(lowStockCountProvider);
  }
}
