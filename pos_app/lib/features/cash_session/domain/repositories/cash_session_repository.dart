import 'package:decimal/decimal.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/network/paginated.dart';
import 'package:pos_app/features/cash_session/domain/entities/cash_session.dart';
import 'package:pos_app/features/cash_session/domain/entities/session_sales_report.dart';

abstract interface class CashSessionRepository {
  /// Caja abierta del usuario en la tienda indicada, o `null` si no tiene ninguna.
  Future<CashSession?> fetchCurrent({required String branchCode});

  /// Abre una caja en la sucursal indicada con el fondo inicial en USD.
  Future<CashSession> open({required String branchCode, required Decimal openingFloat});

  /// Cajas de la sucursal, de la más reciente a la más antigua.
  Future<Paginated<CashSession>> fetchSessions({required String branchCode, required int page});

  /// Todos los egresos de la caja.
  Future<List<CashExpense>> fetchExpenses(int sessionId);

  Future<CashExpense> registerExpense({
    required int sessionId,
    required String reason,
    required Decimal amount,
    required Currency currency,
  });

  Future<CashCountSummary> fetchSummary(int sessionId);

  /// Resumen de lo vendido en la caja, abierta o cerrada: totales, cobros por
  /// forma de pago, inversión y ganancia.
  Future<SessionSalesReport> fetchSalesReport(int sessionId);

  /// Cierra la caja con los montos contados. Devuelve la caja con la
  /// diferencia definitiva calculada por el backend.
  Future<CashSession> close({
    required int sessionId,
    required Decimal countedAmountUsd,
    required Decimal countedAmountVes,
  });
}
