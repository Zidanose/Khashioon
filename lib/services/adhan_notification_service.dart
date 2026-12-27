import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'prayer_times_service.dart';

/// خدمة جدولة تنبيهات الأذان محلياً على الجهاز بدون إنترنت.
class AdhanNotificationService {
  AdhanNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static const _channelId = 'khashioon_adhan_channel';
  static const _channelName = 'مواقيت الصلاة والأذان';
  static const _channelDesc = 'تنبيهات دخول أوقات الصلوات الخمس';

  static Future<void> init() async {
    if (_initialized) return;
    try {
      tzdata.initializeTimeZones();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit),
      );
      _initialized = true;
    } catch (e) {
      debugPrint('AdhanNotificationService init skipped: $e');
    }
  }

  static Future<void> requestPermissions() async {
    try {
      await init();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      await android?.requestExactAlarmsPermission();

      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      await ios?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (_) {}
  }

  static Future<void> scheduleNextDayPrayers({
    required PrayerTimesController controller,
    required bool isArabic,
  }) async {
    try {
      await init();
      if (!_initialized) return;
      await _plugin.cancelAll();

      final now = DateTime.now();
      final days = [now, now.add(const Duration(days: 1))];
      var id = 100;

      final voice = controller.selectedVoice;
      final channelId = '${_channelId}_${voice.id}';
      final androidSound = voice.rawResourceName != null
          ? RawResourceAndroidNotificationSound(voice.rawResourceName!)
          : null;

      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound: androidSound,
          enableVibration: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      );

      for (final day in days) {
        for (final entry in controller.entriesForDate(day)) {
          if (!entry.hasAdhanToggle) continue;
          if (!controller.isAlertEnabled(entry.key)) continue;
          if (!entry.time.isAfter(now.add(const Duration(seconds: 5)))) {
            continue;
          }

          final scheduled = tz.TZDateTime.from(entry.time, tz.local);
          final name = _prayerLabel(entry.key, isArabic: isArabic);
          final title = isArabic
              ? 'حان الآن موعد صلاة $name'
              : 'Time for $name Prayer';
          final body = isArabic
              ? 'حيّ على الصلاة — افتح خَاشِعُونَ للصلاة بخشوع'
              : 'Open Khashi\'oon for a calm, focused prayer';

          await _plugin.zonedSchedule(
            id++,
            title,
            body,
            scheduled,
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
        }
      }
    } catch (e) {
      debugPrint('AdhanNotificationService schedule error: $e');
    }
  }

  static String _prayerLabel(String key, {required bool isArabic}) {
    switch (key) {
      case 'fajr':
        return isArabic ? 'الفجر' : 'Fajr';
      case 'dhuhr':
        return isArabic ? 'الظهر' : 'Dhuhr';
      case 'asr':
        return isArabic ? 'العصر' : 'Asr';
      case 'maghrib':
        return isArabic ? 'المغرب' : 'Maghrib';
      case 'isha':
        return isArabic ? 'العشاء' : 'Isha';
      default:
        return key;
    }
  }
}
