import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../services/settings_service.dart';

class _WuduStep {
  const _WuduStep({
    required this.step,
    required this.repeats,
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
    required this.evidenceAr,
    required this.evidenceEn,
    required this.icon,
  });

  final int step;
  final int repeats;
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;
  final String evidenceAr;
  final String evidenceEn;
  final IconData icon;
}

const List<_WuduStep> _kWuduSteps = [
  _WuduStep(
    step: 1,
    repeats: 1,
    titleAr: 'النية والتسمية',
    titleEn: 'Intention & Bismillah',
    descAr: 'تنوي الوضوء بقلبك ثم تقول: «بسم الله».',
    descEn: 'Make intention in your heart, then say "Bismillah".',
    evidenceAr: 'قال ﷺ: «إنما الأعمال بالنيات» (متفق عليه)، وقال ﷺ: «لا وضوء لمن لم يذكر اسم الله عليه» (أبو داود).',
    evidenceEn: 'Prophet ﷺ: "Actions are judged by intentions" (Bukhari & Muslim).',
    icon: Icons.favorite_rounded,
  ),
  _WuduStep(
    step: 2,
    repeats: 3,
    titleAr: 'غسل الكفين',
    titleEn: 'Wash Both Hands',
    descAr: 'اغسل كفيك إلى الرسغين ثلاث مرات مع تخليل الأصابع.',
    descEn: 'Wash both hands to the wrists three times, rubbing between fingers.',
    evidenceAr: 'حديث عثمان رضي الله عنه في صفة وضوء النبي ﷺ: «فغسل كفيه ثلاث مرات» (متفق عليه).',
    evidenceEn: 'Hadith of Uthman (RA): "He washed his hands three times" (Bukhari & Muslim).',
    icon: Icons.clean_hands_rounded,
  ),
  _WuduStep(
    step: 3,
    repeats: 3,
    titleAr: 'المضمضة والاستنشاق',
    titleEn: 'Rinse Mouth & Nose',
    descAr: 'تمضمض واستنشق الماء ثم استنثره باليسرى ثلاث مرات.',
    descEn: 'Rinse mouth and sniff water into the nose, then blow out gently (3x).',
    evidenceAr: 'حديث عثمان رضي الله عنه: «ثم تمضمض واستنشق واستنثر» (متفق عليه).',
    evidenceEn: 'Hadith of Uthman (RA): "Then he rinsed his mouth and nose" (Bukhari & Muslim).',
    icon: Icons.water_drop_rounded,
  ),
  _WuduStep(
    step: 4,
    repeats: 3,
    titleAr: 'غسل الوجه',
    titleEn: 'Wash Face',
    descAr: 'اغسل وجهك كاملاً من منبت الشعر إلى الذقن ومن الأذن للأذن ثلاثاً.',
    descEn: 'Wash entire face from hairline to chin and ear to ear three times.',
    evidenceAr: 'قال تعالى: ﴿إِذَا قُمْتُمْ إِلَى الصَّلَاةِ فَاغْسِلُوا وُجُوهَكُمْ﴾ (المائدة: 6).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6): "Wash your faces..."',
    icon: Icons.face_retouching_natural_rounded,
  ),
  _WuduStep(
    step: 5,
    repeats: 3,
    titleAr: 'غسل اليدين إلى المرفقين',
    titleEn: 'Wash Arms to Elbows',
    descAr: 'اغسل اليمنى من الأصابع مع المرفق ثلاثاً، ثم اليسرى كذلك.',
    descEn: 'Wash right arm including elbow (3x), then left arm (3x).',
    evidenceAr: 'قال تعالى: ﴿وَأَيْدِيَكُمْ إِلَى الْمَرَافِقِ﴾ (المائدة: 6).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6): "...and your forearms to the elbows."',
    icon: Icons.back_hand_rounded,
  ),
  _WuduStep(
    step: 6,
    repeats: 1,
    titleAr: 'مسح الرأس والأذنين',
    titleEn: 'Wipe Head & Ears',
    descAr: 'امسح رأسك مرة واحدة مقبلاً ومدبراً ثم امسح أذنيك ظاهراً وباطناً.',
    descEn: 'Wipe head once front-to-back and back-to-front, then wipe ears.',
    evidenceAr: 'قال تعالى: ﴿وَامْسَحُوا بِرُءُوسِكُمْ﴾، وحديث عبد الله بن زيد (متفق عليه).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6): "...and wipe over your heads."',
    icon: Icons.waves_rounded,
  ),
  _WuduStep(
    step: 7,
    repeats: 3,
    titleAr: 'غسل الرجلين إلى الكعبين',
    titleEn: 'Wash Feet to Ankles',
    descAr: 'اغسل الرجل اليمنى إلى الكعبين ثلاثاً مع تخليل الأصابع، ثم اليسرى.',
    descEn: 'Wash right foot up to ankles (3x), then left foot (3x).',
    evidenceAr: 'قال تعالى: ﴿وَأَرْجُلَكُمْ إِلَى الْكَعْبَيْنِ﴾ (المائدة: 6).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6): "...and wash your feet to the ankles."',
    icon: Icons.directions_walk_rounded,
  ),
  _WuduStep(
    step: 8,
    repeats: 1,
    titleAr: 'الدعاء بعد الوضوء',
    titleEn: 'Supplication After Wudu',
    descAr: '«أشهد أن لا إله إلا الله وحده لا شريك له، وأشهد أن محمداً عبده ورسوله. اللهم اجعلني من التوابين واجعلني من المتطهرين».',
    descEn: 'Recite the Shahadah and ask Allah to make you among the purified.',
    evidenceAr: 'رواه مسلم: «إلا فُتحت له أبواب الجنة الثمانية يدخل من أيها شاء».',
    evidenceEn: 'Sahih Muslim: All eight gates of Paradise are opened for them.',
    icon: Icons.auto_awesome_rounded,
  ),
];

