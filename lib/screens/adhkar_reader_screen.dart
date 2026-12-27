import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/adhkar_data.dart';
import '../services/adhkar_voice_service.dart';
import '../services/settings_service.dart';
import '../services/wird_and_stats_service.dart';

class AdhkarReaderScreen extends StatefulWidget {
  const AdhkarReaderScreen({
    super.key,
    required this.category,
    required this.settingsController,
    this.wirdController,
  });

  final AdhkarCategory category;
  final SettingsController settingsController;
  final WirdAndStatsController? wirdController;

  @override
  State<AdhkarReaderScreen> createState() => _AdhkarReaderScreenState();
}

class _AdhkarReaderScreenState extends State<AdhkarReaderScreen> {
  late final List<DhikrItem> _items;
  late final List<int> _counts;
  final AdhkarVoiceController _voice = AdhkarVoiceController();

  int _currentIndex = 0;
  bool _completedAll = false;

  @override
  void initState() {
    super.initState();
    _items = adhkarForCategory(widget.category);
    _counts = List<int>.filled(_items.length, 0);
  }

  @override
  void dispose() {
    _voice.dispose();
    super.dispose();
  }

  DhikrItem get _currentItem => _items[_currentIndex];
  int get _currentCount => _counts[_currentIndex];

  Future<void> _incrementCurrent() async {
    if (_completedAll) return;
    final haptic = widget.settingsController.settings.hapticFeedback;
    if (haptic) HapticFeedback.lightImpact();

    setState(() {
      _counts[_currentIndex]++;
      if (_counts[_currentIndex] >= _currentItem.count) {
        if (_currentIndex < _items.length - 1) {
          _currentIndex++;
        } else {
          _completedAll = true;
        }
      }
    });

    if (_completedAll) {
      if (haptic) HapticFeedback.mediumImpact();
      await widget.wirdController?.recordAdhkarSessionCompleted();
      await _voice.stop();
    }
  }

  void _goPrev() {
    if (_currentIndex > 0) {
      _voice.stop();
      setState(() {
        _completedAll = false;
        _currentIndex--;
      });
    }
  }

  void _goNext() {
    if (_currentIndex < _items.length - 1) {
      _voice.stop();
      setState(() {
        _completedAll = false;
        _currentIndex++;
      });
    }
  }

  void _resetAll() {
    _voice.stop();
    setState(() {
      for (var i = 0; i < _counts.length; i++) {
        _counts[i] = 0;
      }
      _currentIndex = 0;
      _completedAll = false;
    });
  }

  Future<void> _toggleVoice(bool isArabic) async {
    if (_voice.isPlaying) {
      await _voice.stop();
      return;
    }
    if (_completedAll) _resetAll();
    await _voice.start(
      getCurrentItem: () => _completedAll ? null : _items[_currentIndex],
      isFirstRepetitionOfCurrent: () => _counts[_currentIndex] == 0,
      onStepComplete: _incrementCurrent,
      isArabic: isArabic,
    );
  }

  String _categoryTitle(AppStrings strings) {
    switch (widget.category) {
      case AdhkarCategory.afterPrayer:
        return strings.adhkarAfterPrayer;
      case AdhkarCategory.morning:
        return strings.adhkarMorning;
      case AdhkarCategory.evening:
        return strings.adhkarEvening;
      case AdhkarCategory.sleep:
        return strings.adhkarSleep;
    }
  }

