import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/adhkar_data.dart';
import '../services/adhkar_bubble_service.dart';
import '../services/adhan_notification_service.dart';
import '../services/settings_service.dart';
import '../services/wird_and_stats_service.dart';
import 'adhkar_reader_screen.dart';
import 'tasbeeh_screen.dart';

class AdhkarHubScreen extends StatefulWidget {
  const AdhkarHubScreen({
    super.key,
    required this.settingsController,
    this.wirdController,
  });

  final SettingsController settingsController;
  final WirdAndStatsController? wirdController;

  @override
  State<AdhkarHubScreen> createState() => _AdhkarHubScreenState();
}

class _AdhkarHubScreenState extends State<AdhkarHubScreen> {
  bool _popupEnabled = false;
  int _popupIntervalMin = 30;

  @override
  void initState() {
    super.initState();
    _loadPopup();
  }

  Future<void> _loadPopup() async {
    final s = await AdhanNotificationService.loadPopupSettings();
    if (!mounted) return;
    setState(() {
      _popupEnabled = s.enabled;
      _popupIntervalMin = s.intervalMinutes;
    });
  }

  Future<void> _updatePopup({bool? enabled, int? interval}) async {
    final nextEnabled = enabled ?? _popupEnabled;
    final nextInterval = interval ?? _popupIntervalMin;
    setState(() {
      _popupEnabled = nextEnabled;
      _popupIntervalMin = nextInterval;
    });
    final isArabic = widget.settingsController.settings.languageCode == 'ar';
    await AdhanNotificationService.configureAdhkarPopups(
      enabled: nextEnabled,
      intervalMinutes: nextInterval,
      isArabic: isArabic,
    );
  }

  void _openCategory(BuildContext context, AdhkarCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdhkarReaderScreen(
          category: category,
          settingsController: widget.settingsController,
          wirdController: widget.wirdController,
        ),
      ),
    );
  }

  void _openTasbeeh(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TasbeehScreen(
          settingsController: widget.settingsController,
          wirdController: widget.wirdController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final strings = AppStrings(settings.languageCode);
    final isArabic = strings.isArabic;
    final useArDigits = isArabic && settings.useArabicDigits;
    final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);

    return Scaffold(
      backgroundColor: AppColors.emeraldDeep,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Text(
              strings.tabAdhkar,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              strings.adhkarHubSubtitle,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),

            // بطاقة بوب أب الأذكار على شاشة الهاتف الرئيسية
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.emeraldSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _popupEnabled ? AppColors.gold : AppColors.emeraldBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notifications_active_outlined, color: AppColors.gold, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic
                                  ? 'أذكار منبثقة على شاشة الهاتف'
                                  : 'Pop-out Adhkar on Phone Screen',
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.goldSoft,
                              ),
                            ),
                            Text(
                              isArabic
                                  ? 'تظهر تلقائياً على الشاشة الرئيسية وشاشة القفل'
                                  : 'Appears automatically on home & lock screen',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _popupEnabled,
                        onChanged: (v) => _updatePopup(enabled: v),
                      ),
                    ],
                  ),
                  if (_popupEnabled) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [15, 30, 60, 120].map((min) {
                        final sel = _popupIntervalMin == min;
                        final lbl = min < 60
                            ? (isArabic ? 'كل ${f(min)} د' : 'Every ${min}m')
                            : (isArabic ? 'كل ${f(min ~/ 60)} س' : 'Every ${min ~/ 60}h');
                        return ChoiceChip(
                          label: Text(lbl),
                          selected: sel,
                          showCheckmark: false,
                          selectedColor: AppColors.gold,
                          backgroundColor: AppColors.emeraldCard,
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: sel ? AppColors.emeraldDeep : AppColors.textSecondary,
                          ),
                          onSelected: (_) => _updatePopup(interval: min),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.goldSoft,
                          side: const BorderSide(color: AppColors.goldDim),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () async {
                          final hasPerm = await AdhkarBubbleService.hasOverlayPermission();
                          if (hasPerm) {
                            await AdhkarBubbleService.showSideBubble(
                              text: isArabic
                                  ? 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ'
                                  : 'SubhanAllahi wa bihamdihi, SubhanAllahil-Azim',
                              seconds: 5,
                            );
                          } else {
                            await AdhkarBubbleService.requestOverlayPermission();
                            await AdhanNotificationService.showTestAdhkarPopup(
                              isArabic: isArabic,
                            );
                          }
                        },
                        icon: const Icon(Icons.bolt_rounded, size: 18),
                        label: Text(
                          isArabic ? 'جرّب الفقاعة الجانبية الآن' : 'Test Side Bubble Now',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 14),

            _AdhkarHubCard(
              icon: Icons.mosque_outlined,
              title: strings.adhkarAfterPrayer,
              subtitle: strings.adhkarAfterPrayerSub,
              onTap: () => _openCategory(context, AdhkarCategory.afterPrayer),
            ),
            const SizedBox(height: 12),
            _AdhkarHubCard(
              icon: Icons.wb_sunny_outlined,
              title: strings.adhkarMorning,
              subtitle: strings.adhkarMorningSub,
              onTap: () => _openCategory(context, AdhkarCategory.morning),
            ),
            const SizedBox(height: 12),
            _AdhkarHubCard(
              icon: Icons.nights_stay_outlined,
              title: strings.adhkarEvening,
              subtitle: strings.adhkarEveningSub,
              onTap: () => _openCategory(context, AdhkarCategory.evening),
            ),
            const SizedBox(height: 12),
            _AdhkarHubCard(
              icon: Icons.bedtime_outlined,
              title: strings.adhkarSleep,
              subtitle: strings.adhkarSleepSub,
              onTap: () => _openCategory(context, AdhkarCategory.sleep),
            ),
            const SizedBox(height: 12),
            _AdhkarHubCard(
              icon: Icons.fingerprint_rounded,
              title: strings.tasbeehTitle,
              subtitle: strings.tasbeehSub,
              onTap: () => _openTasbeeh(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdhkarHubCard extends StatelessWidget {
  const _AdhkarHubCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.emeraldCard,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.emeraldBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.emeraldSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.emeraldBorder),
                ),
                child: Icon(icon, color: AppColors.gold, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
