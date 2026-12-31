import 'package:decimal/decimal.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/network/paginated.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/exchange_rate.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/pricing_settings.dart';

abstract interface class ExchangeRateRepository {
  /// Tasa activa de la tienda, o `null` si todavía no tiene ninguna.
  Future<ExchangeRate?> fetchActive({required String branchCode});

  /// Histórico de tasas de la tienda, de la más reciente a la más antigua.
  Future<Paginated<ExchangeRate>> fetchHistory({required String branchCode, required int page});

  /// Registra una tasa manual en la tienda, que pasa a ser su activa. Solo MANAGER.
  Future<ExchangeRate> registerRate(Decimal rate, {required String branchCode});

  /// Tasa oficial del BCV (compartida). Lanza `Failure` `bcv_rate_unavailable` si falla.
  Future<BcvRate> fetchBcvRate();

  /// Modo de tasa y redondeo en bolívares vigentes de la tienda.
  Future<PricingSettings> fetchPricingSettings({required String branchCode});

  /// Cambia el modo de tasa o el redondeo en la tienda. Solo MANAGER.
  Future<PricingSettings> updatePricingSettings({
    required String branchCode,
    RateMode? rateMode,
    bool? roundVesUp,
  });

  /// Sincroniza ahora la tasa activa de la tienda con el BCV. Solo MANAGER.
  Future<BcvSyncResult> syncWithBcv({required String branchCode});
}
