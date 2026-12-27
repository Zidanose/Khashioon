import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../services/adhan_notification_service.dart';
import '../services/prayer_times_service.dart';
import '../services/settings_service.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({
    super.key,
    required this.settingsController,
    required this.prayerTimesController,
  });

  final SettingsController settingsController;
  final PrayerTimesController prayerTimesController;

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();
  final AudioPlayer _previewPlayer = AudioPlayer();
  String? _playingVoiceId;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    _previewPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingVoiceId = null);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _previewPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePreviewVoice(AdhanVoiceOption voice) async {
    if (voice.assetPath == null) return;
    if (_playingVoiceId == voice.id) {
      await _previewPlayer.stop();
      if (mounted) setState(() => _playingVoiceId = null);
      return;
    }
    try {
      await _previewPlayer.stop();
      await _previewPlayer.play(AssetSource(voice.assetPath!));
      if (mounted) setState(() => _playingVoiceId = voice.id);
    } catch (_) {
      if (mounted) setState(() => _playingVoiceId = null);
    }
  }

  Future<void> _showVoicePicker(AppStrings strings) async {
    final isArabic = strings.isArabic;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.emeraldSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.emeraldBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.volume_up_rounded, color: AppColors.gold),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            strings.adhanVoiceTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...kAdhanVoices.map((voice) {
                      final selected = widget.prayerTimesController.voiceId == voice.id;
                      final playing = _playingVoiceId == voice.id;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.emeraldCard : AppColors.emeraldDeep,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected ? AppColors.goldSoft : AppColors.emeraldBorder,
                          ),
                        ),
                        child: ListTile(
                          title: Text(
                            isArabic ? voice.nameAr : voice.nameEn,
                            style: TextStyle(
                              color: selected ? AppColors.goldSoft : AppColors.textPrimary,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 15,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (voice.assetPath != null)
                                IconButton(
                                  tooltip: strings.previewVoiceTooltip,
                                  onPressed: () async {
                                    await _togglePreviewVoice(voice);
                                    setSheetState(() {});
                                  },
                                  icon: Icon(
                                    playing
                                        ? Icons.stop_circle_outlined
                                        : Icons.play_circle_outline_rounded,
                                    color: AppColors.gold,
                                  ),
                                ),
                              if (selected)
                                const Icon(Icons.check_rounded, color: AppColors.goldSoft),
                            ],
                          ),
                          onTap: () async {
                            await widget.prayerTimesController.setAdhanVoice(voice.id);
                            await _reschedule(isArabic);
                            setSheetState(() {});
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    await _previewPlayer.stop();
    if (mounted) setState(() => _playingVoiceId = null);
  }

  Future<void> _reschedule(bool isArabic) async {
    await AdhanNotificationService.scheduleNextDayPrayers(
      controller: widget.prayerTimesController,
      isArabic: isArabic,
    );
  }

  String _formatClock(DateTime dt, {required bool isArabic, required bool useArabicDigits}) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final hStr = formatArabicNumber(hour12, useArabicDigits: isArabic && useArabicDigits);
    final mStr = isArabic && useArabicDigits
        ? min.replaceAllMapped(
            RegExp(r'\d'),
            (m) => formatArabicNumber(int.parse(m.group(0)!), useArabicDigits: true),
          )
        : min;
    final period = dt.hour >= 12
        ? (isArabic ? 'م' : 'PM')
        : (isArabic ? 'ص' : 'AM');
    return '$hStr:$mStr $period';
  }

  String _formatCountdown(Duration d, {required bool isArabic, required bool useArabicDigits}) {
    final totalSec = d.inSeconds < 0 ? 0 : d.inSeconds;
    final h = (totalSec ~/ 3600).toString().padLeft(2, '0');
    final m = ((totalSec % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    final raw = '$h:$m:$s';
    if (!(isArabic && useArabicDigits)) return raw;
    return raw.replaceAllMapped(
      RegExp(r'\d'),
      (m) => formatArabicNumber(int.parse(m.group(0)!), useArabicDigits: true),
    );
  }

  String _prayerTitle(String key, AppStrings strings) {
    switch (key) {
      case 'fajr':
        return strings.prayerName('fajr');
      case 'sunrise':
        return strings.sunriseLabel;
      case 'dhuhr':
        return strings.prayerName('dhuhr');
      case 'asr':
        return strings.prayerName('asr');
      case 'maghrib':
        return strings.prayerName('maghrib');
      case 'isha':
        return strings.prayerName('isha');
      default:
        return key;
    }
  }

  IconData _prayerIcon(String key) {
    switch (key) {
      case 'fajr':
        return Icons.wb_twilight_rounded;
      case 'sunrise':
        return Icons.wb_sunny_outlined;
      case 'dhuhr':
        return Icons.light_mode_rounded;
      case 'asr':
        return Icons.wb_sunny_rounded;
      case 'maghrib':
        return Icons.nights_stay_outlined;
      case 'isha':
        return Icons.dark_mode_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  Future<void> _showCityPicker(AppStrings strings) async {
    final isArabic = strings.isArabic;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.emeraldSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.emeraldBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: Row(
                    children: [
                      const Icon(Icons.location_city_rounded, color: AppColors.gold),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          strings.chooseCityTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: AppColors.emeraldBorder, height: 1),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    itemCount: kPresetCities.length,
                    separatorBuilder: (_, __) => const Divider(
                      color: AppColors.emeraldBorder,
                      height: 1,
                      indent: 20,
                      endIndent: 20,
                    ),
                    itemBuilder: (_, index) {
                      final city = kPresetCities[index];
                      return ListTile(
                        title: Text(
                          isArabic ? city.nameAr : city.nameEn,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          isArabic ? city.nameEn : city.nameAr,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        onTap: () async {
                          Navigator.of(ctx).pop();
                          await widget.prayerTimesController.selectCity(city);
                          await _reschedule(isArabic);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showMethodPicker(AppStrings strings) async {
    final methods = <String, String>{
      'egyptian': strings.isArabic ? 'الهيئة المصرية العامة للمساحة' : 'Egyptian General Authority',
      'umm_al_qura': strings.isArabic ? 'أم القرى (السعودية)' : 'Umm al-Qura (Makkah)',
      'muslim_world_league': strings.isArabic ? 'رابطة العالم الإسلامي' : 'Muslim World League',
      'dubai': strings.isArabic ? 'دبي / الإمارات' : 'Dubai / UAE',
      'kuwait': strings.isArabic ? 'الكويت' : 'Kuwait',
      'qatar': strings.isArabic ? 'قطر' : 'Qatar',
      'turkey': strings.isArabic ? 'تركيا (ديانت)' : 'Turkey (Diyanet)',
      'karachi': strings.isArabic ? 'كراتشي' : 'Karachi',
      'north_america': strings.isArabic ? 'أمريكا الشمالية (ISNA)' : 'North America (ISNA)',
    };

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.emeraldSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.emeraldBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                child: Row(
                  children: [
                    const Icon(Icons.tune_rounded, color: AppColors.gold),
                    const SizedBox(width: 10),
                    Text(
                      strings.calcMethodTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.emeraldBorder, height: 1),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: methods.entries.map((e) {
                    final selected = widget.prayerTimesController.methodKey == e.key;
                    return ListTile(
                      title: Text(
                        e.value,
                        style: TextStyle(
                          color: selected ? AppColors.goldSoft : AppColors.textPrimary,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      trailing: selected
                          ? const Icon(Icons.check_rounded, color: AppColors.gold)
                          : null,
                      onTap: () async {
                        Navigator.of(ctx).pop();
                        await widget.prayerTimesController.setCalculationMethod(e.key);
                        await _reschedule(strings.isArabic);
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final strings = AppStrings(settings.languageCode);
    final isArabic = strings.isArabic;

    return ListenableBuilder(
      listenable: widget.prayerTimesController,
      builder: (context, _) {
        final ptc = widget.prayerTimesController;
        final entries = ptc.entriesForDate(_now);
        final next = ptc.nextPrayer(_now);

        return Scaffold(
          backgroundColor: AppColors.emeraldDeep,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              children: [
                // شريط علوي نظيف
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.tabPrayerTimes,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          GestureDetector(
                            onTap: () => _showCityPicker(strings),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 15,
                                  color: AppColors.goldDim,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  ptc.cityName(isArabic),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 17,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: strings.detectLocationTooltip,
                      onPressed: ptc.locating
                          ? null
                          : () async {
                              final ok = await ptc.detectGpsLocation(isArabic: isArabic);
                              if (ok) await _reschedule(isArabic);
                            },
                      icon: ptc.locating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.gold,
                              ),
                            )
                          : const Icon(Icons.my_location_rounded, color: AppColors.gold),
                    ),
                    IconButton(
                      tooltip: strings.calcMethodTitle,
                      onPressed: () => _showMethodPicker(strings),
                      icon: const Icon(Icons.tune_rounded, color: AppColors.textSecondary),
                    ),
                  ],
                ),

                if (ptc.locationError != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.emeraldCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.emeraldBorder),
                    ),
                    child: Text(
                      ptc.locationError!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // بطاقة الصلاة القادمة والعد التنازلي
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldSurface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.emeraldBorder),
                  ),
                  child: Column(
                    children: [
                      Text(
                        strings.nextPrayerLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _prayerTitle(next.key, strings),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldSoft,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatCountdown(
                          next.remaining,
                          isArabic: isArabic,
                          useArabicDigits: settings.useArabicDigits,
                        ),
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 2,
                          color: AppColors.textPrimary,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatClock(
                          next.time,
                          isArabic: isArabic,
                          useArabicDigits: settings.useArabicDigits,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.goldDim,
                        ),
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _showVoicePicker(strings),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.emeraldBorder),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.volume_up_rounded, size: 19, color: AppColors.gold),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${strings.adhanVoiceTitle}: ${isArabic ? ptc.selectedVoice.nameAr : ptc.selectedVoice.nameEn}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // قائمة المواقيت الخمس + الشروق
                ...entries.map((entry) {
                  final isNext = entry.key == next.key;
                  final enabled = ptc.isAlertEnabled(entry.key);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: isNext ? AppColors.emeraldCard : AppColors.emeraldSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isNext ? AppColors.gold : AppColors.emeraldBorder,
                        width: isNext ? 1.3 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _prayerIcon(entry.key),
                          color: isNext ? AppColors.goldSoft : AppColors.goldDim,
                          size: 22,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            _prayerTitle(entry.key, strings),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
                              color: isNext ? AppColors.goldSoft : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          _formatClock(
                            entry.time,
                            isArabic: isArabic,
                            useArabicDigits: settings.useArabicDigits,
                          ),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isNext ? AppColors.goldSoft : AppColors.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (entry.hasAdhanToggle)
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: strings.adhanAlertTooltip,
                            onPressed: () async {
                              await AdhanNotificationService.requestPermissions();
                              await ptc.toggleAlert(entry.key);
                              await _reschedule(isArabic);
                            },
                            icon: Icon(
                              enabled
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_off_outlined,
                              size: 21,
                              color: enabled ? AppColors.gold : AppColors.textMuted,
                            ),
                          )
                        else
                          const SizedBox(width: 36),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}
