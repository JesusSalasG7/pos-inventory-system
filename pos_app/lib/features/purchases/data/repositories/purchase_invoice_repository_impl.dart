import 'package:intl/intl.dart';
import 'package:pos_app/core/currency/money.dart';
import 'package:pos_app/core/errors/failure.dart';
import 'package:pos_app/core/network/api_client.dart';
import 'package:pos_app/core/network/paginated.dart';
import 'package:pos_app/features/purchases/data/datasources/purchase_invoice_remote_datasource.dart';
import 'package:pos_app/features/purchases/domain/entities/purchase_invoice.dart';
import 'package:pos_app/features/purchases/domain/repositories/purchase_invoice_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'purchase_invoice_repository_impl.g.dart';

@Riverpod(keepAlive: true)
PurchaseInvoiceRepository purchaseInvoiceRepository(Ref ref) {
  return PurchaseInvoiceRepositoryImpl(PurchaseInvoiceRemoteDataSource(ref.watch(dioProvider)));
}

class PurchaseInvoiceRepositoryImpl implements PurchaseInvoiceRepository {
  const PurchaseInvoiceRepositoryImpl(this._remote);

  final PurchaseInvoiceRemoteDataSource _remote;

  static final DateFormat _day = DateFormat('yyyy-MM-dd');

  @override
  Future<Paginated<PurchaseInvoice>> fetchInvoices({
    required String branchCode,
    required int page,
  }) {
    return Failure.guard(() async {
      final dtos = await _remote.fetchInvoices(branchCode: branchCode, page: page);
      return dtos.map((dto) => dto.toEntity());
    });
  }

  @override
  Future<PurchaseInvoice> createInvoice(PurchaseInvoiceDraft draft) {
    return Failure.guard(() async {
      final dto = await _remote.createInvoice({
        'branch': draft.branchCode,
        'supplier_name': draft.supplierName.trim(),
        'invoice_number': draft.invoiceNumber.trim(),
        'invoice_date': _day.format(draft.invoiceDate),
        'currency': draft.currency.apiValue,
        'notes': draft.notes.trim(),
        'items': [
          for (final item in draft.items)
            {
              'product_id': item.productId,
              'quantity': quantityToApi(item.quantity),
              'unit_cost': rateToApi(item.unitCost),
              'update_cost': item.updateCost,
              if (item.newSalePriceUsd != null)
                'new_sale_price_usd': moneyToApi(item.newSalePriceUsd!),
            },
        ],
      });
      return dto.toEntity();
    });
  }
}