/// دليل الوضوء التفاعلي المتحرك: موجات ماء متحركة، عدّاد لمسي للغسلات (١/٣ → ٣/٣)،
/// انتقال تلقائي بين الخطوات، وإظهار الدليل الشرعي بلمسة.
class WuduGuideScreen extends StatefulWidget {
  const WuduGuideScreen({
    super.key,
    required this.settingsController,
  });

  final SettingsController settingsController;

  @override
  State<WuduGuideScreen> createState() => _WuduGuideScreenState();
}

class _WuduGuideScreenState extends State<WuduGuideScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rippleCtrl;
  int _index = 0;
  int _doneRepeats = 0;
  bool _showEvidence = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _rippleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _rippleCtrl.dispose();
    super.dispose();
  }

  void _tapWash() {
    if (_finished) return;
    final step = _kWuduSteps[_index];
    if (widget.settingsController.settings.hapticFeedback) {
      HapticFeedback.lightImpact();
    }
    setState(() {
      _doneRepeats++;
      if (_doneRepeats >= step.repeats) {
        if (_index < _kWuduSteps.length - 1) {
          _index++;
          _doneRepeats = 0;
          _showEvidence = false;
        } else {
          _finished = true;
        }
      }
    });
  }

  void _reset() {
    setState(() {
      _index = 0;
      _doneRepeats = 0;
      _showEvidence = false;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final isArabic = settings.languageCode == 'ar';
    final useArDigits = isArabic && settings.useArabicDigits;
    final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);
    final step = _kWuduSteps[_index];

    return Scaffold(
      backgroundColor: AppColors.emeraldDeep,
      appBar: AppBar(
        title: Text(isArabic ? 'الوضوء التفاعلي' : 'Interactive Wudu'),
        actions: [
          IconButton(
            onPressed: _reset,
            icon: const Icon(Icons.refresh_rounded, color: AppColors.gold),
          ),
        ],
      ),
      body: SafeArea(
        child: _finished
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified_rounded, size: 74, color: AppColors.goldSoft),
                      const SizedBox(height: 16),
                      Text(
                        isArabic
                            ? 'تقبّل الله وضوءك وصلاتك'
                            : 'May Allah accept your Wudu & Prayer',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.goldSoft,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.emeraldDeep,
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _reset,
                        child: Text(
                          isArabic ? 'إعادة التدريب' : 'Practice Again',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  children: [
                    // شريط خطوات تفاعلي
                    Row(
                      children: List.generate(_kWuduSteps.length, (i) {
                        final active = i == _index;
                        final passed = i < _index;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _index = i;
                              _doneRepeats = 0;
                              _showEvidence = false;
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              height: active ? 7 : 5,
                              margin: const EdgeInsets.symmetric(horizontal: 2.5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: active
                                    ? AppColors.goldSoft
                                    : passed
                                        ? AppColors.gold
                                        : AppColors.emeraldBorder,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 14),

                    Text(
                      isArabic
                          ? 'الخطوة ${f(step.step)} من ${f(_kWuduSteps.length)}'
                          : 'Step ${step.step} of ${_kWuduSteps.length}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.goldDim,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isArabic ? step.titleAr : step.titleEn,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.goldSoft,
                      ),
                    ),

                    const Spacer(),

                    // الشكل التفاعلي المتحرك بموجات الماء
                    GestureDetector(
                      onTap: _tapWash,
                      child: SizedBox(
                        width: 210,
                        height: 210,
                        child: AnimatedBuilder(
                          animation: _rippleCtrl,
                          builder: (_, __) {
                            return CustomPaint(
                              painter: _WaterRipplePainter(progress: _rippleCtrl.value),
                              child: Center(
                                child: Transform.translate(
                                  offset: Offset(
                                    0,
                                    math.sin(_rippleCtrl.value * 2 * math.pi) * 5,
                                  ),
                                  child: Container(
                                    width: 112,
                                    height: 112,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.emeraldCard,
                                      border: Border.all(color: AppColors.gold, width: 2),
                                    ),
                                    child: Icon(
                                      step.icon,
                                      size: 52,
                                      color: AppColors.goldSoft,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // دوائر عدّ الغسلات (١ / ٢ / ٣)
                    if (step.repeats > 1)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(step.repeats, (i) {
                          final filled = i < _doneRepeats;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 34,
                            height: 34,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: filled ? AppColors.gold : AppColors.emeraldSurface,
                              border: Border.all(
                                color: filled ? AppColors.goldSoft : AppColors.emeraldBorder,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              f(i + 1),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: filled ? AppColors.emeraldDeep : AppColors.textSecondary,
                              ),
                            ),
                          );
                        }),
                      ),

                    const SizedBox(height: 16),

                    Text(
                      isArabic ? step.descAr : step.descEn,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.65,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // زر إظهار/إخفاء الدليل الشرعي
                    TextButton.icon(
                      onPressed: () => setState(() => _showEvidence = !_showEvidence),
                      icon: Icon(
                        _showEvidence ? Icons.expand_less_rounded : Icons.menu_book_outlined,
                        size: 18,
                        color: AppColors.gold,
                      ),
                      label: Text(
                        isArabic ? 'الدليل من القرآن والسنة' : 'Quran & Hadith Evidence',
                        style: const TextStyle(color: AppColors.goldSoft, fontSize: 13),
                      ),
                    ),
                    if (_showEvidence)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.emeraldBorder),
                        ),
                        child: Text(
                          isArabic ? step.evidenceAr : step.evidenceEn,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.55,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),

                    const Spacer(),

                    // زر التنفيذ التفاعلي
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
                        onPressed: _tapWash,
                        child: Text(
                          step.repeats > 1
                              ? (isArabic
                                  ? 'اضغط بعد كل غسلة (${f(_doneRepeats)} / ${f(step.repeats)})'
                                  : 'Tap per wash (${_doneRepeats} / ${step.repeats})')
                              : (isArabic ? 'تم — الخطوة التالية' : 'Done — Next Step'),
                          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _WaterRipplePainter extends CustomPainter {
  const _WaterRipplePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 3; i++) {
      final p = (progress + i / 3) % 1.0;
      final radius = 56 + p * 46;
      final opacity = (1.0 - p) * 0.45;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = AppColors.gold.withValues(alpha: opacity);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WaterRipplePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
