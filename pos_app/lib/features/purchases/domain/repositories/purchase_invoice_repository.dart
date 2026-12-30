import 'package:pos_app/core/network/paginated.dart';
import 'package:pos_app/features/purchases/domain/entities/purchase_invoice.dart';

/// Contrato de facturas de compra y actualización de stock/costos (solo MANAGER).
abstract interface class PurchaseInvoiceRepository {
  /// Página del historial de facturas de la sucursal.
  Future<Paginated<PurchaseInvoice>> fetchInvoices({
    required String branchCode,
    required int page,
  });

  /// Registra una factura de compra, suma el stock al Kardex y actualiza precios.
  Future<PurchaseInvoice> createInvoice(PurchaseInvoiceDraft draft);
}
