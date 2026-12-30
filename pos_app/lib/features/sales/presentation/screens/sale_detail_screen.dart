import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/errors/failure.dart';
import 'package:pos_app/core/formatting/date_formatter.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/core/widgets/confirm_dialog.dart';
import 'package:pos_app/features/inventory/domain/entities/product.dart';
import 'package:pos_app/features/inventory/presentation/providers/inventory_providers.dart';
import 'package:pos_app/features/pos/domain/sale_receipt.dart';
import 'package:pos_app/features/pos/presentation/screens/sale_receipt_screen.dart';
import 'package:pos_app/features/sales/domain/entities/sale.dart';
import 'package:pos_app/features/sales/presentation/providers/sales_history_providers.dart';

/// Detalle de una venta pasada: el mismo comprobante, con su tasa congelada.
/// Si es del día actual, permite eliminarla y reponer el stock vendido.
///
/// La venta solo trae el id de cada producto; el nombre sale del catálogo
/// (también de los productos ya desactivados).
class SaleDetailScreen extends ConsumerStatefulWidget {
  const SaleDetailScreen({required this.sale, super.key});

  final Sale sale;

  @override
  ConsumerState<SaleDetailScreen> createState() => _SaleDetailScreenState();
}

class _SaleDetailScreenState extends ConsumerState<SaleDetailScreen> {
  bool _isDeleting = false;

  bool get _isToday =>
      DateFormatter.caracasDay(widget.sale.createdAt) == DateFormatter.caracasDay(DateTime.now());

  Future<void> _deleteSale() async {
    if (_isDeleting) return;
    final confirmed = await showConfirmDialog(
      context,
      title: Strings.deleteSaleTitle,
      message: Strings.deleteSaleMessage,
      confirmLabel: Strings.deleteSale,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isDeleting = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(deleteSaleActionProvider)(widget.sale);
      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(content: Text(Strings.saleDeleted)));
      Navigator.of(context).pop(true);
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(inventoryCatalogProvider).value ?? const <StockedProduct>[];
    final branch = ref.watch(activeBranchProvider);
    return SaleReceiptScreen(
      isHistory: true,
      isDeleting: _isDeleting,
      onDelete: _isToday ? _deleteSale : null,
      receipt: SaleReceipt(
        sale: widget.sale,
        branchName: branch?.code == widget.sale.branchCode ? branch?.name : null,
        productNames: {for (final item in catalog) item.product.id: item.product.name},
      ),
    );
  }
}
