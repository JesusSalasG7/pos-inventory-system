import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pos_app/core/formatting/date_formatter.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/notifications/local_notifications_service.dart';
import 'package:pos_app/features/statistics/domain/weekly_summary_plan.dart';
import 'package:timezone/timezone.dart' as tz;

/// Programa y muestra la notificación del resumen semanal (solo MANAGER).
abstract interface class WeeklySummaryNotifier {
  /// Reprograma el aviso semanal para el próximo lunes a las 9:00 a. m. (Caracas).
  Future<void> schedule(WeeklySummaryPlan plan);

  /// Muestra inmediatamente una copia de prueba sin alterar el lunes programado.
  Future<void> showNow(WeeklySummaryPlan plan);

  /// Cancela la notificación semanal programada.
  Future<void> cancel();

  /// Se llama al tocar la notificación semanal.
  set onOpen(VoidCallback? callback);
}

class LocalWeeklySummaryNotifier implements WeeklySummaryNotifier {
  LocalWeeklySummaryNotifier([LocalNotificationsService? notifications])
    : _notifications = notifications ?? LocalNotificationsService.instance;

  static const String _channelId = 'weekly_summary';

  final LocalNotificationsService _notifications;

  @override
  set onOpen(VoidCallback? callback) => _notifications.onOpenWeeklySummary = callback;

  NotificationDetails _details(WeeklySummaryPlan plan) => NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      Strings.weeklySummaryChannelName,
      channelDescription: Strings.weeklySummaryChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(
        plan.expandedBody,
        contentTitle: plan.title,
        summaryText: plan.periodLabel,
      ),
    ),
  );

  @override
  Future<void> schedule(WeeklySummaryPlan plan) async {
    if (!await _notifications.ensureReady()) return;
    await _notifications.requestPermission();
    await _notifications.plugin.cancel(id: LocalNotificationsService.weeklySummaryId);

    final next = WeeklySummaryPlan.nextMondayAtNine(DateFormatter.nowInCaracas());
    await _notifications.plugin.zonedSchedule(
      id: LocalNotificationsService.weeklySummaryId,
      title: plan.title,
      body: plan.compactBody,
      scheduledDate: tz.TZDateTime(
        _notifications.location,
        next.year,
        next.month,
        next.day,
        next.hour,
      ),
      notificationDetails: _details(plan),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      // Repite todos los lunes a las 9:00 a. m. hora de Caracas.
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: LocalNotificationsService.weeklySummaryPayload,
    );
  }

  @override
  Future<void> showNow(WeeklySummaryPlan plan) async {
    if (!await _notifications.ensureReady()) return;
    await _notifications.requestPermission();
    await _notifications.plugin.show(
      id: LocalNotificationsService.weeklySummaryTestId,
      title: plan.title,
      body: plan.compactBody,
      notificationDetails: _details(plan),
      payload: LocalNotificationsService.weeklySummaryPayload,
    );
  }

  @override
  Future<void> cancel() async {
    if (!await _notifications.ensureReady()) return;
    await _notifications.plugin.cancel(id: LocalNotificationsService.weeklySummaryId);
  }
}

/// Notificador en memoria para tests y plataformas sin notificaciones locales.
class InMemoryWeeklySummaryNotifier implements WeeklySummaryNotifier {
  WeeklySummaryPlan? scheduledPlan;
  WeeklySummaryPlan? lastShownPlan;
  int cancelCalls = 0;
  VoidCallback? callback;

  @override
  set onOpen(VoidCallback? callback) => this.callback = callback;

  @override
  Future<void> schedule(WeeklySummaryPlan plan) async => scheduledPlan = plan;

  @override
  Future<void> showNow(WeeklySummaryPlan plan) async => lastShownPlan = plan;

  @override
  Future<void> cancel() async {
    scheduledPlan = null;
    cancelCalls++;
  }
}
