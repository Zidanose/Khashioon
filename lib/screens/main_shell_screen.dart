import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../services/prayer_times_service.dart';
import '../services/settings_service.dart';
import '../services/wird_and_stats_service.dart';
import 'adhkar_hub_screen.dart';
import 'home_screen.dart';
import 'prayer_times_screen.dart';
import 'qibla_screen.dart';
import 'quran_screen.dart';

/// الواجهة الرئيسية للتطبيق بشريط تنقل سفلي هادئ ونظيف.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.settingsController,
    required this.prayerTimesController,
    required this.wirdController,
  });

  final SettingsController settingsController;
  final PrayerTimesController prayerTimesController;
  final WirdAndStatsController wirdController;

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
          HomeScreen(
            settingsController: widget.settingsController,
            wirdController: widget.wirdController,
          ),
          PrayerTimesScreen(
            settingsController: widget.settingsController,
            prayerTimesController: widget.prayerTimesController,
          ),
          QuranScreen(
            settingsController: widget.settingsController,
            wirdController: widget.wirdController,
          ),
          QiblaScreen(
            settingsController: widget.settingsController,
            prayerTimesController: widget.prayerTimesController,
            isActive: _tabIndex == 3,
          ),
          AdhkarHubScreen(
            settingsController: widget.settingsController,
            wirdController: widget.wirdController,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.emeraldSurface,
          border: Border(
            top: BorderSide(color: AppColors.emeraldBorder, width: 0.8),
          ),
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            height: 64,
            backgroundColor: Colors.transparent,
            elevation: 0,
            indicatorColor: AppColors.emeraldCard,
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: const _NavEmojiIcon('🕌', selected: false),
                selectedIcon: const _NavEmojiIcon('🕌', selected: true),
                label: strings.tabPrayer,
              ),
              NavigationDestination(
                icon: const _NavEmojiIcon('🕒', selected: false),
                selectedIcon: const _NavEmojiIcon('🕒', selected: true),
                label: strings.tabPrayerTimes,
              ),
              NavigationDestination(
                icon: const _NavEmojiIcon('📖', selected: false),
                selectedIcon: const _NavEmojiIcon('📖', selected: true),
                label: strings.tabQuran,
              ),
              NavigationDestination(
                icon: const _NavEmojiIcon('🧭', selected: false),
                selectedIcon: const _NavEmojiIcon('🧭', selected: true),
                label: strings.tabQibla,
              ),
              NavigationDestination(
                icon: const _NavEmojiIcon('📿', selected: false),
                selectedIcon: const _NavEmojiIcon('📿', selected: true),
                label: strings.tabAdhkar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavEmojiIcon extends StatelessWidget {
  const _NavEmojiIcon(this.emoji, {required this.selected});

  final String emoji;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: selected ? 1.0 : 0.65,
      child: Text(
        emoji,
        style: TextStyle(
          fontSize: selected ? 23 : 21,
          height: 1.1,
        ),
      ),
    );
  }
}
