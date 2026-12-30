import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/l10n/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'screens/main_shell_screen.dart';
import 'services/adhan_notification_service.dart';
import 'services/prayer_times_service.dart';
import 'services/settings_service.dart';
import 'services/wird_and_stats_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تفعيل تشغيل الصوت في الخلفية على الآيفون (للأذان والأذكار وتلاوة الآيات حتى عند قفل الشاشة).
  try {
    await AudioPlayer.global.setAudioContext(
      AudioContext(
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: {
            AVAudioSessionOptions.mixWithOthers,
          },
        ),
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gain,
        ),
      ),
    );
  } catch (_) {}

  // تثبيت الشاشة بالوضع الرأسي لتبقى ثابتة على سجادة الصلاة.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // تفعيل وضع الشاشة الكاملة (Edge-to-Edge) على أندرويد وآيفون.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
    ),
  );

  final settingsController = SettingsController();
  await settingsController.load();

  final prayerTimesController = PrayerTimesController();
  await prayerTimesController.load();

  final wirdController = WirdAndStatsController();
  await wirdController.load();

  await AdhanNotificationService.init();
  await AdhanNotificationService.scheduleNextDayPrayers(
    controller: prayerTimesController,
    isArabic: settingsController.settings.languageCode == 'ar',
  );
  await AdhanNotificationService.scheduleDailyWirdReminder(
    wirdController: wirdController,
    isArabic: settingsController.settings.languageCode == 'ar',
  );

  runApp(
    FathakkirApp(
      settingsController: settingsController,
      prayerTimesController: prayerTimesController,
      wirdController: wirdController,
    ),
  );
}

class FathakkirApp extends StatelessWidget {
  const FathakkirApp({
    super.key,
    required this.settingsController,
    required this.prayerTimesController,
    required this.wirdController,
  });

  final SettingsController settingsController;
  final PrayerTimesController prayerTimesController;
  final WirdAndStatsController wirdController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsController,
      builder: (context, _) {
        final lang = settingsController.settings.languageCode;
        final strings = AppStrings(lang);

        return MaterialApp(
          title: strings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          locale: Locale(lang),
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MainShellScreen(
            settingsController: settingsController,
            prayerTimesController: prayerTimesController,
            wirdController: wirdController,
          ),
        );
      },
    );
  }
}
