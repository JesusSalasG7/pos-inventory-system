import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/core/storage/rate_notice_storage.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/active_rate_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'rate_change_notice_provider.g.dart';

@Riverpod(keepAlive: true)
RateNoticeStorage rateNoticeStorage(Ref ref) => SecureRateNoticeStorage();

/// Aviso pendiente de que la tasa activa de la tienda cambió desde la última vez.
@immutable
class RateChangeNotice {
  const RateChangeNotice({required this.current, this.previousRate});

  final ExchangeRate current;

  /// Valor de la tasa que estaba activa la última vez en esta tienda, si se conoce.
  final Decimal? previousRate;
}

/// Detecta los cambios de tasa de la tienda activa comparando contra la última
/// vista en el dispositivo para esa misma tienda.
@Riverpod(keepAlive: true)
class RateChangeNoticeController extends _$RateChangeNoticeController {
  @override
  RateChangeNotice? build() {
    final branch = ref.watch(activeBranchProvider);
    if (branch == null) return null;
    final branchCode = branch.code;
    ref.listen(activeExchangeRateProvider, (_, next) {
      final rate = next.value;
      if (rate != null && !rate.isStale) _check(branchCode, rate);
    }, fireImmediately: true);
    return null;
  }

  Future<void> _check(String branchCode, ExchangeRate rate) async {
    final storage = ref.read(rateNoticeStorageProvider);
    final seen = await storage.read(branchCode: branchCode);
    if (ref.read(activeBranchProvider)?.code != branchCode) return;
    if (seen == null) {
      await storage.save(branchCode: branchCode, id: rate.id, rate: rate.rate.toString());
      return;
    }
    if (seen.id == rate.id || state?.current.id == rate.id) return;
    state = RateChangeNotice(current: rate, previousRate: Decimal.tryParse(seen.rate));
  }

  /// El usuario vio el aviso: la tasa actual pasa a ser la última vista de la tienda.
  Future<void> acknowledge() async {
    final notice = state;
    final branch = ref.read(activeBranchProvider);
    if (notice == null || branch == null) return;
    state = null;
    await ref
        .read(rateNoticeStorageProvider)
        .save(branchCode: branch.code, id: notice.current.id, rate: notice.current.rate.toString());
  }
}
