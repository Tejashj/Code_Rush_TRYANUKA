import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class AlertService {
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool get _isMobileOrMac =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> init() async {
    if (kIsWeb) return;
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    try {
      if (_isMobileOrMac) {
        await _notificationsPlugin.initialize(
          initializationSettings,
          onDidReceiveNotificationResponse: (details) {},
        );
        await scheduleDefaultReminders();
      }
    } catch (e) {
      // Safely ignore failures on unsupported platforms (like Windows desktop)
    }
  }

  Future<void> scheduleDefaultReminders() async {
    // 1. Pelvic Floor / Kegels at 10:00 AM
    await scheduleDailyReminder(
      id: 1,
      title: 'Pelvic Floor Recovery',
      body: 'Time for your daily pelvic floor (Kegel) reps. Consistency aids core recovery!',
      hour: 10,
      minute: 0,
    );

    // 2. Hydration at 2:00 PM
    await scheduleDailyReminder(
      id: 2,
      title: 'Hydration Check',
      body: 'Remember to drink a glass of water! Hydration supports tissue repair.',
      hour: 14,
      minute: 0,
    );

    // 3. Sleep-Shift/Rest reminder at 8:00 PM
    await scheduleDailyReminder(
      id: 3,
      title: 'Rest & Shift Change',
      body: 'Time to coordinate with your partner for your rest shift. Sleep is vital.',
      hour: 20,
      minute: 0,
    );
  }

  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    try {
      if (!_isMobileOrMac) return;

      final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
      tz.TZDateTime scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'postnatal_recovery_reminders',
            'Postnatal Recovery Reminders',
            channelDescription: 'Offline recovery notifications',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      // Ignored or logged safely in development
    }
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      if (_isMobileOrMac) {
        return await _notificationsPlugin.pendingNotificationRequests();
      }
    } catch (e) {
      // Ignored or logged safely in development
    }
    return [];
  }
}
