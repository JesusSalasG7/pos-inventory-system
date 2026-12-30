import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/errors/failure.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/network/api_exception.dart';
import 'package:pos_app/core/network/server_reachability_provider.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/features/cash_session/presentation/providers/current_session_provider.dart';
import 'package:pos_app/features/credits/presentation/providers/credits_providers.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/active_rate_provider.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/pricing_settings_provider.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/rate_change_notice_provider.dart';
import 'package:pos_app/features/home/presentation/providers/dashboard_providers.dart';
import 'package:pos_app/features/inventory/presentation/providers/catalog_providers.dart';
import 'package:pos_app/features/pos/domain/checkout_math.dart';
import 'package:pos_app/features/pos/domain/sale_receipt.dart';
import 'package:pos_app/features/pos/presentation/providers/cart_controller.dart';
import 'package:pos_app/features/sales/data/datasources/sales_remote_datasource.dart';
import 'package:pos_app/features/sales/data/repositories/sales_repository_impl.dart';
import 'package:pos_app/features/sales/domain/entities/sale.dart';
import 'package:pos_app/features/sales/presentation/providers/sales_history_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'checkout_controller.g.dart';

/// Venta pendiente guardada en caché local para reintentar al volver la red.
@immutable
class PendingSaleEntry {
  const PendingSaleEntry({
    required this.clientRequestId,
    required this.branchCode,
    required this.body,
    required this.createdAt,
    required this.itemCount,
    required this.totalUsd,
    this.lastError,
  });

  final String clientRequestId;
  final String branchCode;
  final Map<String, dynamic> body;
  final DateTime createdAt;
  final int itemCount;
  final String totalUsd;
  final String? lastError;

  PendingSaleEntry copyWith({String? Function()? lastError}) => PendingSaleEntry(
    clientRequestId: clientRequestId,
    branchCode: branchCode,
    body: body,
    createdAt: createdAt,
    itemCount: itemCount,
    totalUsd: totalUsd,
    lastError: lastError == null ? this.lastError : lastError(),
  );

  Map<String, dynamic> toJson() => {
    'client_request_id': clientRequestId,
    'branch_code': branchCode,
    'body': body,
    'created_at': createdAt.toUtc().toIso8601String(),
    'item_count': itemCount,
    'total_usd': totalUsd,
    if (lastError != null) 'last_error': lastError,
  };

  static PendingSaleEntry? tryFromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    try {
      final body = raw['body'];
      final createdAt = DateTime.tryParse(raw['created_at'] as String? ?? '');
      if (body is! Map<String, dynamic> || createdAt == null) return null;
      return PendingSaleEntry(
        clientRequestId: raw['client_request_id'] as String,
        branchCode: raw['branch_code'] as String,
        body: body,
        createdAt: createdAt.toUtc(),
        itemCount: raw['item_count'] as int? ?? 0,
        totalUsd: raw['total_usd'] as String? ?? '0.00',
        lastError: raw['last_error'] as String?,
      );
    } on Object {
      return null;
    }
  }
}

/// Cola local mínima de ventas sin conexión con idempotencia básica del lado
/// cliente y reintento automático cuando vuelve la red.
///
/// Nota: los `timeout` NO se reintentan solos para evitar ventas duplicadas
/// mientras el backend no persista `Idempotency-Key`.
final pendingSalesQueueProvider = NotifierProvider<PendingSalesQueue, List<PendingSaleEntry>>(
  PendingSalesQueue.new,
);

class PendingSalesQueue extends Notifier<List<PendingSaleEntry>> {
  static const String _storageKey = 'pending_offline_sales';
  static final Random _random = Random();

  bool _loaded = false;
  bool _flushing = false;

  @override
  List<PendingSaleEntry> build() {
    ref.listen(serverOfflineProvider, (previous, next) {
      if (previous == true && !next) unawaited(flush());
    });
    unawaited(Future.microtask(_load));
    return const [];
  }

  static String generateRequestId() {
    final micros = DateTime.now().toUtc().microsecondsSinceEpoch.toRadixString(16);
    final rand = _random.nextInt(0x100000000).toRadixString(16).padLeft(8, '0');
    return 'sale-$micros-$rand';
  }

  Future<void> _load() async {
    if (_loaded) return;
    _loaded = true;
    final raw = await ref.read(rateNoticeStorageProvider).readCachedJson(_storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      state = [for (final item in decoded) ?PendingSaleEntry.tryFromJson(item)];
    } on Object {
      // Si el caché local quedó corrupto no bloqueamos el arranque.
    }
  }

  Future<void> _persist(List<PendingSaleEntry> entries) async {
    state = entries;
    final storage = ref.read(rateNoticeStorageProvider);
    if (entries.isEmpty) {
      await storage.deleteCachedJson(_storageKey);
    } else {
      await storage.saveCachedJson(
        _storageKey,
        jsonEncode([for (final entry in entries) entry.toJson()]),
      );
    }
  }

