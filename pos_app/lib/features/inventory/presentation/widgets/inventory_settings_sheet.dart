import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/errors/failure.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/theme/app_spacing.dart';
import 'package:pos_app/core/theme/app_typography.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';
import 'package:pos_app/features/inventory/presentation/providers/inventory_settings_provider.dart';

/// Hoja para que un MANAGER elija el modo global de stock mínimo (manual o dinámico).
Future<void> showInventorySettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _InventorySettingsSheet(),
  );
}

class _InventorySettingsSheet extends ConsumerStatefulWidget {
  const _InventorySettingsSheet();

  @override
  ConsumerState<_InventorySettingsSheet> createState() => _InventorySettingsSheetState();
}

class _InventorySettingsSheetState extends ConsumerState<_InventorySettingsSheet> {
  bool _isSaving = false;

  Future<void> _selectMode(MinimumStockMode mode) async {
    final current =
        ref.read(inventorySettingsControllerProvider).value?.minimumStockMode ??
        MinimumStockMode.manual;
    if (_isSaving || mode == current) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSaving = true);
    try {
      await ref.read(inventorySettingsControllerProvider.notifier).setMinimumStockMode(mode);
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              mode == MinimumStockMode.manual
                  ? Strings.minimumStockModeManualSaved
                  : Strings.minimumStockModeDynamicSaved,
            ),
          ),
        );
    } on Failure catch (failure) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings =
        ref.watch(inventorySettingsControllerProvider).value ?? const InventorySettings();
    final isDynamic = settings.minimumStockMode == MinimumStockMode.dynamicMode;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(Strings.minimumStockSettingsTitle, style: AppTypography.title),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<MinimumStockMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: MinimumStockMode.manual,
                    label: Text(Strings.minimumStockModeManual),
                  ),
                  ButtonSegment(
                    value: MinimumStockMode.dynamicMode,
                    label: Text(Strings.minimumStockModeDynamic),
                  ),
                ],
                selected: {settings.minimumStockMode},
                onSelectionChanged: _isSaving ? null : (selection) => _selectMode(selection.first),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              isDynamic
                  ? Strings.minimumStockModeDynamicHint
                  : Strings.minimumStockModeManualHint,
              style: AppTypography.bodySmall,
            ),
            if (_isSaving) ...[
              const SizedBox(height: AppSpacing.md),
              const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}
