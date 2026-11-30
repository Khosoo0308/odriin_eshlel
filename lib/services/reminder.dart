import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'store.dart';

/// Өдөр бүрийн сануулга (Android, iOS).
class Reminder {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> init() async {
    if (!supported) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ));
  }

  static Future<bool> requestPermission() async {
    if (!supported) return false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? true;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
  }

  /// Тохиргооны дагуу бүх сануулгыг дахин товлоно.
  static Future<void> sync(Store store) async {
    if (!supported) return;
    await _plugin.cancelAll();
    if (!store.reminderOn) return;

    final days = switch (store.reminderDays) {
      1 => [1, 2, 3, 4, 5],
      2 => [6, 7],
      _ => [1, 2, 3, 4, 5, 6, 7],
    };
    final now = DateTime.now();
    for (final weekday in days) {
      var at = DateTime(now.year, now.month, now.day, store.reminderHour, store.reminderMinute);
      while (at.weekday != weekday || !at.isAfter(now)) {
        at = DateTime(at.year, at.month, at.day + 1, at.hour, at.minute);
      }
      await _plugin.zonedSchedule(
        weekday,
        'Өдрийн эшлэл',
        'Өнөөдрийн эшлэл тань бэлэн боллоо.',
        // Монгол улс зуны цаг хэрэглэдэггүй тул UTC-ээр товлоход цаг гажихгүй.
        tz.TZDateTime.from(at, tz.UTC),
        const NotificationDetails(
          android: AndroidNotificationDetails('daily_quote', 'Өдрийн сануулга'),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }
}
