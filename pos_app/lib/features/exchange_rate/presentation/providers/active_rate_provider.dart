import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/errors/failure.dart';
import 'package:pos_app/core/network/api_exception.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/features/auth/presentation/providers/session_controller.dart';
import 'package:pos_app/features/exchange_rate/data/repositories/exchange_rate_repository_impl.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/rate_change_notice_provider.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/rate_history_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'active_rate_provider.g.dart';

/// Tasa activa de la tienda actual con su origen y día; `null` si aún no tiene.
///
/// Reutiliza el caché local por tienda dentro de [cacheTtl] para evitar
/// consultas repetidas. Si falla la red, devuelve la última guardada marcada
/// con `isStale: true`.
@Riverpod(keepAlive: true)
class ActiveExchangeRate extends _$ActiveExchangeRate {
  /// Vigencia del caché local de la tasa activa antes de volver a consultarla.
  static const Duration cacheTtl = Duration(minutes: 10);

  String? _loadedBranch;
  DateTime? _lastFetchedAt;
  bool _forceRefresh = false;

  bool _isFresh(DateTime? fetchedAt) =>
      fetchedAt != null && DateTime.now().toUtc().difference(fetchedAt.toUtc()) < cacheTtl;

  @override
  Future<ExchangeRate?> build() async {
    final status = ref.watch(sessionControllerProvider.select((session) => session.status));
    final branch = ref.watch(activeBranchProvider);
    if (status != SessionStatus.ready || branch == null) {
      _loadedBranch = null;
      _lastFetchedAt = null;
      _forceRefresh = false;
      return null;
    }

    final branchCode = branch.code;
    final switchedBranch = _loadedBranch != branchCode;
    if (switchedBranch) {
      _loadedBranch = branchCode;
      _lastFetchedAt = null;
    }

    final storage = ref.read(rateNoticeStorageProvider);
    final force = _forceRefresh;
    _forceRefresh = false;

    final memoryRate = switchedBranch ? null : state.value;
    if (!force && memoryRate != null && !memoryRate.isStale && _isFresh(_lastFetchedAt)) {
      return memoryRate;
    }

    final cached = await storage.readCachedActiveRate(branchCode: branchCode);
    if (!force && cached != null && _isFresh(cached.fetchedAt)) {
      _lastFetchedAt = cached.fetchedAt;
      return cached.rate;
    }

    try {
      final fetched = await ref
          .watch(exchangeRateRepositoryProvider)
          .fetchActive(branchCode: branchCode);
      if (fetched != null) {
        final now = DateTime.now().toUtc();
        _lastFetchedAt = now;
        await storage.saveCachedActiveRate(fetched, branchCode: branchCode, fetchedAt: now);
      }
      return fetched;
    } on Failure catch (failure) {
      if (failure.isOffline || failure.type == ApiErrorType.server) {
        final fallback = memoryRate ?? cached?.rate;
        if (fallback != null) return fallback.copyWith(isStale: true);
      }
      rethrow;
    }
  }

  /// Vuelve a consultar la tasa al backend aunque el caché siga vigente.
  Future<void> refresh() async {
    _forceRefresh = true;
    ref.invalidateSelf();
    await future;
  }

  /// Consulta al backend solo si el caché venció, no existe o está desactualizado.
  Future<void> refreshIfStale() async {
    final current = state.value;
    if (current != null && !current.isStale && _isFresh(_lastFetchedAt)) return;
    await refresh();
  }

  /// Registra una tasa manual en la tienda activa (solo MANAGER). Lanza `Failure`.
  Future<void> register(Decimal rate) async {
    final branch = ref.read(activeBranchProvider)!;
    final created = await ref
        .read(exchangeRateRepositoryProvider)
        .registerRate(rate, branchCode: branch.code);
    final now = DateTime.now().toUtc();
    _loadedBranch = branch.code;
    _lastFetchedAt = now;
    await ref
        .read(rateNoticeStorageProvider)
        .saveCachedActiveRate(created, branchCode: branch.code, fetchedAt: now);
    state = AsyncData(created);
    ref.invalidate(rateHistoryProvider);
  }

  /// Pide al backend que sincronice la tienda activa con el BCV (solo MANAGER).
  Future<bool> syncWithBcv() async {
    final branch = ref.read(activeBranchProvider)!;
    final result = await ref
        .read(exchangeRateRepositoryProvider)
        .syncWithBcv(branchCode: branch.code);
    final now = DateTime.now().toUtc();
    _loadedBranch = branch.code;
    _lastFetchedAt = now;
    await ref
        .read(rateNoticeStorageProvider)
        .saveCachedActiveRate(result.rate, branchCode: branch.code, fetchedAt: now);
    state = AsyncData(result.rate);
    if (result.changed) ref.invalidate(rateHistoryProvider);
    ref.invalidate(bcvRateProvider);
    return result.changed;
  }
}

/// Valor de la tasa activa de la tienda actual (VES por 1 USD); `null` si no hay.
@Riverpod(keepAlive: true)
class ActiveRate extends _$ActiveRate {
  @override
  Future<Decimal?> build() async {
    final active = await ref.watch(activeExchangeRateProvider.future);
    return active?.rate;
  }

  Future<void> refresh() => ref.read(activeExchangeRateProvider.notifier).refresh();
}
