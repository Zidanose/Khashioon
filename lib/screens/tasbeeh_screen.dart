import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../services/settings_service.dart';
import '../services/wird_and_stats_service.dart';

class _TasbeehPreset {
  const _TasbeehPreset(this.ar, this.en);
  final String ar;
  final String en;
}

const List<_TasbeehPreset> _kTasbeehPresets = [
  _TasbeehPreset('سبحان الله', 'SubhanAllah'),
  _TasbeehPreset('الحمد لله', 'Alhamdulillah'),
  _TasbeehPreset('الله أكبر', 'Allahu Akbar'),
  _TasbeehPreset('لا إله إلا الله', 'La ilaha illallah'),
  _TasbeehPreset('أستغفر الله', 'Astaghfirullah'),
  _TasbeehPreset('اللهم صلِّ على محمد', 'Allahumma salli ala Muhammad'),
];

class TasbeehScreen extends StatefulWidget {
  const TasbeehScreen({
    super.key,
    required this.settingsController,
    this.wirdController,
  });

  final SettingsController settingsController;
  final WirdAndStatsController? wirdController;

  @override
  State<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends State<TasbeehScreen> {
  static const _kDailyCount = 'tasbeeh_daily_total';
  static const _kDailyDate = 'tasbeeh_daily_date';

  int _selectedPreset = 0;
  int _target = 33; // 0 = مفتوح
  int _count = 0;
  int _dailyTotal = 0;

  @override
  void initState() {
    super.initState();
    _loadDaily();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future<void> _loadDaily() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString(_kDailyDate);
    final today = _todayKey();
    if (savedDate == today) {
      if (mounted) {
        setState(() => _dailyTotal = prefs.getInt(_kDailyCount) ?? 0);
      }
    } else {
      await prefs.setString(_kDailyDate, today);
      await prefs.setInt(_kDailyCount, 0);
    }
  }

  Future<void> _increment() async {
    final haptic = widget.settingsController.settings.hapticFeedback;
    final nextCount = _count + 1;
    final reachedTarget = _target > 0 && nextCount == _target;

    if (haptic) {
      if (reachedTarget) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }

    setState(() {
      _count = (_target > 0 && _count >= _target) ? 1 : nextCount;
      _dailyTotal++;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kDailyDate, _todayKey());
    await prefs.setInt(_kDailyCount, _dailyTotal);
    await widget.wirdController?.recordTasbeeh();
  }

  void _resetCount() {
    setState(() => _count = 0);
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final strings = AppStrings(settings.languageCode);
    final isArabic = strings.isArabic;
    final useArDigits = isArabic && settings.useArabicDigits;
    final preset = _kTasbeehPresets[_selectedPreset];
    final progress = _target > 0 ? (_count / _target).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      backgroundColor: AppColors.emeraldDeep,
      appBar: AppBar(
        title: Text(strings.tasbeehTitle),
        actions: [
          IconButton(
            tooltip: strings.resetLabel,
            onPressed: _resetCount,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // شريط اختيار الذكر
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _kTasbeehPresets.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final p = _kTasbeehPresets[index];
                  final selected = index == _selectedPreset;
                  return ChoiceChip(
                    label: Text(isArabic ? p.ar : p.en),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: AppColors.gold,
                    backgroundColor: AppColors.emeraldSurface,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.emeraldDeep : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                    side: BorderSide(
                      color: selected ? AppColors.gold : AppColors.emeraldBorder,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedPreset = index;
                        _count = 0;
                      });
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 14),

            // اختيار الهدف (33 / 99 / 100 / مفتوح)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [33, 99, 100, 0].map((t) {
                final selected = _target == t;
                final label = t == 0
                    ? strings.openTargetLabel
                    : formatArabicNumber(t, useArabicDigits: useArDigits);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _target = t;
                      _count = 0;
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.emeraldCard : AppColors.emeraldSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? AppColors.goldSoft : AppColors.emeraldBorder,
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected ? AppColors.goldSoft : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            // منطقة اللمس الرئيسية
            Expanded(
              child: GestureDetector(
                onTap: _increment,
                behavior: HitTestBehavior.opaque,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isArabic ? preset.ar : preset.en,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldSoft,
                        ),
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 220,
                              height: 220,
                              child: CircularProgressIndicator(
                                value: _target > 0 ? progress : 1.0,
                                strokeWidth: 5,
                                backgroundColor: AppColors.emeraldSurface,
                                valueColor: AlwaysStoppedAnimation(
                                  _target > 0 ? AppColors.goldSoft : AppColors.emeraldBorder,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  formatArabicNumber(
                                    _count,
                                    useArabicDigits: useArDigits,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 64,
                                    fontWeight: FontWeight.w300,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (_target > 0)
                                  Text(
                                    '/ ${formatArabicNumber(_target, useArabicDigits: useArDigits)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        strings.tapAnywhereToCount,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // مجموع اليوم
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Text(
                '${strings.dailyTasbeehLabel}: ${formatArabicNumber(_dailyTotal, useArabicDigits: useArDigits)}',
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