  /// Guarda una venta en cola evitando duplicar la misma `clientRequestId`.
  Future<void> enqueue({
    required NewSale sale,
    required String clientRequestId,
    required int itemCount,
    required Decimal totalUsd,
  }) async {
    await _load();
    if (state.any((entry) => entry.clientRequestId == clientRequestId)) return;
    final entry = PendingSaleEntry(
      clientRequestId: clientRequestId,
      branchCode: sale.branchCode,
      body: SalesRemoteDataSource.saleBody(sale),
      createdAt: DateTime.now().toUtc(),
      itemCount: itemCount,
      totalUsd: totalUsd.toString(),
    );
    await _persist([...state, entry]);
  }

  /// Reintenta en orden las ventas pendientes sin error definitivo.
  /// Devuelve cuántas ventas se enviaron con éxito.
  Future<int> flush() async {
    await _load();
    if (_flushing || state.isEmpty) return 0;
    final repo = ref.read(salesRepositoryProvider);
    if (repo is! SalesRepositoryImpl) return 0;
    final activeBranch = ref.read(activeBranchProvider)?.code;
    if (activeBranch == null) return 0;

    _flushing = true;
    var sentCount = 0;
    try {
      final remaining = <PendingSaleEntry>[];
      var stopNetwork = false;
      for (final entry in state) {
        if (stopNetwork || entry.branchCode != activeBranch || entry.lastError != null) {
          remaining.add(entry);
          continue;
        }
        try {
          final sale = await repo.sendQueuedSale(entry.body, idempotencyKey: entry.clientRequestId);
          sentCount++;
          ref
            ..invalidate(sellableCatalogProvider)
            ..invalidate(todaySalesSummaryProvider)
            ..invalidate(salesHistoryProvider)
            ..invalidate(daySalesSummaryProvider)
            ..invalidate(lowStockCountProvider)
            ..invalidate(sessionSummaryProvider(sale.cashSessionId))
            ..invalidate(sessionSalesReportProvider(sale.cashSessionId));
          if (sale.customerId != null) debtsChanged(ref, customerId: sale.customerId);
        } on Failure catch (failure) {
          if (failure.type == ApiErrorType.noConnection) {
            remaining.add(entry);
            stopNetwork = true;
          } else if (failure.type == ApiErrorType.timeout) {
            remaining.add(entry.copyWith(lastError: () => Strings.saleTimeoutCheckHistory));
            stopNetwork = true;
          } else {
            // Error de negocio (4xx): conservar con el motivo para revisión manual.
            remaining.add(entry.copyWith(lastError: () => failure.message));
          }
        }
      }
      await _persist(remaining);
    } finally {
      _flushing = false;
    }
    return sentCount;
  }
}

@immutable
class CheckoutState {
  const CheckoutState({this.lines = const [], this.isSubmitting = false});

  final List<PaymentLine> lines;

  /// `true` mientras se envía la venta: bloquea el doble envío.
  final bool isSubmitting;

  CheckoutState copyWith({List<PaymentLine>? lines, bool? isSubmitting}) =>
      CheckoutState(lines: lines ?? this.lines, isSubmitting: isSubmitting ?? this.isSubmitting);
}

/// Líneas de pago del cobro y envío de la venta.
@riverpod
class CheckoutController extends _$CheckoutController {
  int _nextId = 1;

  @override
  CheckoutState build() => const CheckoutState();

  /// Cuadre de los pagos con el total del carrito y la tasa activa; `null`
  /// si todavía no hay tasa.
  CheckoutSummary? summary() {
    final rate = ref.read(activeRateProvider).value;
    if (rate == null) return null;
    final cart = ref.read(cartControllerProvider);
    return CheckoutMath.compute(
      totalUsd: cart.totalUsd,
      totalVes: cart.totalVes(rate, roundUp: ref.read(roundVesUpProvider)),
      rate: rate,
      lines: state.lines,
    );
  }

  /// Hay una línea a crédito: la venta necesita un cliente.
  bool get hasCredit => state.lines.any((line) => line.method == PaymentMethod.credit);

  /// Agrega una línea del método indicado, prellenada con lo que falta por cobrar.
  /// Solo se admite una línea a crédito.
  void addLine(PaymentMethod method) {
    if (method == PaymentMethod.credit && hasCredit) return;
    final rate = ref.read(activeRateProvider).value;
    final cart = ref.read(cartControllerProvider);
    final prefill = rate == null
        ? null
        : CheckoutMath.prefillFor(
            method: method,
            totalUsd: cart.totalUsd,
            totalVes: cart.totalVes(rate, roundUp: ref.read(roundVesUpProvider)),
            rate: rate,
            lines: state.lines,
          );
    state = state.copyWith(
      lines: [
        ...state.lines,
        PaymentLine(id: _nextId++, method: method, amount: prefill),
      ],
    );
  }

  void updateAmount(int lineId, Decimal? amount) {
    _update(lineId, (line) => line.copyWith(amount: () => amount));
  }

