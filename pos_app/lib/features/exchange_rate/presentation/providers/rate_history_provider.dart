import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/errors/failure.dart';
import 'package:pos_app/core/network/api_exception.dart';
import 'package:pos_app/core/network/paged_list.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/features/exchange_rate/data/repositories/exchange_rate_repository_impl.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/rate_change_notice_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'rate_history_provider.g.dart';

/// Vigencia del caché local de la tasa oficial del BCV.
const Duration bcvRateCacheTtl = Duration(minutes: 30);

bool _forceBcvRefresh = false;

/// Fuerza una consulta nueva de la tasa del BCV (p. ej. al deslizar para refrescar).
void refreshBcvRate(WidgetRef ref) {
  _forceBcvRefresh = true;
  ref.invalidate(bcvRateProvider);
}

/// Tasa oficial del BCV, compartida entre tiendas como referencia.
@riverpod
Future<BcvRate> bcvRate(Ref ref) async {
  final storage = ref.read(rateNoticeStorageProvider);
  final force = _forceBcvRefresh;
  _forceBcvRefresh = false;

  final cached = await storage.readCachedBcvRate();
  final now = DateTime.now().toUtc();
  if (!force && cached != null && now.difference(cached.fetchedAt) < bcvRateCacheTtl) {
    ref.keepAlive();
    return cached.rate;
  }

  try {
    final fetched = await ref.watch(exchangeRateRepositoryProvider).fetchBcvRate();
    await storage.saveCachedBcvRate(fetched, fetchedAt: DateTime.now().toUtc());
    ref.keepAlive();
    return fetched;
  } on Failure catch (failure) {
    if ((failure.isOffline || failure.type == ApiErrorType.server) && cached != null) {
      return cached.rate.copyWith(isStale: true);
    }
    rethrow;
  }
}

/// Histórico de tasas de la tienda activa, cargado página a página.
@riverpod
class RateHistory extends _$RateHistory {
  bool _loadingMore = false;

  @override
  Future<PagedList<ExchangeRate>> build() async {
    final branch = ref.watch(activeBranchProvider);
    if (branch == null) return const PagedList(items: [], totalCount: 0, nextPage: null);
    final page = await ref
        .watch(exchangeRateRepositoryProvider)
        .fetchHistory(branchCode: branch.code, page: 1);
    ref.keepAlive();
    return PagedList.first(page);
  }

  Future<void> loadMore() async {
    final current = state.value;
    final nextPage = current?.nextPage;
    final branch = ref.read(activeBranchProvider);
    if (current == null || nextPage == null || branch == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final page = await ref
          .read(exchangeRateRepositoryProvider)
          .fetchHistory(branchCode: branch.code, page: nextPage);
      state = AsyncData(current.append(page));
    } finally {
      _loadingMore = false;
    }
  }
}
