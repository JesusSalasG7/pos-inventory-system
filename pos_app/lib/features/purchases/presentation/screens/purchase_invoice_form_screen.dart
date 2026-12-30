import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_app/app/router/route_names.dart';
import 'package:pos_app/core/currency/money.dart';
import 'package:pos_app/core/currency/money_formatter.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/errors/failure.dart';
import 'package:pos_app/core/formatting/date_formatter.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/core/theme/app_colors.dart';
import 'package:pos_app/core/theme/app_spacing.dart';
import 'package:pos_app/core/theme/app_typography.dart';
import 'package:pos_app/core/widgets/decimal_input_field.dart';
import 'package:pos_app/core/widgets/primary_button.dart';
import 'package:pos_app/core/widgets/search_field.dart';
import 'package:pos_app/core/widgets/section_card.dart';
import 'package:pos_app/features/auth/presentation/screens/auth_scaffold.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/active_rate_provider.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/rate_history_provider.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';
import 'package:pos_app/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:pos_app/features/purchases/domain/entities/purchase_invoice.dart';
import 'package:pos_app/features/purchases/presentation/providers/purchase_invoice_providers.dart';
import 'package:pos_app/features/purchases/presentation/widgets/cost_trend_badge.dart';

class _DraftLine {
  _DraftLine(this.stocked);

  final StockedProduct stocked;
  Decimal? quantity;
  Decimal? unitCost;
  bool updateCost = true;
  Decimal? newSalePriceUsd;

  Decimal? resolvedCostUsd(Currency currency, Decimal? activeRate) {
    final raw = unitCost;
    if (raw == null || raw < Decimal.zero) return null;
    if (currency == Currency.usd) return quantizeMoney(raw);
    if (activeRate == null || activeRate <= Decimal.zero) return null;
    return quantizeMoney(divide(raw, activeRate));
  }

  Decimal? subtotalUsd(Currency currency, Decimal? activeRate) {
    final qty = quantity;
    final costUsd = resolvedCostUsd(currency, activeRate);
    if (qty == null || qty <= Decimal.zero || costUsd == null) return null;
    return quantizeMoney(qty * costUsd);
  }

  Decimal? subtotalVes(Currency currency) {
    final qty = quantity;
    final raw = unitCost;
    if (currency != Currency.ves || qty == null || qty <= Decimal.zero || raw == null) return null;
    return quantizeMoney(qty * raw);
  }

  bool get isValid {
    final qty = quantity;
    final raw = unitCost;
    final sale = newSalePriceUsd;
    return qty != null &&
        qty > Decimal.zero &&
        raw != null &&
        raw >= Decimal.zero &&
        (sale == null || sale >= Decimal.zero);
  }
}

/// Pantalla para registrar una factura de compra: permite agregar productos,
/// comparar si el costo subió o bajó, decidir si se actualiza costo/venta y
/// sumar las entradas al inventario.
class PurchaseInvoiceFormScreen extends ConsumerStatefulWidget {
  const PurchaseInvoiceFormScreen({super.key});

  @override
  ConsumerState<PurchaseInvoiceFormScreen> createState() => _PurchaseInvoiceFormScreenState();
}

class _PurchaseInvoiceFormScreenState extends ConsumerState<PurchaseInvoiceFormScreen> {
  final _supplierController = TextEditingController();
  final _numberController = TextEditingController();
  final _notesController = TextEditingController();
  late DateTime _invoiceDate = DateFormatter.caracasDay(DateTime.now());
  Currency _currency = Currency.usd;
  final List<_DraftLine> _lines = [];
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _supplierController.dispose();
    _numberController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateFormatter.caracasDay(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _invoiceDate.isAfter(today) ? today : _invoiceDate,
      firstDate: DateTime(2020),
      lastDate: today,
    );
    if (picked != null) {
      setState(() => _invoiceDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _addProduct() async {
    final catalog = ref.read(inventoryCatalogProvider).value ?? const <StockedProduct>[];
    final addedIds = {for (final line in _lines) line.stocked.product.id};
    final available = [
      for (final item in catalog)
        if (item.product.active && !addedIds.contains(item.product.id)) item,
    ];
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(Strings.invoiceAllProductsAdded)),
      );
      return;
    }

