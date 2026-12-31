import 'package:decimal/decimal.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/errors/failure.dart';
import 'package:pos_app/core/network/api_client.dart';
import 'package:pos_app/core/network/paginated.dart';
import 'package:pos_app/features/exchange_rate/data/datasources/exchange_rate_remote_datasource.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/pricing_settings.dart';
import 'package:pos_app/features/exchange_rate/domain/repositories/exchange_rate_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'exchange_rate_repository_impl.g.dart';

@Riverpod(keepAlive: true)
ExchangeRateRepository exchangeRateRepository(Ref ref) {
  return ExchangeRateRepositoryImpl(ExchangeRateRemoteDataSource(ref.watch(dioProvider)));
}

class ExchangeRateRepositoryImpl implements ExchangeRateRepository {
  const ExchangeRateRepositoryImpl(this._remote);

  /// Código con el que el backend avisa de que todavía no hay tasa.
  static const String notSetCode = 'exchange_rate_not_set';

  final ExchangeRateRemoteDataSource _remote;

  @override
  Future<ExchangeRate?> fetchActive({required String branchCode}) async {
    try {
      return await Failure.guard(
        () async => (await _remote.fetchCurrent(branchCode: branchCode)).toEntity(),
      );
    } on Failure catch (failure) {
      if (failure.code == notSetCode) return null;
      rethrow;
    }
  }

  @override
  Future<Paginated<ExchangeRate>> fetchHistory({required String branchCode, required int page}) {
    return Failure.guard(
      () async => (await _remote.fetchHistory(branchCode: branchCode, page: page)).map(
        (dto) => dto.toEntity(),
      ),
    );
  }

  @override
  Future<ExchangeRate> registerRate(Decimal rate, {required String branchCode}) {
    return Failure.guard(
      () async => (await _remote.register(rate, branchCode: branchCode)).toEntity(),
    );
  }

  @override
  Future<BcvSyncResult> syncWithBcv({required String branchCode}) {
    return Failure.guard(() async {
      final (dto, changed) = await _remote.syncBcv(branchCode: branchCode);
      return BcvSyncResult(rate: dto.toEntity(), changed: changed);
    });
  }

  @override
  Future<PricingSettings> fetchPricingSettings({required String branchCode}) {
    return Failure.guard(
      () async => (await _remote.fetchPricingSettings(branchCode: branchCode)).toEntity(),
    );
  }

  @override
  Future<PricingSettings> updatePricingSettings({
    required String branchCode,
    RateMode? rateMode,
    bool? roundVesUp,
  }) {
    return Failure.guard(() async {
      final dto = await _remote.updatePricingSettings(
        branchCode: branchCode,
        rateMode: rateMode?.apiValue,
        roundVesUp: roundVesUp,
      );
      return dto.toEntity();
    });
  }

  @override
  Future<BcvRate> fetchBcvRate() {
    return Failure.guard(() async => (await _remote.fetchBcv()).toEntity());
  }
}
