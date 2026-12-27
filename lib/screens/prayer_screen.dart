import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/prayer_preset.dart';
import '../services/dnd_service.dart';
import '../services/hybrid_proximity_adapter.dart';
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
  HybridProximityAdapter? _ownedHybridAdapter;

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
    } else {
      // تشغيل مستشعر المكالمات + الاستشعار عن بُعد معاً تلقائياً
      _ownedHybridAdapter = HybridProximityAdapter(
        sensitivity: widget.settings.distanceSensitivity,
      );
      adapter = _ownedHybridAdapter!;
    }

    _engine = PrayerEngine(
      targetRakaat: widget.option.targetRakaat,
      proximityAdapter: adapter,
      debounceDuration: Duration(seconds: widget.settings.debounceSeconds),
      minSujoodHold: Duration.zero,
      onSujoodDetected: (_, __) {
        if (widget.settings.hapticFeedback) {
          HapticFeedback.heavyImpact();
        }
      },
      onRakahCompleted: () {
        if (widget.settings.hapticFeedback) {
          HapticFeedback.heavyImpact();
          Future<void>.delayed(
            const Duration(milliseconds: 120),
            HapticFeedback.vibrate,
          );
        }
      },
    )..start();
  }

  @override
  void dispose() {
    _engine.dispose();
    _ownedHybridAdapter?.dispose();
    // استعادة وضع الهاتف الطبيعي تلقائياً فور إنهاء الصلاة
    if (widget.settings.autoDndAndroid) {
      DndService.restoreDnd();
    }
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _finishPrayer({bool openAdhkar = false}) {
    Navigator.of(context).pop<bool>(openAdhkar);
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
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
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
                                  fontSize: 19,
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
                                  : _engine.isMiddleTashahhud
                                      ? strings.middleTashahhudLabel(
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
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: _engine.isInTashahhud
                                    ? AppColors.goldSoft
                                    : numberColor.withValues(alpha: 0.85),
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

                  // الوسط: أيقونة الركعة الكبيرة المضيئة + رقم الركعة الضخم + أيقونتا السجدة الكبيرتان
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (_engine.isInTashahhud)
                                  TashahhudPostureIcon(
                                    size: 185,
                                    color: activeGold,
                                  )
                                else
                                  RakahPostureIcon(
                                    size: 195,
                                    color: numberColor,
                                  ),
                                const SizedBox(width: 12),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 250),
                                  style: TextStyle(
                                    fontSize: 185,
                                    fontWeight: FontWeight.w300,
                                    height: 1.0,
                                    color: _engine.isInTashahhud
                                        ? AppColors.goldSoft
                                        : numberColor,
                                  ),
                                  child: Text(rakahText),
                                ),
                              ],
                            ),
                            const SizedBox(height: 28),

                            // بطاقتا السجدة الكبيرتان بوضوح عالٍ وخط كبير
                            Row(
                              children: [
                                Expanded(
                                  child: _SujoodBadge(
                                    index: 1,
                                    label: strings.isArabic
                                        ? 'السجدة ${formatArabicNumber(1, useArabicDigits: useArabic)}'
                                        : 'Sujood 1',
                                    isCompleted:
                                        _engine.sujoodInCurrentRakah >= 1,
                                    isCurrentActive: isInSujoodNow &&
                                        _engine.sujoodInCurrentRakah == 1,
                                    activeColor: activeGold,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _SujoodBadge(
                                    index: 2,
                                    label: strings.isArabic
                                        ? 'السجدة ${formatArabicNumber(2, useArabicDigits: useArabic)}'
                                        : 'Sujood 2',
                                    isCompleted:
                                        _engine.sujoodInCurrentRakah >= 2,
                                    isCurrentActive: isInSujoodNow &&
                                        _engine.sujoodInCurrentRakah == 2,
                                    activeColor: activeGold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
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

                  // زر الإنهاء + زر أذكار ما بعد الصلاة عند إتمام التشهد الأخير
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: _engine.isFinalTashahhud
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.gold,
                                    foregroundColor: AppColors.emeraldDeep,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: () => _finishPrayer(openAdhkar: true),
                                  child: Text(
                                    strings.openAfterPrayerAdhkar,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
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
                                  onPressed: () => _finishPrayer(openAdhkar: false),
                                  child: Text(
                                    strings.finishAccepted,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : GestureDetector(
                            onLongPress: () => _finishPrayer(openAdhkar: false),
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
    required this.label,
    required this.isCompleted,
    required this.isCurrentActive,
    required this.activeColor,
  });

  final int index;
  final String label;
  final bool isCompleted;
  final bool isCurrentActive;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: isCurrentActive
            ? const Color(0xFF1F2327)
            : isCompleted
                ? const Color(0xFF15181B)
                : const Color(0xFF0C0E10),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isCurrentActive
              ? AppColors.goldSoft
              : isCompleted
                  ? AppColors.gold.withValues(alpha: 0.7)
                  : const Color(0xFF23272B),
          width: isCurrentActive ? 2.0 : 1.3,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SujoodPostureIcon(
            size: 76,
            color: isCompleted ? activeColor : AppColors.sujoodInactive,
            filled: isCompleted,
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: isCompleted
                  ? AppColors.goldSoft
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
