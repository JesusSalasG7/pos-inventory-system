import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pos_app/core/currency/money_formatter.dart';
import 'package:pos_app/core/l10n/strings.dart';
import 'package:pos_app/core/notifications/local_notifications_service.dart';
import 'package:pos_app/features/credits/domain/credit_reminder_plan.dart';
import 'package:timezone/timezone.dart' as tz;

/// Programa en el teléfono los avisos de deudas.
abstract interface class DebtNotifier {
  /// Reemplaza los avisos programados por los del plan.
  Future<void> apply(CreditReminderPlan plan);

  /// Se llama al tocar un aviso con la app abierta o en segundo plano.
  set onOpen(VoidCallback? callback);
}

/// Avisos con `flutter_local_notifications`. Suenan aunque la app esté
/// cerrada y se reprograman solos al reiniciar el teléfono.
class LocalDebtNotifier implements DebtNotifier {
  LocalDebtNotifier([LocalNotificationsService? notifications])
    : _notifications = notifications ?? LocalNotificationsService.instance;

  static const String _channelId = 'debts';

  final LocalNotificationsService _notifications;

  @override
  set onOpen(VoidCallback? callback) => _notifications.onOpenDebts = callback;

  NotificationDetails get _details => const NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      Strings.debtChannelName,
      channelDescription: Strings.debtChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  @override
  Future<void> apply(CreditReminderPlan plan) async {
    if (!await _notifications.ensureReady()) return;
    await _notifications.cancelPendingExceptWeekly();
    if (plan.isEmpty) return;

    // Android 13+ pide permiso la primera vez; si lo niega, no se insiste.
    await _notifications.requestPermission();

    final location = _notifications.location;
    final plugin = _notifications.plugin;
    for (final reminder in plan.dueReminders) {
      final at = reminder.at;
      await plugin.zonedSchedule(
        id: reminder.id,
        title: Strings.debtDueTitle,
        body: Strings.debtDueBody(reminder.customerName, MoneyFormatter.usd(reminder.amountUsd)),
        scheduledDate: tz.TZDateTime(location, at.year, at.month, at.day, at.hour),
        notificationDetails: _details,
        // Sin alarmas exactas: no requieren permiso especial y unos minutos
        // de diferencia no importan para un recordatorio de cobro.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: LocalNotificationsService.debtsPayload,
      );
    }

    final overdue = plan.overdue;
    if (overdue != null) {
      final now = tz.TZDateTime.now(location);
      var next = tz.TZDateTime(
        location,
        now.year,
        now.month,
        now.day,
        CreditReminderPlan.reminderHour,
      );
      if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
      await plugin.zonedSchedule(
        id: CreditReminderPlan.overdueSummaryId,
        title: Strings.overdueTitle,
        body: Strings.overdueBody(overdue.customerCount, MoneyFormatter.usd(overdue.amountUsd)),
        scheduledDate: next,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        // Se repite cada día a la misma hora hasta que se cobre o se reprograme.
        matchDateTimeComponents: DateTimeComponents.time,
        payload: LocalNotificationsService.debtsPayload,
      );
    }
  }
}

/// Notificador que solo recuerda el último plan. Para tests y plataformas sin avisos.
class InMemoryDebtNotifier implements DebtNotifier {
  CreditReminderPlan? lastPlan;
  VoidCallback? callback;

  @override
  set onOpen(VoidCallback? callback) => this.callback = callback;

  @override
  Future<void> apply(CreditReminderPlan plan) async => lastPlan = plan;
}
