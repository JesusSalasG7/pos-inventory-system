import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/currency/money.dart';
import 'package:pos_app/core/currency/money_formatter.dart';
import 'package:pos_app/core/errors/failure.dart';
import 'package:pos_app/core/formatting/date_formatter.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/theme/app_colors.dart';
import 'package:pos_app/core/theme/app_radius.dart';
import 'package:pos_app/core/theme/app_spacing.dart';
import 'package:pos_app/core/theme/app_typography.dart';
import 'package:pos_app/core/widgets/decimal_input_field.dart';
import 'package:pos_app/core/widgets/section_card.dart';
import 'package:pos_app/core/widgets/skeleton.dart';
import 'package:pos_app/features/calculator/domain/calculator_math.dart';
import 'package:pos_app/features/calculator/presentation/providers/calculator_providers.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/active_rate_provider.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/rate_history_provider.dart';

/// Calculadora USD ↔ VES con la tasa actual del BCV o una tasa propia del
/// usuario. La tasa propia solo se guarda en el dispositivo para cálculos y
/// nunca altera la tasa activa de la tienda.
class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final _amountController = TextEditingController();
  final _customRateController = TextEditingController();
  Timer? _saveCustomRateTimer;

  CalculatorRateSource _rateSource = CalculatorRateSource.bcv;
  ConversionDirection _direction = ConversionDirection.usdToVes;
  bool _customRateLoaded = false;
  bool _customRateDirty = false;

  Decimal? get _amount => tryParseUserDecimal(_amountController.text);
  Decimal? get _customRate => tryParseUserDecimal(_customRateController.text);

  @override
  void initState() {
    super.initState();
    final initialCustomRate = ref.read(calculatorCustomRateProvider).value;
    if (initialCustomRate != null) {
      _applyLoadedCustomRate(initialCustomRate);
    }
  }

  @override
  void dispose() {
    _saveCustomRateTimer?.cancel();
    _amountController.dispose();
    _customRateController.dispose();
    super.dispose();
  }

  void _applyLoadedCustomRate(Decimal rate) {
    if (_customRateLoaded || _customRateDirty) return;
    _customRateLoaded = true;
    _customRateController.text = DecimalInputField.textOf(rate);
  }

  void _scheduleCustomRateSave() {
    _saveCustomRateTimer?.cancel();
    final candidate = _customRate;
    _saveCustomRateTimer = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final valid = (candidate != null && candidate > Decimal.zero) ? candidate : null;
      unawaited(ref.read(calculatorCustomRateProvider.notifier).save(valid));
    });
  }

  void _setCustomRate(Decimal rate) {
    _saveCustomRateTimer?.cancel();
    _customRateDirty = true;
    _customRateLoaded = true;
    setState(() => _customRateController.text = DecimalInputField.textOf(rate));
    unawaited(ref.read(calculatorCustomRateProvider.notifier).save(rate));
  }

  Future<void> _refreshBcv() async {
    refreshBcvRate(ref);
    try {
      await ref.read(bcvRateProvider.future);
    } on Object {
      // El error ya queda reflejado en la tarjeta de la tasa BCV.
    }
  }

  Decimal? _effectiveRate(AsyncValue<BcvRate> bcv) {
    return switch (_rateSource) {
      CalculatorRateSource.bcv => bcv.value?.rate,
      CalculatorRateSource.custom => _customRate,
    };
  }

  void _swapDirection(Decimal? effectiveRate) {
    final currentResult = CalculatorMath.convert(
      amount: _amount,
      rate: effectiveRate,
      direction: _direction,
    );
    setState(() {
      _direction = _direction.flipped;
      if (currentResult != null && currentResult > Decimal.zero) {
        _amountController.text = DecimalInputField.textOf(currentResult);
      }
    });
  }

  void _selectAmount(Decimal amount) {
    setState(() => _amountController.text = DecimalInputField.textOf(amount));
  }

  void _clearAmount() {
    setState(_amountController.clear);
  }

  Future<void> _copyResult(String formattedResult) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: formattedResult));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(Strings.calculatorCopied)));
  }

  String _formatMoney(Decimal amount, {required bool isUsd}) =>
      isUsd ? MoneyFormatter.usd(amount) : MoneyFormatter.ves(amount);

  String _formatChip(Decimal amount, {required bool isUsd}) {
    final number = MoneyFormatter.number(amount, maxDecimals: 0);
    return isUsd ? '\$ $number' : 'Bs $number';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<Decimal?>>(calculatorCustomRateProvider, (_, next) {
      final loaded = next.value;
      if (loaded != null && !_customRateLoaded && !_customRateDirty) {
        setState(() => _applyLoadedCustomRate(loaded));
      }
    });

    final bcv = ref.watch(bcvRateProvider);
    final activeRate = ref.watch(activeRateProvider).value;
    final bcvValue = bcv.value?.rate;
    final effectiveRate = _effectiveRate(bcv);
    final hasValidRate = effectiveRate != null && effectiveRate > Decimal.zero;
    final isUsdInput = _direction == ConversionDirection.usdToVes;

    final result = CalculatorMath.convert(
      amount: _amount,
      rate: effectiveRate,
      direction: _direction,
    );
    final bcvComparison =
        _rateSource == CalculatorRateSource.custom && hasValidRate && bcvValue != null
        ? CalculatorMath.convert(amount: _amount, rate: bcvValue, direction: _direction)
        : null;
    final conversionDiff =
        _rateSource == CalculatorRateSource.custom && hasValidRate && bcvValue != null
        ? CalculatorMath.conversionDifference(
            amount: _amount,
            rate: effectiveRate,
            bcvRate: bcvValue,
            direction: _direction,
          )
        : null;
    final quickRows = CalculatorMath.quickReferenceTable(
      rate: effectiveRate,
      direction: _direction,
    );

    final quickAmounts = isUsdInput
        ? CalculatorMath.quickUsdAmounts
        : CalculatorMath.quickVesAmounts;

    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.calculatorTitle),
        actions: [
          IconButton(
            tooltip: Strings.calculatorRefreshBcv,
            onPressed: _refreshBcv,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshBcv,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _RateSourceCard(
              source: _rateSource,
              bcv: bcv,
              activeRate: activeRate,
              customRateController: _customRateController,
              onSourceChanged: (next) => setState(() => _rateSource = next),
              onCustomRateChanged: (_) {
                _customRateDirty = true;
                _customRateLoaded = true;
                setState(() {});
                _scheduleCustomRateSave();
              },
              onUsePresetRate: _setCustomRate,
              onRetryBcv: _refreshBcv,
            ),
            const SizedBox(height: AppSpacing.md),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DirectionHeader(
                    direction: _direction,
                    onSwap: () => _swapDirection(effectiveRate),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DecimalInputField(
                    controller: _amountController,
                    label: isUsdInput
                        ? Strings.calculatorAmountInUsd
                        : Strings.calculatorAmountInVes,
                    hint: '0,00',
                    prefixText: isUsdInput ? r'$ ' : 'Bs ',
                    maxDecimals: moneyScale,
                    large: true,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final amount in quickAmounts)
                        ActionChip(
                          label: Text(_formatChip(amount, isUsd: isUsdInput)),
                          onPressed: () => _selectAmount(amount),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _ResultBox(
                    isUsdOutput: !isUsdInput,
                    result: result,
                    effectiveRate: hasValidRate ? effectiveRate : null,
                    rateSource: _rateSource,
                    bcvComparison: bcvComparison,
                    conversionDiff: conversionDiff,
                    hasInput: _amountController.text.trim().isNotEmpty,
                    onCopy: result == null
                        ? null
                        : () => _copyResult(_formatMoney(result, isUsd: !isUsdInput)),
                    onClear: _amountController.text.isEmpty ? null : _clearAmount,
                  ),
                ],
              ),
            ),
            if (effectiveRate != null && quickRows.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              SectionCard(
                title: Strings.calculatorReferenceTitle.toUpperCase(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Strings.calculatorReferenceSubtitle(MoneyFormatter.rate(effectiveRate)),
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final (index, row) in quickRows.indexed) ...[
                      if (index > 0) const Divider(height: 1),
                      InkWell(
                        borderRadius: AppRadius.smAll,
                        onTap: () => _selectAmount(row.input),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: AppSpacing.sm,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _formatMoney(row.input, isUsd: isUsdInput),
                                    style: AppTypography.body.copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: AppTypography.tabular,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 16,
                                  color: AppColors.textMuted,
                                ),
                                Expanded(
                                  child: Text(
                                    _formatMoney(row.output, isUsd: !isUsdInput),
                                    textAlign: TextAlign.end,
                                    style: AppTypography.amount(16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RateSourceCard extends StatelessWidget {
  const _RateSourceCard({
    required this.source,
    required this.bcv,
    required this.activeRate,
    required this.customRateController,
    required this.onSourceChanged,
    required this.onCustomRateChanged,
    required this.onUsePresetRate,
    required this.onRetryBcv,
  });

  final CalculatorRateSource source;
  final AsyncValue<BcvRate> bcv;
  final Decimal? activeRate;
  final TextEditingController customRateController;
  final ValueChanged<CalculatorRateSource> onSourceChanged;
  final ValueChanged<Decimal?> onCustomRateChanged;
  final ValueChanged<Decimal> onUsePresetRate;
  final VoidCallback onRetryBcv;

  @override
  Widget build(BuildContext context) {
    final bcvValue = bcv.value;
    final showActivePreset =
        activeRate != null && (bcvValue == null || activeRate != bcvValue.rate);

    return SectionCard(
      color: AppColors.primarySoft,
      title: Strings.calculatorRateSection.toUpperCase(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<CalculatorRateSource>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: CalculatorRateSource.bcv,
                  label: Text(Strings.calculatorRateBcv),
                ),
                ButtonSegment(
                  value: CalculatorRateSource.custom,
                  label: Text(Strings.calculatorRateCustom),
                ),
              ],
              selected: {source},
              onSelectionChanged: (selection) => onSourceChanged(selection.first),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (source == CalculatorRateSource.bcv)
            _BcvRateSummary(
              bcv: bcv,
              onRetry: onRetryBcv,
              onUseCustomRate: () => onSourceChanged(CalculatorRateSource.custom),
            )
          else ...[
            DecimalInputField(
              controller: customRateController,
              label: Strings.newRateLabel,
              hint: Strings.calculatorCustomRateHint,
              prefixText: '${Strings.rateUnit} ',
              maxDecimals: rateScale,
              large: true,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (customRateController.text.trim().isEmpty) return null;
                return (value ?? Decimal.zero) > Decimal.zero ? null : Strings.rateMustBePositive;
              },
              onChanged: onCustomRateChanged,
            ),
            if (bcvValue != null || showActivePreset) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  if (bcvValue != null)
                    TextButton.icon(
                      onPressed: () => onUsePresetRate(bcvValue.rate),
                      icon: const Icon(Icons.account_balance_rounded, size: 18),
                      label: Text('${Strings.useBcvRate} (${MoneyFormatter.rate(bcvValue.rate)})'),
                    ),
                  if (showActivePreset)
                    TextButton.icon(
                      onPressed: () => onUsePresetRate(activeRate!),
                      icon: const Icon(Icons.storefront_rounded, size: 18),
                      label: Text(
                        '${Strings.calculatorUseActiveRate} (${MoneyFormatter.rate(activeRate!)})',
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
            Text(
              Strings.calculatorLocalOnlyNote,
              style: AppTypography.bodySmall.copyWith(fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _BcvRateSummary extends StatelessWidget {
  const _BcvRateSummary({required this.bcv, required this.onRetry, required this.onUseCustomRate});

  final AsyncValue<BcvRate> bcv;
  final VoidCallback onRetry;
  final VoidCallback onUseCustomRate;

  @override
  Widget build(BuildContext context) {
    if (bcv.hasValue) {
      final value = bcv.requireValue;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${Strings.rateUnit} ${MoneyFormatter.rate(value.rate)}',
            style: AppTypography.amount(30),
          ),
          Text(
            Strings.bcvUpdatedAt(DateFormatter.date(value.updatedAt)),
            style: AppTypography.bodySmall,
          ),
          if (value.isStale) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              Strings.rateStaleNotice,
              style: AppTypography.bodySmall.copyWith(color: AppColors.warning),
            ),
          ],
        ],
      );
    }
    if (bcv.hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Failure.from(bcv.error!).message, style: AppTypography.body),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(Strings.retry),
              ),
              TextButton.icon(
                onPressed: onUseCustomRate,
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: const Text(Strings.calculatorRateCustom),
              ),
            ],
          ),
        ],
      );
    }
    return const SkeletonBox(height: 44);
  }
}

class _DirectionHeader extends StatelessWidget {
  const _DirectionHeader({required this.direction, required this.onSwap});

  final ConversionDirection direction;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final isUsdInput = direction == ConversionDirection.usdToVes;
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: AppRadius.pillAll,
            ),
            child: Text(
              isUsdInput ? Strings.dollars : Strings.bolivars,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(fontSize: 14, color: AppColors.textPrimary),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton(
          tooltip: Strings.calculatorSwap,
          onPressed: onSwap,
          constraints: const BoxConstraints(
            minWidth: AppSpacing.minTouchTarget,
            minHeight: AppSpacing.minTouchTarget,
          ),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
          ),
          icon: const Icon(Icons.swap_horiz_rounded),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: AppRadius.pillAll,
            ),
            child: Text(
              isUsdInput ? Strings.bolivars : Strings.dollars,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(fontSize: 14, color: AppColors.primaryDark),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultBox extends StatelessWidget {
  const _ResultBox({
    required this.isUsdOutput,
    required this.result,
    required this.effectiveRate,
    required this.rateSource,
    required this.bcvComparison,
    required this.conversionDiff,
    required this.hasInput,
    required this.onCopy,
    required this.onClear,
  });

  final bool isUsdOutput;
  final Decimal? result;
  final Decimal? effectiveRate;
  final CalculatorRateSource rateSource;
  final Decimal? bcvComparison;
  final Decimal? conversionDiff;
  final bool hasInput;
  final VoidCallback? onCopy;
  final VoidCallback? onClear;

  String _formatOutput(Decimal value) =>
      isUsdOutput ? MoneyFormatter.usd(value) : MoneyFormatter.ves(value);

  @override
  Widget build(BuildContext context) {
    final loadedResult = result;
    final rate = effectiveRate;
    final comparison = bcvComparison;
    final diff = conversionDiff;

    final statusText = rate != null
        ? Strings.calculatorRateApplied(MoneyFormatter.rate(rate))
        : rateSource == CalculatorRateSource.custom
        ? Strings.calculatorEnterValidRate
        : Strings.calculatorWaitingBcv;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(color: AppColors.ink, borderRadius: AppRadius.lgAll),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (isUsdOutput ? Strings.calculatorEquivalentUsd : Strings.calculatorEquivalentVes)
                .toUpperCase(),
            style: AppTypography.label.copyWith(color: AppColors.onInkMuted),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              loadedResult == null
                  ? (rate == null || hasInput ? '—' : _formatOutput(Decimal.zero))
                  : _formatOutput(loadedResult),
              style: AppTypography.amount(34, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(statusText, style: AppTypography.bodySmall.copyWith(color: AppColors.onInkMuted)),
          if (comparison != null && diff != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              Strings.calculatorWithBcv(_formatOutput(comparison)),
              style: AppTypography.bodySmall.copyWith(color: AppColors.onInkMuted),
            ),
            Text(
              Strings.calculatorDiffWithBcv(
                diff > Decimal.zero ? '+${_formatOutput(diff)}' : _formatOutput(diff),
              ),
              style: AppTypography.bodySmall.copyWith(
                color: diff == Decimal.zero ? AppColors.onInkMuted : AppColors.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              TextButton.icon(
                onPressed: onCopy,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.white,
                  disabledForegroundColor: AppColors.onInkMuted.withValues(alpha: 0.45),
                  minimumSize: const Size(0, AppSpacing.minTouchTarget),
                ),
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text(Strings.calculatorCopy),
              ),
              TextButton.icon(
                onPressed: onClear,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.onInkMuted,
                  disabledForegroundColor: AppColors.onInkMuted.withValues(alpha: 0.45),
                  minimumSize: const Size(0, AppSpacing.minTouchTarget),
                ),
                icon: const Icon(Icons.backspace_outlined, size: 18),
                label: const Text(Strings.calculatorClear),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
