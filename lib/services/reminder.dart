import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'store.dart';

/// Өдөр бүрийн сануулга (Android, iOS).
class Reminder {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _channel = MethodChannel('odriin_eshlel/daily_quote');

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> init() async {
    if (!supported) return;
    final android = defaultTargetPlatform == TargetPlatform.android;
    if (!android) tzdata.initializeTimeZones();
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ));
    if (android) {
      // Remove repeating alerts created by older versions of the app.
      for (final pending in await _plugin.pendingNotificationRequests()) {
        await _plugin.cancel(pending.id);
      }
    }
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
    final days = switch (store.reminderDays) {
      1 => [1, 2, 3, 4, 5],
      2 => [6, 7],
      _ => [1, 2, 3, 4, 5, 6, 7],
    };
    if (defaultTargetPlatform == TargetPlatform.android) {
      final weekdays = days.fold(0, (mask, day) => mask | (1 << (day - 1)));
      await _channel.invokeMethod<void>('syncReminder', {
        'minutes': store.reminderHour * 60 + store.reminderMinute,
        'weekdays': store.reminderOn ? weekdays : 0,
      });
      return;
    }

    await _plugin.cancelAll();
    if (!store.reminderOn) return;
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
        const NotificationDetails(iOS: DarwinNotificationDetails()),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }
}
