import 'dart:io' show Platform;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'prayer_times_service.dart';
import 'wird_and_stats_service.dart';

const List<String> _kPopupAdhkarAr = [
  'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ.',
  'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ.',
  'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ.',
  'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ الْعَلِيِّ الْعَظِيمِ.',
  'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
  'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ.',
  'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ.',
  'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.',
  'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ.',
  'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي.',
];

const List<String> _kPopupAdhkarEn = [
  'SubhanAllahi wa bihamdihi, SubhanAllahil-Azim.',
  'Astaghfirullaha al-Azim wa atubu ilayh.',
  'Allahumma salli wa sallim ala Nabiyyina Muhammad.',
  'La hawla wa la quwwata illa billah.',
  'La ilaha illallahu wahdahu la sharika lah.',
  'O Allah, help me to remember You, thank You, and worship You well.',
  'SubhanAllah, Alhamdulillah, La ilaha illallah, Allahu Akbar.',
  'HasbiyAllahu la ilaha illa Huwa, alayhi tawakkaltu.',
  'Ya Hayyu Ya Qayyum, bi-rahmatika astaghith.',
  'O Allah, You are Pardoning and love to pardon, so pardon me.',
];

/// خدمة جدولة تنبيهات الأذان محلياً على الجهاز بدون إنترنت.
class AdhanNotificationService {
  AdhanNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static const MethodChannel _androidAlarmChannel =
      MethodChannel('com.fathakkir/adhan_alarm');
  static final AudioPlayer _fullAdhanPlayer = AudioPlayer();
  static bool _initialized = false;

  static const _channelId = 'khashioon_adhan_channel';
  static const _channelName = 'مواقيت الصلاة والأذان';
  static const _channelDesc = 'تنبيهات دخول أوقات الصلوات الخمس';

  static const _popupChannelId = 'khashioon_adhkar_popup_channel';
  static const _popupChannelName = 'بوب أب الأذكار التلقائية';
  static const _popupChannelDesc = 'تذكيرات منبثقة هادئة بالأذكار على شاشة الهاتف';

  static const _wirdChannelId = 'khashioon_wird_reminder_channel';
  static const _wirdChannelName = 'تذكير الورد اليومي للقرآن';
  static const _wirdChannelDesc = 'تنبيه لطيف إذا تأخرت عن إتمام وردك اليومي من القرآن';

  static const _kPopupEnabled = 'adhkar_popup_enabled';
  static const _kPopupIntervalMin = 'adhkar_popup_interval_min';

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
        onDidReceiveNotificationResponse: (response) async {
          final payload = response.payload;
          if (payload != null && payload.startsWith('adhan:')) {
            final assetPath = payload.substring('adhan:'.length);
            if (assetPath.isNotEmpty) {
              try {
                await _fullAdhanPlayer.stop();
                await _fullAdhanPlayer.play(AssetSource(assetPath));
              } catch (_) {}
            }
          }
        },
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
      for (var cid = 100; cid < 160; cid++) {
        await _plugin.cancel(cid);
      }

      final now = DateTime.now();
      final days = [now, now.add(const Duration(days: 1))];
      var id = 100;

      final voice = controller.selectedVoice;

      // على أندرويد: نستخدم خدمة الأذان الخلفية (Foreground Service + AlarmManager)
      // لتشغيل الأذان كاملاً بدون انقطاع حتى لو اختفى الإشعار المنبثق أو أُطفئت الشاشة.
      if (!kIsWeb && Platform.isAndroid) {
        if (voice.rawResourceName != null) {
          final alarmItems = <Map<String, Object>>[];
          for (final day in days) {
            for (final entry in controller.entriesForDate(day)) {
              if (!entry.hasAdhanToggle) continue;
              if (!controller.isAlertEnabled(entry.key)) continue;
              if (!entry.time.isAfter(now.add(const Duration(seconds: 5)))) {
                continue;
              }
              final name = _prayerLabel(entry.key, isArabic: isArabic);
              alarmItems.add({
                'triggerAtMillis': entry.time.millisecondsSinceEpoch,
                'title': isArabic
                    ? 'حان الآن موعد صلاة $name'
                    : 'Time for $name Prayer',
                'body': isArabic
                    ? 'حيّ على الصلاة — افتح خَاشِعُونَ للصلاة بخشوع'
                    : 'Open Khashi\'oon for a calm, focused prayer',
                'rawName': voice.rawResourceName!,
                'stopLabel': isArabic ? 'إيقاف الأذان' : 'Stop Adhan',
              });
            }
          }
          try {
            await _androidAlarmChannel.invokeMethod<void>(
              'scheduleAdhanAlarms',
              {'items': alarmItems},
            );
            return;
          } catch (e) {
            debugPrint('Native Android Adhan alarm fallback: $e');
          }
        } else {
          try {
            await _androidAlarmChannel.invokeMethod<void>('cancelAdhanAlarms');
          } catch (_) {}
        }
      }

