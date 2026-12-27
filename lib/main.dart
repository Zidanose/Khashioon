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

  // تثبيت الشاشة بالوضع الرأسي لتبقى ثابتة على سجادة الصلاة.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.emeraldSurface,
      systemNavigationBarIconBrightness: Brightness.light,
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
