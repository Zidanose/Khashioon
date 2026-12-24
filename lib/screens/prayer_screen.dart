import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/prayer_preset.dart';
import '../services/camera_proximity_adapter.dart';
import '../services/dnd_service.dart';
import '../services/prayer_engine.dart';
import '../services/proximity_adapter.dart';
import '../services/settings_service.dart';
import '../widgets/prayer_posture_icons.dart';

/// شاشة الصلاة: خلفية سوداء خالصة (OLED True Black) تعمل مع مستشعر القرب
/// (مستشعر المكالمات) لإظهار رقم الركعة وأيقونات الركعة والسجدة وتنبيه فوري
/// «السجدة ١ من الركعة ١».
class PrayerScreen extends StatefulWidget {
  const PrayerScreen({
    super.key,
    required this.option,
    required this.settings,
    this.proximityAdapter,
  });

  final PrayerOption option;
  final AppSettings settings;
  final ProximityAdapter? proximityAdapter;

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  late final PrayerEngine _engine;
  CameraProximityAdapter? _ownedCameraAdapter;

  @override
  void initState() {
    super.initState();

    WakelockPlus.enable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // تفعيل الصامت / عدم الإزعاج تلقائياً على أندرويد فور بدء الصلاة
    if (widget.settings.autoDndAndroid) {
      DndService.enablePrayerDnd();
    }

    ProximityAdapter adapter;
    if (widget.proximityAdapter != null) {
      adapter = widget.proximityAdapter!;
    } else if (widget.settings.sensorMode == 'camera') {
      _ownedCameraAdapter = CameraProximityAdapter(
        sensitivity: widget.settings.distanceSensitivity,
      );
      adapter = _ownedCameraAdapter!;
    } else {
      adapter = const HardwareProximityAdapter();
    }

    _engine = PrayerEngine(
      targetRakaat: widget.option.targetRakaat,
      proximityAdapter: adapter,
      debounceDuration: Duration(seconds: widget.settings.debounceSeconds),
      minSujoodHold: Duration(milliseconds: widget.settings.minSujoodHoldMs),
      onSujoodDetected: (_, __) {
        if (widget.settings.hapticFeedback) {
          HapticFeedback.lightImpact();
        }
      },
      onRakahCompleted: () {
        if (widget.settings.hapticFeedback) {
          HapticFeedback.mediumImpact();
        }
      },
    )..start();
  }