  void updateReference(int lineId, String reference) {
    _update(lineId, (line) => line.copyWith(reference: reference));
  }

  void removeLine(int lineId) {
    state = state.copyWith(
      lines: [
        for (final line in state.lines)
          if (line.id != lineId) line,
      ],
    );
  }

  /// Registra la venta. Devuelve el comprobante con los datos del backend.
  ///
  /// Lanza `Failure` si el backend la rechaza. Antes de relanzar deja el
  /// carrito coherente: marca el stock disponible ante `insufficient_stock` y
  /// quita los productos de `inactive_product`.
  Future<SaleReceipt> submit() async {
    final cart = ref.read(cartControllerProvider);
    final branch = ref.read(activeBranchProvider);
    final checkout = summary();
    final isCredit = hasCredit;
    final creditCustomer = cart.creditCustomer;
    if (state.isSubmitting ||
        branch == null ||
        checkout == null ||
        !checkout.canConfirm ||
        (isCredit && creditCustomer == null)) {
      throw StateError('La venta no está lista para enviarse.');
    }

    state = state.copyWith(isSubmitting: true);
    try {
      final sale = await ref
          .read(salesRepositoryProvider)
          .createSale(
            NewSale(
              branchCode: branch.code,
              customerTaxId: cart.customerTaxId,
              customerName: cart.customerName,
              items: [
                for (final item in cart.items)
                  NewSaleItem(productId: item.product.id, quantity: item.quantity),
              ],
              payments: checkout.payments,
              customerId: isCredit ? creditCustomer?.id : null,
              creditDays: isCredit ? cart.creditDays : null,
            ),
          );
      final receipt = SaleReceipt(
        sale: sale,
        branchName: branch.name,
        productNames: {for (final item in cart.items) item.product.id: item.product.name},
      );
      ref.read(cartControllerProvider.notifier).clear();
      // La venta movió stock, caja y totales del día.
      ref
        ..invalidate(sellableCatalogProvider)
        ..invalidate(todaySalesSummaryProvider)
        ..invalidate(salesHistoryProvider)
        ..invalidate(daySalesSummaryProvider)
        ..invalidate(lowStockCountProvider)
        ..invalidate(sessionSummaryProvider(sale.cashSessionId))
        ..invalidate(sessionSalesReportProvider(sale.cashSessionId));
      if (sale.customerId != null) debtsChanged(ref, customerId: sale.customerId);
      state = const CheckoutState();
      return receipt;
    } on Failure catch (failure) {
      _reconcileCart(failure);
      state = state.copyWith(isSubmitting: false);
      rethrow;
    }
  }

  void _reconcileCart(Failure failure) {
    final cartController = ref.read(cartControllerProvider.notifier);
    switch (failure.code) {
      case 'insufficient_stock':
        final items = failure.meta['items'];
        if (items is! List) return;
        cartController.applyAvailableStock({
          for (final item in items.whereType<Map<dynamic, dynamic>>())
            if (item['product_id'] is int && item['available'] != null)
              item['product_id'] as int:
                  Decimal.tryParse(item['available'].toString()) ?? Decimal.zero,
        });
        ref.invalidate(sellableCatalogProvider);
      case 'inactive_product':
        final ids = failure.meta['product_ids'];
        if (ids is! List) return;
        cartController.removeProducts(ids.whereType<int>().toSet());
        ref.invalidate(sellableCatalogProvider);
      case 'no_open_session':
        ref.invalidate(currentSessionProvider);
    }
  }

  void _update(int lineId, PaymentLine Function(PaymentLine line) change) {
    state = state.copyWith(
      lines: [for (final line in state.lines) line.id == lineId ? change(line) : line],
    );
  }

  /// Guarda la venta actual en la cola local sin conexión y vacía el carrito.
  Future<void> queueCurrentSale() async {
    final cart = ref.read(cartControllerProvider);
    final branch = ref.read(activeBranchProvider);
    final checkout = summary();
    final isCredit = hasCredit;
    final creditCustomer = cart.creditCustomer;
    if (branch == null ||
        checkout == null ||
        !checkout.canConfirm ||
        (isCredit && creditCustomer == null)) {
      throw StateError('La venta no está lista para encolarse.');
    }

    final sale = NewSale(
      branchCode: branch.code,
      customerTaxId: cart.customerTaxId,
      customerName: cart.customerName,
      items: [
        for (final item in cart.items)
          NewSaleItem(productId: item.product.id, quantity: item.quantity),
      ],
      payments: checkout.payments,
      customerId: isCredit ? creditCustomer?.id : null,
      creditDays: isCredit ? cart.creditDays : null,
    );
    await ref
        .read(pendingSalesQueueProvider.notifier)
        .enqueue(
          sale: sale,
          clientRequestId: PendingSalesQueue.generateRequestId(),
          itemCount: cart.itemCount,
          totalUsd: cart.totalUsd,
        );
    ref.read(cartControllerProvider.notifier).clear();
    state = const CheckoutState();
  }
}
