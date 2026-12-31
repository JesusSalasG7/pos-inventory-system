// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_summary_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(weeklySummaryNotifications)
final weeklySummaryNotificationsProvider =
    WeeklySummaryNotificationsProvider._();

final class WeeklySummaryNotificationsProvider
    extends
        $FunctionalProvider<
          WeeklySummaryNotifier,
          WeeklySummaryNotifier,
          WeeklySummaryNotifier
        >
    with $Provider<WeeklySummaryNotifier> {
  WeeklySummaryNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weeklySummaryNotificationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weeklySummaryNotificationsHash();

  @$internal
  @override
  $ProviderElement<WeeklySummaryNotifier> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WeeklySummaryNotifier create(Ref ref) {
    return weeklySummaryNotifications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WeeklySummaryNotifier value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WeeklySummaryNotifier>(value),
    );
  }
}

String _$weeklySummaryNotificationsHash() =>
    r'596ea9d68481eacb35e33e7445716d45186d6334';

/// Mantiene programada la notificación del resumen semanal (lunes 9:00 a. m.)
/// para un MANAGER. Si el usuario es supervisor o no hay tienda activa, cancela
/// cualquier aviso semanal pendiente.

@ProviderFor(WeeklySummaryReminder)
final weeklySummaryReminderProvider = WeeklySummaryReminderProvider._();

/// Mantiene programada la notificación del resumen semanal (lunes 9:00 a. m.)
/// para un MANAGER. Si el usuario es supervisor o no hay tienda activa, cancela
/// cualquier aviso semanal pendiente.
final class WeeklySummaryReminderProvider
    extends $AsyncNotifierProvider<WeeklySummaryReminder, WeeklySummaryPlan?> {
  /// Mantiene programada la notificación del resumen semanal (lunes 9:00 a. m.)
  /// para un MANAGER. Si el usuario es supervisor o no hay tienda activa, cancela
  /// cualquier aviso semanal pendiente.
  WeeklySummaryReminderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weeklySummaryReminderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weeklySummaryReminderHash();

  @$internal
  @override
  WeeklySummaryReminder create() => WeeklySummaryReminder();
}

String _$weeklySummaryReminderHash() =>
    r'00dfb3b4a4dadfd68c39e306d04353eb0310858c';

/// Mantiene programada la notificación del resumen semanal (lunes 9:00 a. m.)
/// para un MANAGER. Si el usuario es supervisor o no hay tienda activa, cancela
/// cualquier aviso semanal pendiente.

abstract class _$WeeklySummaryReminder
    extends $AsyncNotifier<WeeklySummaryPlan?> {
  FutureOr<WeeklySummaryPlan?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<WeeklySummaryPlan?>, WeeklySummaryPlan?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<WeeklySummaryPlan?>, WeeklySummaryPlan?>,
              AsyncValue<WeeklySummaryPlan?>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