    final selected = await showModalBottomSheet<StockedProduct>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _ProductPickerSheet(products: available),
    );
    if (selected != null && mounted) {
      setState(() {
        _errorMessage = null;
        _lines.add(_DraftLine(selected));
      });
    }
  }

  Future<void> _submit(Decimal? activeRate) async {
    if (_isSubmitting) return;
    if (_lines.isEmpty) {
      setState(() => _errorMessage = Strings.invoiceNeedsProducts);
      return;
    }
    if (_currency == Currency.ves && (activeRate == null || activeRate <= Decimal.zero)) {
      setState(() => _errorMessage = Strings.invoiceNoRateWarning);
      return;
    }
    if (_lines.any((line) => !line.isValid)) {
      setState(() => _errorMessage = Strings.invoiceInvalidLines);
      return;
    }

    final branch = ref.read(activeBranchProvider);
    if (branch == null) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final saved = await ref
          .read(purchaseInvoiceHistoryProvider.notifier)
          .create(
            PurchaseInvoiceDraft(
              branchCode: branch.code,
              currency: _currency,
              invoiceDate: _invoiceDate,
              supplierName: _supplierController.text.trim(),
              invoiceNumber: _numberController.text.trim(),
              notes: _notesController.text.trim(),
              items: [
                for (final line in _lines)
                  PurchaseInvoiceItemDraft(
                    productId: line.stocked.product.id,
                    quantity: quantizeQuantity(line.quantity!),
                    unitCost: quantizeRate(line.unitCost!),
                    updateCost: line.updateCost,
                    newSalePriceUsd: line.newSalePriceUsd == null
                        ? null
                        : quantizeMoney(line.newSalePriceUsd!),
                  ),
              ],
            ),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(Strings.invoiceSaved)),
      );
      context.pushReplacement(RouteNames.purchaseInvoiceDetail, extra: saved);
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = failure.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bcv = ref.watch(bcvRateProvider);
    final activeRate = ref.watch(activeRateProvider).value;
    // Para costos en bolívares siempre manda la tasa BCV del día.
    final vesRate = bcv.value?.rate ?? activeRate;
    final usesBcvRate = bcv.value?.rate != null;
    // Asegura tener cargado el catálogo al pulsar "Agregar producto".
    ref.watch(inventoryCatalogProvider);

    var totalUsd = Decimal.zero;
    var totalVes = Decimal.zero;
    var upCount = 0;
    var downCount = 0;
    for (final line in _lines) {
      totalUsd += line.subtotalUsd(_currency, vesRate) ?? Decimal.zero;
      totalVes += line.subtotalVes(_currency) ?? Decimal.zero;
      final costUsd = line.resolvedCostUsd(_currency, vesRate);
      if (costUsd != null) {
        final trend = compareCosts(
          previousCost: line.stocked.product.costPriceUsd,
          newCost: costUsd,
        ).trend;
        if (trend == CostTrend.up) upCount++;
        if (trend == CostTrend.down) downCount++;
      }
    }

    final missingRate = _currency == Currency.ves && vesRate == null && !bcv.isLoading;
    final errorMessage = _errorMessage;

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.addInvoice)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _supplierController,
                          enabled: !_isSubmitting,
                          maxLength: 150,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: Strings.supplierLabel,
                            hintText: Strings.supplierHint,
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _numberController,
                          enabled: !_isSubmitting,
                          maxLength: 60,
                          decoration: const InputDecoration(
                            labelText: Strings.invoiceNumberLabel,
                            hintText: Strings.invoiceNumberHint,
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        OutlinedButton.icon(
                          onPressed: _isSubmitting ? null : _pickDate,
                          icon: const Icon(Icons.calendar_today_rounded, size: 18),
                          label: Text(
                            '${Strings.invoiceDateLabel}: '
                            '${DateFormatter.calendarDate(_invoiceDate)}',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(Strings.invoiceCurrencyLabel, style: AppTypography.bodySmall),
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<Currency>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(value: Currency.usd, label: Text('USD (\$)')),
                              ButtonSegment(value: Currency.ves, label: Text('VES (Bs)')),
                            ],
                            selected: {_currency},
                            onSelectionChanged: _isSubmitting
                                ? null
                                : (selection) => setState(() => _currency = selection.first),
                          ),
                        ),
                        if (_currency == Currency.ves) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            bcv.isLoading && vesRate == null
                                ? Strings.loading
                                : vesRate == null
                                ? Strings.invoiceNoRateWarning
                                : usesBcvRate
                                ? Strings.bcvRateToday(MoneyFormatter.rate(vesRate))
                                : Strings.rateUsed(MoneyFormatter.rate(vesRate)),
                            style: AppTypography.bodySmall.copyWith(
                              color: (vesRate == null && !bcv.isLoading)
                                  ? AppColors.error
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _notesController,
                          enabled: !_isSubmitting,
                          maxLength: 255,
                          decoration: const InputDecoration(
                            labelText: Strings.invoiceNotesLabel,
                            hintText: Strings.invoiceNotesHint,
                            counterText: '',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: Text(Strings.invoiceProductsTitle, style: AppTypography.title),
                      ),
                      TextButton.icon(
                        onPressed: _isSubmitting ? null : _addProduct,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text(Strings.addProductToInvoice),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (_lines.isEmpty)
                    SectionCard(
                      child: Text(Strings.invoiceNoProductsYet, style: AppTypography.bodySmall),
                    )
                  else
                    for (final (index, line) in _lines.indexed) ...[
                      _InvoiceLineCard(
                        key: ValueKey(line.stocked.product.id),
                        line: line,
                        currency: _currency,
                        activeRate: vesRate,
                        enabled: !_isSubmitting,
                        onChanged: () => setState(() => _errorMessage = null),
                        onRemove: () => setState(() => _lines.removeAt(index)),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  if (errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    FormErrorBanner(errorMessage),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(Strings.invoiceTotal, style: AppTypography.bodySmall),
                            Text(
                              Strings.costChangeSummary(upCount, downCount),
                              style: AppTypography.label.copyWith(
                                color: upCount > 0 ? AppColors.error : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(MoneyFormatter.usd(totalUsd), style: AppTypography.amount(22)),
                          if (_currency == Currency.ves)
                            Text(
                              MoneyFormatter.ves(totalVes),
                              style: AppTypography.amountSecondary(13),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: Strings.saveInvoice,
                    icon: Icons.check_rounded,
                    isLoading: _isSubmitting,
                    onPressed: missingRate ? null : () => _submit(vesRate),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceLineCard extends StatelessWidget {
  const _InvoiceLineCard({
    required this.line,
    required this.currency,
    required this.activeRate,
    required this.enabled,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final _DraftLine line;
  final Currency currency;
  final Decimal? activeRate;
  final bool enabled;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final product = line.stocked.product;
    final unitShort = Strings.unitShort(product.unit);
    final newCostUsd = line.resolvedCostUsd(currency, activeRate);
    final saleCandidate = line.newSalePriceUsd ?? product.salePriceUsd;
    final margin = (newCostUsd != null && saleCandidate > Decimal.zero)
        ? divide((saleCandidate - newCostUsd) * Decimal.fromInt(100), saleCandidate).round(scale: 1)
        : null;

    return SectionCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: AppTypography.subtitle),
                    Text(
                      () {
                        final stockLabel = Strings.currentStockOf(
                          Strings.stockOf(
                            MoneyFormatter.quantity(line.stocked.currentStock),
                            unitShort,
                          ),
                        );
                        final costUsdLabel = MoneyFormatter.usd(product.costPriceUsd);
                        final costLabel = (currency == Currency.ves && activeRate != null)
                            ? '$costUsdLabel (${MoneyFormatter.ves(quantizeMoney(product.costPriceUsd * activeRate!))})'
                            : costUsdLabel;
                        return '$stockLabel · ${Strings.currentCostOf(costLabel)}';
                      }(),
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: Strings.removeLine,
                onPressed: enabled ? onRemove : null,
                icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DecimalInputField(
                  label: Strings.quantity,
                  suffixText: unitShort,
                  maxDecimals: product.unit.allowsDecimals ? quantityScale : 0,
                  enabled: enabled,
                  textInputAction: TextInputAction.next,
                  onChanged: (value) {
                    line.quantity = value;
                    onChanged();
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: DecimalInputField(
                  label: Strings.unitCostInCurrency(currency),
                  prefixText: currency == Currency.usd ? r'$ ' : 'Bs ',
                  maxDecimals: currency == Currency.usd ? moneyScale : rateScale,
                  enabled: enabled,
                  textInputAction: TextInputAction.next,
                  onChanged: (value) {
                    line.unitCost = value;
                    onChanged();
                  },
                ),
              ),
            ],
          ),
          if (currency == Currency.ves && newCostUsd != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              Strings.equivalentCostUsd(MoneyFormatter.usd(newCostUsd), unitShort),
              style: AppTypography.bodySmall,
            ),
          ],
          if (newCostUsd != null) ...[
            const SizedBox(height: AppSpacing.sm),
            CostTrendBadge(
              previousCostUsd: product.costPriceUsd,
              newCostUsd: newCostUsd,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(Strings.updateCostToggle, style: AppTypography.body),
              value: line.updateCost,
              onChanged: enabled
                  ? (value) {
                      line.updateCost = value;
                      onChanged();
                    }
                  : null,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          DecimalInputField(
            label: Strings.newSalePriceOptional,
            prefixText: r'$ ',
            hint: Strings.currentSalePriceOf(MoneyFormatter.usd(product.salePriceUsd)),
            enabled: enabled,
            textInputAction: TextInputAction.done,
            onChanged: (value) {
              line.newSalePriceUsd = value;
              onChanged();
            },
          ),
          if (margin != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              Strings.invoiceMarginPreview(
                '${margin.toStringAsFixed(1).replaceAll('.', ',')}%',
              ),
              style: AppTypography.bodySmall.copyWith(
                color: margin < Decimal.zero ? AppColors.error : AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductPickerSheet extends StatefulWidget {
  const _ProductPickerSheet({required this.products});

  final List<StockedProduct> products;

  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final lower = _query.toLowerCase();
    final filtered = [
      for (final item in widget.products)
        if (item.product.name.toLowerCase().contains(lower)) item,
    ];
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(Strings.pickProductTitle, style: AppTypography.title),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: SearchField(
                hint: Strings.searchProducts,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  final product = item.product;
                  return ListTile(
                    title: Text(product.name, style: AppTypography.subtitle),
                    subtitle: Text(
                      '${Strings.currentStockOf(Strings.stockOf(MoneyFormatter.quantity(item.currentStock), Strings.unitShort(product.unit)))} · '
                      '${Strings.currentCostOf(MoneyFormatter.usd(product.costPriceUsd))}',
                      style: AppTypography.bodySmall,
                    ),
                    trailing: const Icon(Icons.add_circle_outline_rounded),
                    onTap: () => Navigator.of(context).pop(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
