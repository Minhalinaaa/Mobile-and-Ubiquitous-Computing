import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Daily reading reminder (user-page advanced feature).
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static const int _reminderId = 1;

  /// Phone notifications are only set up for Android. On web / other platforms
  /// every method below does nothing and the in-app reminder banner is used.
  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> init() async {
    if (!supported) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur'));
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings);
  }

  /// Android 13+ needs runtime permission. Returns true if allowed.
  static Future<bool> requestPermission() async {
    if (!supported) return true;
    final android = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  static Future<void> scheduleDaily(int hour, int minute, String title, String body) async {
    if (!supported) return;
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (when.isBefore(now)) when = when.add(const Duration(days: 1));

    await _plugin.zonedSchedule(
      _reminderId,
      title,
      body,
      when,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reading',
          'Daily reading reminder',
          channelDescription: 'Reminds parents to read with their child',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // repeat every day
    );
  }

  static Future<void> cancelReminder() async {
    if (!supported) return;
    await _plugin.cancel(_reminderId);
  }
}
