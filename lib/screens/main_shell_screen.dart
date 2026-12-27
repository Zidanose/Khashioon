import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../services/prayer_times_service.dart';
import '../services/settings_service.dart';
import 'adhkar_hub_screen.dart';
import 'home_screen.dart';
import 'prayer_times_screen.dart';
import 'qibla_screen.dart';
import 'quran_screen.dart';

/// الواجهة الرئيسية للتطبيق بشريط تنقل سفلي هادئ ونظيف من 4 تبويبات فقط.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.settingsController,
    required this.prayerTimesController,
  });

  final SettingsController settingsController;
  final PrayerTimesController prayerTimesController;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.settingsController.settings.languageCode);

    return Scaffold(
      backgroundColor: AppColors.emeraldDeep,
      body: IndexedStack(
        index: _tabIndex,
        children: [
          HomeScreen(settingsController: widget.settingsController),
          PrayerTimesScreen(
            settingsController: widget.settingsController,
            prayerTimesController: widget.prayerTimesController,
          ),
          QuranScreen(settingsController: widget.settingsController),
          QiblaScreen(
            settingsController: widget.settingsController,
            prayerTimesController: widget.prayerTimesController,
          ),
          AdhkarHubScreen(settingsController: widget.settingsController),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.emeraldSurface,
          border: Border(
            top: BorderSide(color: AppColors.emeraldBorder, width: 0.8),
          ),
        ),
        child: NavigationBar(
          height: 68,
          backgroundColor: AppColors.emeraldSurface,
          indicatorColor: AppColors.emeraldCard,
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.mosque_outlined, color: AppColors.textMuted),
              selectedIcon: const Icon(Icons.mosque_rounded, color: AppColors.goldSoft),
              label: strings.tabPrayer,
            ),
            NavigationDestination(
              icon: const Icon(Icons.schedule_outlined, color: AppColors.textMuted),
              selectedIcon: const Icon(Icons.schedule_rounded, color: AppColors.goldSoft),
              label: strings.tabPrayerTimes,
            ),
            NavigationDestination(
              icon: const Icon(Icons.auto_stories_outlined, color: AppColors.textMuted),
              selectedIcon: const Icon(Icons.auto_stories_rounded, color: AppColors.goldSoft),
              label: strings.tabQuran,
            ),
            NavigationDestination(
              icon: const Icon(Icons.explore_outlined, color: AppColors.textMuted),
              selectedIcon: const Icon(Icons.explore_rounded, color: AppColors.goldSoft),
              label: strings.tabQibla,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined, color: AppColors.textMuted),
              selectedIcon: const Icon(Icons.menu_book_rounded, color: AppColors.goldSoft),
              label: strings.tabAdhkar,
            ),
          ],
        ),
      ),
    );
  }
}