  void _showAudioSettingsSheet(AppStrings strings) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.emeraldSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return ListenableBuilder(
          listenable: _voice,
          builder: (_, __) {
            final isArabic = strings.isArabic;
            final useArDigits = widget.settingsController.settings.useArabicDigits;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.emeraldBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      strings.voiceSettingsTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // اختيار وضع الترديد: فاصل زمني أو استماع ذكي
                    Row(
                      children: [
                        Expanded(
                          child: _ModeChoiceCard(
                            title: strings.modeTimedPause,
                            subtitle: strings.modeTimedPauseSub,
                            icon: Icons.timer_outlined,
                            selected: _voice.mode == AdhkarAdvanceMode.timedPause,
                            onTap: () => _voice.setMode(AdhkarAdvanceMode.timedPause),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _ModeChoiceCard(
                            title: strings.modeSmartListen,
                            subtitle: strings.modeSmartListenSub,
                            icon: Icons.mic_none_rounded,
                            selected: _voice.mode == AdhkarAdvanceMode.smartListen,
                            onTap: () => _voice.setMode(AdhkarAdvanceMode.smartListen),
                          ),
                        ),
                      ],
                    ),
                    if (_voice.mode == AdhkarAdvanceMode.timedPause) ...[
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            strings.pauseIntervalLabel,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            strings.secondsLabel(
                              _voice.pauseSeconds,
                              useArabicDigits: useArDigits,
                            ),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldSoft,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _voice.pauseSeconds.toDouble(),
                        min: 3,
                        max: 15,
                        divisions: 12,
                        onChanged: (v) => _voice.setPauseSeconds(v.round()),
                      ),
                    ],
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        strings.announceCountLabel,
                        style: const TextStyle(
                          fontSize: 14.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        isArabic
                            ? 'ينطق العدد قبل الذكر (مثل: «تُقال ثلاث مرات»)'
                            : 'Announces repetition count before reading',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      value: _voice.announceCount,
                      onChanged: _voice.setAnnounceCount,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final strings = AppStrings(settings.languageCode);
    final isArabic = strings.isArabic;
    final useArDigits = isArabic && settings.useArabicDigits;

    return Scaffold(
      backgroundColor: AppColors.emeraldDeep,
      appBar: AppBar(
        title: Text(_categoryTitle(strings)),
        actions: [
          IconButton(
            tooltip: strings.voiceSettingsTitle,
            onPressed: () => _showAudioSettingsSheet(strings),
            icon: const Icon(Icons.tune_rounded, color: AppColors.gold),
          ),
          IconButton(
            tooltip: strings.resetLabel,
            onPressed: _resetAll,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
          ),
        ],
      ),
      body: SafeArea(
        child: _completedAll
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 68,
                        color: AppColors.goldSoft,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        strings.adhkarCompletedTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldSoft,
                        ),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.goldSoft,
                          side: const BorderSide(color: AppColors.emeraldBorder),
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _resetAll,
                        child: Text(strings.readAgainLabel),
                      ),
                    ],
                  ),
                ),
              )
            : ListenableBuilder(
                listenable: _voice,
                builder: (context, _) {
                  final item = _currentItem;
                  final remaining = (item.count - _currentCount).clamp(0, item.count);
                  final progress = item.count > 0 ? _currentCount / item.count : 0.0;

                  return Column(
                    children: [
                      // مؤشر التقدم العلوي
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (_currentIndex + 1) / _items.length,
                            minHeight: 3,
                            backgroundColor: AppColors.emeraldSurface,
                            valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                          ),
                        ),
                      ),

                      // شريط حالة القراءة الصوتية / الترديد
                      if (_voice.isPlaying || _voice.statusNote != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldSurface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _voice.phase == VoiceRecitationPhase.listeningToUser
                                    ? AppColors.goldSoft
                                    : AppColors.emeraldBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _voice.phase == VoiceRecitationPhase.speaking
                                      ? Icons.volume_up_rounded
                                      : _voice.phase == VoiceRecitationPhase.listeningToUser
                                          ? Icons.mic_rounded
                                          : Icons.hourglass_bottom_rounded,
                                  size: 18,
                                  color: AppColors.goldSoft,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _voice.statusNote ??
                                        _phaseStatusText(strings, useArDigits),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // بطاقة الذكر
                      Expanded(
                        child: GestureDetector(
                          onTap: _incrementCurrent,
                          behavior: HitTestBehavior.opaque,
                          child: Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (item.sourceAr.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.emeraldSurface,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: AppColors.emeraldBorder),
                                      ),
                                      child: Text(
                                        isArabic ? item.sourceAr : item.sourceEn,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.goldDim,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 22),
                                  Text(
                                    item.textAr,
                                    textAlign: TextAlign.center,
                                    textDirection: TextDirection.rtl,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      height: 1.9,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  if (!isArabic) ...[
                                    const SizedBox(height: 16),
                                    Text(
                                      item.translationEn,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        height: 1.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // التحكم السفلي: السابق • عدّاد التكرار • التالي + تشغيل القراءة الصوتية
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  onPressed: _currentIndex > 0 ? _goPrev : null,
                                  icon: Icon(
                                    isArabic
                                        ? Icons.arrow_forward_ios_rounded
                                        : Icons.arrow_back_ios_rounded,
                                    color: _currentIndex > 0
                                        ? AppColors.gold
                                        : AppColors.emeraldBorder,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _incrementCurrent,
                                  child: SizedBox(
                                    width: 92,
                                    height: 92,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        SizedBox(
                                          width: 92,
                                          height: 92,
                                          child: CircularProgressIndicator(
                                            value: progress,
                                            strokeWidth: 4,
                                            backgroundColor: AppColors.emeraldSurface,
                                            valueColor: const AlwaysStoppedAnimation(
                                              AppColors.goldSoft,
                                            ),
                                          ),
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              formatArabicNumber(
                                                remaining,
                                                useArabicDigits: useArDigits,
                                              ),
                                              style: const TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.goldSoft,
                                              ),
                                            ),
                                            Text(
                                              strings.remainingLabel,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed:
                                      _currentIndex < _items.length - 1 ? _goNext : null,
                                  icon: Icon(
                                    isArabic
                                        ? Icons.arrow_back_ios_rounded
                                        : Icons.arrow_forward_ios_rounded,
                                    color: _currentIndex < _items.length - 1
                                        ? AppColors.gold
                                        : AppColors.emeraldBorder,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 50,
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _voice.isPlaying
                                            ? AppColors.emeraldCard
                                            : AppColors.gold,
                                        foregroundColor: _voice.isPlaying
                                            ? AppColors.goldSoft
                                            : AppColors.emeraldDeep,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                          side: _voice.isPlaying
                                              ? const BorderSide(color: AppColors.goldDim)
                                              : BorderSide.none,
                                        ),
                                      ),
                                      onPressed: () => _toggleVoice(isArabic),
                                      icon: Icon(
                                        _voice.isPlaying
                                            ? Icons.stop_rounded
                                            : Icons.record_voice_over_rounded,
                                        size: 20,
                                      ),
                                      label: Text(
                                        _voice.isPlaying
                                            ? strings.stopRecitationLabel
                                            : strings.startRecitationLabel,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  height: 50,
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.gold,
                                      side: const BorderSide(color: AppColors.emeraldBorder),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    onPressed: () => _showAudioSettingsSheet(strings),
                                    icon: Icon(
                                      _voice.mode == AdhkarAdvanceMode.smartListen
                                          ? Icons.mic_none_rounded
                                          : Icons.timer_outlined,
                                      size: 19,
                                    ),
                                    label: Text(
                                      _voice.mode == AdhkarAdvanceMode.smartListen
                                          ? strings.shortSmartListen
                                          : '${formatArabicNumber(_voice.pauseSeconds, useArabicDigits: useArDigits)}${isArabic ? 'ث' : 's'}',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  String _phaseStatusText(AppStrings strings, bool useArDigits) {
    switch (_voice.phase) {
      case VoiceRecitationPhase.speaking:
        return strings.voiceSpeakingNow;
      case VoiceRecitationPhase.listeningToUser:
        return strings.voiceListeningNow;
      case VoiceRecitationPhase.waitingForRepeat:
        final sec = formatArabicNumber(
          _voice.countdownRemaining,
          useArabicDigits: useArDigits,
        );
        return strings.voiceRepeatCountdown(sec);
      case VoiceRecitationPhase.idle:
        return '';
    }
  }
}

class _ModeChoiceCard extends StatelessWidget {
  const _ModeChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.emeraldCard : AppColors.emeraldDeep,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.goldSoft : AppColors.emeraldBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 22,
              color: selected ? AppColors.goldSoft : AppColors.textSecondary,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.goldSoft : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
