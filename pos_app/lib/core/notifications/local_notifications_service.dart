import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Instancia compartida de `flutter_local_notifications` para que deudas y
/// resumen semanal no sobrescriban el mismo callback ni borren los avisos
/// del otro módulo.
class LocalNotificationsService {
  LocalNotificationsService([FlutterLocalNotificationsPlugin? plugin])
    : plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static final LocalNotificationsService instance = LocalNotificationsService();

  /// El negocio está en Venezuela: todos los avisos siguen la hora de Caracas.
  static const String timeZone = 'America/Caracas';

  /// IDs reservados para el resumen semanal (fuera del rango de deudas).
  static const int weeklySummaryId = 900001;
  static const int weeklySummaryTestId = 900002;
  static const String weeklySummaryPayload = 'weekly_summary';
  static const String debtsPayload = 'debts';

  final FlutterLocalNotificationsPlugin plugin;
  Future<bool>? _ready;

  VoidCallback? onOpenDebts;
  VoidCallback? onOpenWeeklySummary;

  /// Inicializa el plugin una sola vez. Devuelve `false` fuera de Android.
  Future<bool> ensureReady() => _ready ??= () async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(timeZone));
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == weeklySummaryPayload) {
          onOpenWeeklySummary?.call();
        } else {
          onOpenDebts?.call();
        }
      },
    );
    return true;
  }();

  /// Pide permiso de notificaciones en Android 13+; si se niega, no insiste.
  Future<void> requestPermission() async {
    await plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Cancela únicamente los avisos pendientes de deudas, respetando el semanal.
  Future<void> cancelPendingExceptWeekly() async {
    final pending = await plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (request.id != weeklySummaryId) {
        await plugin.cancel(id: request.id);
      }
    }
  }

  tz.Location get location => tz.getLocation(timeZone);
}