      // على الآيفون (iOS): نظام آبل يحدّد مدة صوت الإشعار الواحد بـ 30 ثانية كحد أقصى؛
      // لذلك نجدول 6 مقاطع متتابعة (كل مقطع 29 ثانية = قرابة 3 دقائق كاملة) لأقرب 5 صلوات
      // حتى يكمل الأذان من «الله أكبر» إلى «لا إله إلا الله» متصلاً بدون انقطاع!
      if (!kIsWeb && Platform.isIOS && voice.rawResourceName != null) {
        final upcoming = <PrayerTimeEntry>[];
        for (final day in days) {
          for (final entry in controller.entriesForDate(day)) {
            if (!entry.hasAdhanToggle) continue;
            if (!controller.isAlertEnabled(entry.key)) continue;
            if (!entry.time.isAfter(now.add(const Duration(seconds: 5)))) {
              continue;
            }
            upcoming.add(entry);
            if (upcoming.length >= 5) break;
          }
          if (upcoming.length >= 5) break;
        }

        const totalSegments = 6;
        const segmentSeconds = 29;
        final payload = voice.assetPath != null ? 'adhan:${voice.assetPath}' : null;

        for (final entry in upcoming) {
          final name = _prayerLabel(entry.key, isArabic: isArabic);
          final title = isArabic
              ? 'حان الآن موعد صلاة $name'
              : 'Time for $name Prayer';
          final body = isArabic
              ? 'حيّ على الصلاة — افتح خَاشِعُونَ للصلاة بخشوع'
              : 'Open Khashi\'oon for a calm, focused prayer';

          for (var seg = 1; seg <= totalSegments; seg++) {
            final segTime = entry.time.add(
              Duration(seconds: (seg - 1) * segmentSeconds),
            );
            final scheduled = tz.TZDateTime.from(segTime, tz.local);
            final iosDetails = NotificationDetails(
              iOS: DarwinNotificationDetails(
                presentAlert: true,
                presentBanner: true,
                presentList: seg == 1,
                presentSound: true,
                sound: '${voice.rawResourceName!}_p$seg.caf',
                threadIdentifier: 'khashioon_adhan_${entry.key}',
                interruptionLevel: InterruptionLevel.timeSensitive,
              ),
            );
            await _plugin.zonedSchedule(
              id++,
              title,
              seg == 1 ? body : (isArabic ? 'يتواصل الأذان…' : 'Adhan continuing…'),
              scheduled,
              iosDetails,
              payload: payload,
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              uiLocalNotificationDateInterpretation:
                  UILocalNotificationDateInterpretation.absoluteTime,
            );
          }
        }
        return;
      }

      final channelId = '${_channelId}_v2_${voice.id}';
      final androidSound = voice.rawResourceName != null
          ? RawResourceAndroidNotificationSound(voice.rawResourceName!)
          : null;
      final iosSound = voice.rawResourceName != null
          ? '${voice.rawResourceName!}_p1.caf'
          : null;

      // إنشاء القناة صراحةً على أندرويد بصوت الأذان ووضع المنبّه (Alarm) لضمان خروج الصوت في الخلفية
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.createNotificationChannel(
        AndroidNotificationChannel(
          channelId,
          '$_channelName (${voice.nameAr})',
          description: _channelDesc,
          importance: Importance.max,
          playSound: true,
          sound: androidSound,
          enableVibration: true,
          audioAttributesUsage: AudioAttributesUsage.alarm,
        ),
      );

      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          '$_channelName (${voice.nameAr})',
          channelDescription: _channelDesc,
          importance: Importance.max,
          priority: Priority.max,
          category: AndroidNotificationCategory.alarm,
          playSound: true,
          sound: androidSound,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          enableVibration: true,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentList: true,
          presentSound: true,
          sound: iosSound,
          interruptionLevel: InterruptionLevel.timeSensitive,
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

          final notifId = id++;
          final payload = voice.assetPath != null ? 'adhan:${voice.assetPath}' : null;
          try {
            await _plugin.zonedSchedule(
              notifId,
              title,
              body,
              scheduled,
              details,
              payload: payload,
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
              uiLocalNotificationDateInterpretation:
                  UILocalNotificationDateInterpretation.absoluteTime,
            );
          } catch (_) {
            await _plugin.zonedSchedule(
              notifId,
              title,
              body,
              scheduled,
              details,
              payload: payload,
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              uiLocalNotificationDateInterpretation:
                  UILocalNotificationDateInterpretation.absoluteTime,
            );
          }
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

