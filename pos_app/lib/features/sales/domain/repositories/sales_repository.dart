import 'package:pos_app/core/network/paginated.dart';
import 'package:pos_app/features/sales/domain/entities/sale.dart';
import 'package:pos_app/features/sales/domain/entities/sales_summary.dart';

/// Contrato de ventas: registro, historial y totales.
abstract interface class SalesRepository {
  /// Número de ventas y totales de la sucursal en el periodo indicado.
  Future<SalesSummary> fetchSummary({
    required String branchCode,
    DateTime? dateFrom,
    DateTime? dateTo,
  });

  /// Página de ventas de la sucursal en el periodo indicado (extremos
  /// incluidos), de la más reciente a la más antigua.
  Future<Paginated<Sale>> fetchSales({
    required String branchCode,
    required int page,
    DateTime? dateFrom,
    DateTime? dateTo,
  });

  /// Registra una venta. Devuelve la venta con los totales y la tasa del backend.
  ///
  /// Lanza `Failure` con el `code` del backend: `no_open_session`,
  /// `insufficient_stock`, `payment_mismatch`, `inactive_product`…
  Future<Sale> createSale(NewSale sale);

  /// Anula una venta del día actual y repone sus productos en el inventario.
  ///
  /// Lanza `Failure` con `sale_not_from_today`, `session_already_closed`,
  /// `sale_credit_has_payments`, `sale_already_cancelled` o `not_session_owner`.
  Future<void> deleteSale(int saleId);
}
