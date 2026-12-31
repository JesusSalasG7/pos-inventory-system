import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos_app/core/domain/enums.dart';
import 'package:pos_app/core/session/active_branch_provider.dart';
import 'package:pos_app/features/auth/presentation/providers/session_controller.dart';
import 'package:pos_app/features/exchange_rate/data/repositories/exchange_rate_repository_impl.dart';
import 'package:pos_app/features/exchange_rate/domain/entities/pricing_settings.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/active_rate_provider.dart';
import 'package:pos_app/features/exchange_rate/presentation/providers/rate_history_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pricing_settings_provider.g.dart';

/// Configuración de precios de la tienda activa: modo de tasa y redondeo en Bs.
/// La cambia un MANAGER; se relee al iniciar sesión o cambiar de tienda.
@Riverpod(keepAlive: true)
class PricingSettingsController extends _$PricingSettingsController {
  @override
  Future<PricingSettings> build() async {
    final status = ref.watch(sessionControllerProvider.select((session) => session.status));
    final branch = ref.watch(activeBranchProvider);
    if (status != SessionStatus.ready || branch == null) return const PricingSettings();
    return ref.watch(exchangeRateRepositoryProvider).fetchPricingSettings(branchCode: branch.code);
  }

  /// Elige con qué tasa vende la tienda activa. Lanza `Failure`.
  Future<void> setRateMode(RateMode mode) async {
    final branch = ref.read(activeBranchProvider)!;
    final saved = await ref
        .read(exchangeRateRepositoryProvider)
        .updatePricingSettings(branchCode: branch.code, rateMode: mode);
    state = AsyncData(saved);
    ref.invalidate(rateHistoryProvider);
    await ref.read(activeExchangeRateProvider.notifier).refresh();
  }

  /// Activa o desactiva el redondeo de los bolívares en la tienda activa. Lanza `Failure`.
  Future<void> setRoundVesUp({required bool enabled}) async {
    final branch = ref.read(activeBranchProvider)!;
    final saved = await ref
        .read(exchangeRateRepositoryProvider)
        .updatePricingSettings(branchCode: branch.code, roundVesUp: enabled);
    state = AsyncData(saved);
  }
}

/// `true` si los precios en bolívares de la tienda activa se redondean hacia arriba.
@Riverpod(keepAlive: true)
bool roundVesUp(Ref ref) => ref.watch(pricingSettingsControllerProvider).value?.roundVesUp ?? false;