  @override
  void dispose() {
    _engine.dispose();
    _ownedCameraAdapter?.dispose();
    // استعادة وضع الهاتف الطبيعي تلقائياً فور إنهاء الصلاة
    if (widget.settings.autoDndAndroid) {
      DndService.restoreDnd();
    }
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _finishPrayer() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.settings.languageCode);
    final numberColor = widget.settings.dimScreen
        ? AppColors.prayerNumberDim
        : AppColors.prayerNumberBright;
    final activeGold =
        widget.settings.dimScreen ? AppColors.goldDim : AppColors.gold;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.trueBlack,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _engine,
            builder: (context, _) {
              final useArabic =
                  strings.isArabic && widget.settings.useArabicDigits;
              final rakahText = formatArabicNumber(
                _engine.currentRakah,
                useArabicDigits: useArabic,
              );
              final isInSujoodNow = _engine.phase == PrayerPhase.inSujood;

              return Column(
                children: [
                  // عنوان الصلاة واضح ومقروء في الأعلى (لمن يدخل الغرفة أيضاً)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              strings.prayerOptionScreenTitle(widget.option),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: widget.settings.dimScreen
                                    ? AppColors.gold
                                    : AppColors.goldSoft,
                                height: 1.2,
                              ),
                            ),
                            if (widget.option.kind != PrayerKind.free) ...[
                              const SizedBox(height: 4),
                              Text(
                                strings.optionKindShortLabel(
                                  widget.option.kind,
                                ),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.goldDim,
                                ),
                              ),
                            ],
                            const SizedBox(height: 4),
                            Text(
                              _engine.isFinalTashahhud
                                  ? strings.finalTashahhudLabel(
                                      _engine.currentRakah,
                                      useArabicDigits:
                                          widget.settings.useArabicDigits,
                                    )
                                  : strings.rakahOfTotal(
                                      current: _engine.currentRakah,
                                      total: widget.option.targetRakaat,
                                      useArabicDigits:
                                          widget.settings.useArabicDigits,
                                    ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: _engine.isFinalTashahhud
                                    ? AppColors.goldSoft
                                    : numberColor.withValues(alpha: 0.78),
                              ),
                            ),
                          ],
                        ),
                        if (_engine.totalSujoodCount > 0)
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: GestureDetector(
                              onLongPress: _engine.undoLastSujood,
                              child: Tooltip(
                                message: strings.undoTooltip,
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Icon(
                                    Icons.undo_rounded,
                                    size: 22,
                                    color: Color(0xFF46544E),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // الوسط: أيقونة الركعة + رقم الركعة الضخم + أيقونتا السجدة الكبيرتان
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              if (_engine.isFinalTashahhud)
                                TashahhudPostureIcon(
                                  size: 86,
                                  color: activeGold,
                                )
                              else
                                RakahPostureIcon(
                                  size: 92,
                                  color: numberColor.withValues(alpha: 0.8),
                                ),
                              const SizedBox(width: 18),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 250),
                                style: TextStyle(
                                  fontSize: 175,
                                  fontWeight: FontWeight.w300,
                                  height: 1.0,
                                  color: _engine.isFinalTashahhud
                                      ? activeGold
                                      : numberColor,
                                ),
                                child: Text(rakahText),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),

                          // أيقونتا السجدة الكبيرتان (السجدة ١ والسجدة ٢)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _SujoodBadge(
                                index: 1,
                                isCompleted: _engine.sujoodInCurrentRakah >= 1,
                                isCurrentActive: isInSujoodNow &&
                                    _engine.sujoodInCurrentRakah == 1,
                                activeColor: activeGold,
                                useArabicDigits: useArabic,
                              ),
                              const SizedBox(width: 22),
                              _SujoodBadge(
                                index: 2,
                                isCompleted: _engine.sujoodInCurrentRakah >= 2,
                                isCurrentActive: isInSujoodNow &&
                                    _engine.sujoodInCurrentRakah == 2,
                                activeColor: activeGold,
                                useArabicDigits: useArabic,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // زر محاكاة السجود (عند تفعيل وضع التجربة)
                  if (widget.settings.simulationMode &&
                      !_engine.isFinalTashahhud)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.goldSoft,
                          side: const BorderSide(color: Color(0xFF2B3530)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _engine.simulateSujood,
                        icon: const Icon(Icons.touch_app_outlined, size: 18),
                        label: Text(strings.simulateSujood),
                      ),
                    ),

                  // زر الإنهاء
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: _engine.isFinalTashahhud
                        ? SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.goldSoft,
                                side: const BorderSide(
                                  color: AppColors.goldDim,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: _finishPrayer,
                              child: Text(
                                strings.finishAccepted,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                        : GestureDetector(
                            onLongPress: _finishPrayer,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFF1F2724),
                                ),
                              ),
                              child: Text(
                                strings.holdToEnd,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF4F5D57),
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SujoodBadge extends StatelessWidget {
  const _SujoodBadge({
    required this.index,
    required this.isCompleted,
    required this.isCurrentActive,
    required this.activeColor,
    required this.useArabicDigits,
  });

  final int index;
  final bool isCompleted;
  final bool isCurrentActive;
  final Color activeColor;
  final bool useArabicDigits;

  @override
  Widget build(BuildContext context) {
    final iconColor = isCompleted ? activeColor : AppColors.sujoodInactive;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: isCurrentActive
            ? activeColor.withValues(alpha: 0.16)
            : isCompleted
                ? activeColor.withValues(alpha: 0.08)
                : const Color(0xFF0A0D0C),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCurrentActive
              ? activeColor
              : isCompleted
                  ? activeColor.withValues(alpha: 0.65)
                  : const Color(0xFF1F2724),
          width: isCurrentActive ? 1.8 : 1.2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SujoodPostureIcon(
            size: 46,
            color: iconColor,
            filled: isCompleted,
          ),
          const SizedBox(height: 6),
          Text(
            formatArabicNumber(index, useArabicDigits: useArabicDigits),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isCompleted ? AppColors.goldSoft : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
