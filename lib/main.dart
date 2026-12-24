import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/l10n/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'services/settings_service.dart';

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
      systemNavigationBarColor: AppColors.emeraldDeep,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final settingsController = SettingsController();
  await settingsController.load();

  runApp(FathakkirApp(settingsController: settingsController));
}

class FathakkirApp extends StatelessWidget {
  const FathakkirApp({
    super.key,
    required this.settingsController,
  });

  final SettingsController settingsController;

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
          home: HomeScreen(settingsController: settingsController),
        );
      },
    );
  }
}
