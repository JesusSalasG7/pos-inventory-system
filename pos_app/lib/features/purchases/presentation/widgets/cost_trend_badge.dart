import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:pos_app/core/currency/money.dart';
import 'package:pos_app/core/currency/money_formatter.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/theme/app_colors.dart';
import 'package:pos_app/core/theme/app_radius.dart';
import 'package:pos_app/core/theme/app_spacing.dart';
import 'package:pos_app/core/theme/app_typography.dart';
import 'package:pos_app/features/purchases/domain/entities/purchase_invoice.dart';

/// Calcula diferencia en USD y porcentaje entre `previousCost` y `newCost`.
({Decimal diff, Decimal? percent, CostTrend trend}) compareCosts({
  required Decimal previousCost,
  required Decimal newCost,
}) {
  final diff = quantizeMoney(newCost - previousCost);
  final percent = previousCost > Decimal.zero
      ? divide(diff * Decimal.fromInt(100), previousCost).round(scale: 1)
      : null;
  final trend = diff > Decimal.zero
      ? CostTrend.up
      : diff < Decimal.zero
      ? CostTrend.down
      : CostTrend.unchanged;
  return (diff: diff, percent: percent, trend: trend);
}

/// Etiqueta visual que indica si el costo subió, bajó o siguió igual.
class CostTrendBadge extends StatelessWidget {
  const CostTrendBadge({
    required this.previousCostUsd,
    required this.newCostUsd,
    super.key,
  });

  final Decimal previousCostUsd;
  final Decimal newCostUsd;

  @override
  Widget build(BuildContext context) {
    final result = compareCosts(previousCost: previousCostUsd, newCost: newCostUsd);
    final diffAbsText = MoneyFormatter.usd(result.diff.abs());
    final percentText = result.percent == null
        ? null
        : '${result.percent!.abs().toStringAsFixed(1).replaceAll('.', ',')}%';

    final (icon, foreground, background, text) = switch (result.trend) {
      CostTrend.up => (
        Icons.trending_up_rounded,
        AppColors.error,
        AppColors.errorSoft,
        Strings.costUp(diffAbsText, percentText),
      ),
      CostTrend.down => (
        Icons.trending_down_rounded,
        AppColors.success,
        AppColors.successSoft,
        Strings.costDown('-$diffAbsText', percentText == null ? null : '-$percentText'),
      ),
      CostTrend.unchanged => (
        Icons.remove_rounded,
        AppColors.textSecondary,
        AppColors.surfaceMuted,
        Strings.costUnchanged,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(color: background, borderRadius: AppRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(
                color: foreground,
                fontFeatures: AppTypography.tabular,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
