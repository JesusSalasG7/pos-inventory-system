import 'package:decimal/decimal.dart';
import 'package:pos_app/core/currency/money.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/rate_change_notice_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'calculator_providers.g.dart';

/// Clave local donde se recuerda la última tasa propia de la calculadora.
/// Nunca modifica la tasa activa del backend ni los precios de la tienda.
const String _customRateStorageKey = 'calculator_custom_rate';

@riverpod
class CalculatorCustomRate extends _$CalculatorCustomRate {
  @override
  Future<Decimal?> build() async {
    final raw = await ref.read(rateNoticeStorageProvider).readCachedJson(_customRateStorageKey);
    if (raw == null || raw.trim().isEmpty) return null;
    final parsed = Decimal.tryParse(raw.trim());
    if (parsed == null || parsed <= Decimal.zero) return null;
    return quantizeRate(parsed);
  }

  /// Guarda la tasa propia en el dispositivo o la borra si es nula o no positiva.
  Future<void> save(Decimal? rate) async {
    final storage = ref.read(rateNoticeStorageProvider);
    if (rate == null || rate <= Decimal.zero) {
      await storage.deleteCachedJson(_customRateStorageKey);
      state = const AsyncData(null);
      return;
    }
    final quantized = quantizeRate(rate);
    await storage.saveCachedJson(_customRateStorageKey, rateToApi(quantized));
    state = AsyncData(quantized);
  }
}