  /// قراءة حالة بوب أب الأذكار الدورية على شاشة الهاتف.
  static Future<({bool enabled, int intervalMinutes})> loadPopupSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      enabled: prefs.getBool(_kPopupEnabled) ?? false,
      intervalMinutes: prefs.getInt(_kPopupIntervalMin) ?? 30,
    );
  }

  /// حفظ وتفعيل/إيقاف بوب أب الأذكار الدورية (Heads-Up Popup) على شاشة الهاتف.
  static Future<void> configureAdhkarPopups({
    required bool enabled,
    required int intervalMinutes,
    required bool isArabic,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPopupEnabled, enabled);
    await prefs.setInt(_kPopupIntervalMin, intervalMinutes);

    try {
      await init();
      if (!_initialized) return;

      // إلغاء بوب أب الأذكار القديمة فقط (المعرّفات 300..335) دون المساس بالأذان
      for (var id = 300; id < 336; id++) {
        await _plugin.cancel(id);
      }
      if (!enabled) return;

      await requestPermissions();

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _popupChannelId,
          _popupChannelName,
          channelDescription: _popupChannelDesc,
          importance: Importance.max,
          priority: Priority.high,
          playSound: false,
          enableVibration: true,
          visibility: NotificationVisibility.public,
          styleInformation: BigTextStyleInformation(''),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentSound: false,
        ),
      );

      final list = isArabic ? _kPopupAdhkarAr : _kPopupAdhkarEn;
      final now = DateTime.now();
      // على الآيفون نحدّها بـ 18 تنبيهاً حتى نبقى دائماً دون حد آبل (64 إشعاراً مجدولاً) مع مقاطع الأذان
      final maxPopups = (!kIsWeb && Platform.isIOS) ? 18 : 24;
      for (var i = 0; i < maxPopups; i++) {
        final fireAt = now.add(Duration(minutes: intervalMinutes * (i + 1)));
        final scheduled = tz.TZDateTime.from(fireAt, tz.local);
        final text = list[i % list.length];
        await _plugin.zonedSchedule(
          300 + i,
          isArabic ? 'خَاشِعُونَ' : 'Khashi\'oon',
          text,
          scheduled,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    } catch (e) {
      debugPrint('Adhkar popup schedule error: $e');
    }
  }

  /// إظهار بوب أب ذكر فوري للتجربة على شاشة الهاتف الآن.
  static Future<void> showTestAdhkarPopup({required bool isArabic}) async {
    try {
      await init();
      await requestPermissions();
      if (!_initialized) return;
      final text = isArabic ? _kPopupAdhkarAr.first : _kPopupAdhkarEn.first;
      await _plugin.show(
        399,
        isArabic ? 'خَاشِعُونَ' : 'Khashi\'oon',
        text,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _popupChannelId,
            _popupChannelName,
            channelDescription: _popupChannelDesc,
            importance: Importance.max,
            priority: Priority.high,
            playSound: false,
            enableVibration: true,
            visibility: NotificationVisibility.public,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBanner: true,
            presentSound: false,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Test adhkar popup error: $e');
    }
  }

  /// جدولة إشعار تذكير تلقائي إذا تأخر المستخدم عن إتمام ورد اليوم من القرآن.
  static Future<void> scheduleDailyWirdReminder({
    required WirdAndStatsController wirdController,
    required bool isArabic,
  }) async {
    try {
      await init();
      if (!_initialized) return;
      await _plugin.cancel(450);

      if (!wirdController.wirdActive) return;

      final now = DateTime.now();
      var fireAt = DateTime(
        now.year,
        now.month,
        now.day,
        wirdController.reminderHour,
        wirdController.reminderMinute,
      );

      // إذا أتم ورد اليوم بالفعل أو فات وقت التذكير اليوم -> نجدوله لغدٍ
      if (wirdController.isTodayWirdFinished || !fireAt.isAfter(now)) {
        fireAt = fireAt.add(const Duration(days: 1));
      }

      final remaining = wirdController.isTodayWirdFinished
          ? wirdController.pagesPerDay
          : wirdController.todayRemainingPages;

      final scheduled = tz.TZDateTime.from(fireAt, tz.local);
      final title = isArabic
          ? 'تذكير ورد القرآن اليومي'
          : 'Daily Quran Wird Reminder';
      final body = isArabic
          ? 'لم تنهِ وردك اليوم بعد — تبقّى لك $remaining صفحة (من ص ${wirdController.todayStartPage} إلى ص ${wirdController.todayEndPage}).'
          : 'You have $remaining pages left for today\'s Wird (p.${wirdController.todayStartPage}–${wirdController.todayEndPage}).';

      await _plugin.zonedSchedule(
        450,
        title,
        body,
        scheduled,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _wirdChannelId,
            _wirdChannelName,
            channelDescription: _wirdChannelDesc,
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('Wird reminder schedule error: $e');
    }
  }
}
