import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  Future<void> init() async {
    if (kIsWeb) return;
    if (_initialized) return;

    tz_data.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _plugin.initialize(settings,
        onDidReceiveNotificationResponse: _onTap);

    await _createChannels();
    _initialized = true;
  }

  void _onTap(NotificationResponse response) {
    // Navigation handled by app router
  }

  Future<void> _createChannels() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;
    for (final ch in [
      const AndroidNotificationChannel('low_channel', 'Low Priority',
          importance: Importance.low),
      const AndroidNotificationChannel('medium_channel', 'Medium Priority',
          importance: Importance.defaultImportance),
      const AndroidNotificationChannel('high_channel', 'High Priority',
          importance: Importance.high),
      const AndroidNotificationChannel('critical_channel', 'Critical',
          importance: Importance.max),
      const AndroidNotificationChannel('pomodoro_channel', 'Pomodoro',
          importance: Importance.high),
    ]) {
      await android.createNotificationChannel(ch);
    }
  }

  Future<void> scheduleTaskReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String priority = 'medium',
  }) async {
    if (kIsWeb || !_initialized) return;
    if (scheduledTime.isBefore(DateTime.now())) return;

    final channelId = '${priority}_channel';
    final androidDetails = AndroidNotificationDetails(channelId, channelId,
        importance: _importance(priority),
        priority: _priority(priority),
        actions: const [
          AndroidNotificationAction('done', 'Mark Done'),
          AndroidNotificationAction('snooze', 'Snooze 10min'),
        ]);
    const iosDetails = DarwinNotificationDetails(
        presentAlert: true, presentBadge: true, presentSound: true);
    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledTime, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('Notification schedule error: $e');
    }
  }

  Future<void> showNow({
    required int id,
    required String title,
    required String body,
  }) async {
    if (kIsWeb || !_initialized) return;
    const android = AndroidNotificationDetails('medium_channel', 'Medium Priority');
    const ios = DarwinNotificationDetails();
    await _plugin.show(id, title, body, const NotificationDetails(android: android, iOS: ios));
  }

  Future<void> cancel(int id) async {
    if (kIsWeb || !_initialized) return;
    await _plugin.cancel(id);
  }

  Future<void> cancelAll() async {
    if (kIsWeb || !_initialized) return;
    await _plugin.cancelAll();
  }

  Importance _importance(String p) {
    switch (p) {
      case 'low': return Importance.low;
      case 'high': return Importance.high;
      case 'critical': return Importance.max;
      default: return Importance.defaultImportance;
    }
  }

  Priority _priority(String p) {
    switch (p) {
      case 'high': return Priority.high;
      case 'critical': return Priority.max;
      default: return Priority.defaultPriority;
    }
  }
}
