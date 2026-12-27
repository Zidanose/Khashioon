import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../services/settings_service.dart';

enum _WuduRuling { fard, sunnah }

class _WuduStep {
  const _WuduStep({
    required this.step,
    required this.repeats,
    required this.ruling,
    required this.assetPath,
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
    required this.evidenceAr,
    required this.evidenceEn,
  });

  final int step;
  final int repeats;
  final _WuduRuling ruling;
  final String assetPath;
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;
  final String evidenceAr;
  final String evidenceEn;
}

const List<_WuduStep> _kWuduSteps = [
  _WuduStep(
    step: 1,
    repeats: 3,
    ruling: _WuduRuling.sunnah,
    assetPath: 'assets/images/wudu/step_1.jpg',
    titleAr: 'النية والتسمية وغسل الكفين',
    titleEn: 'Intention, Bismillah & Hands',
    descAr: 'تنوي الوضوء بقلبك (فرض)، وتقول «بسم الله»، ثم تغسل كفيك إلى الرسغين ثلاث مرات مع تخليل الأصابع.',
    descEn: 'Make intention in your heart (Fard), say "Bismillah", and wash both hands to the wrists 3 times.',
    evidenceAr: 'قال ﷺ: «إنما الأعمال بالنيات»، وحديث عثمان رضي الله عنه: «فغسل كفيه ثلاث مرات» (متفق عليه).',
    evidenceEn: 'Hadith of Uthman (RA): "He washed his hands three times" (Bukhari & Muslim).',
  ),
  _WuduStep(
    step: 2,
    repeats: 3,
    ruling: _WuduRuling.sunnah,
    assetPath: 'assets/images/wudu/step_2.jpg',
    titleAr: 'المضمضة والاستنشاق والاستنثار',
    titleEn: 'Rinse Mouth & Nose',
    descAr: 'تتمضمض بالماء ثم تستنشق باليمنى وتستنثر باليسرى ثلاث مرات (يُستحب المبالغة لغير الصائم).',
    descEn: 'Rinse mouth and sniff water into the nose with the right hand, then blow out with the left (3x).',
    evidenceAr: 'حديث عثمان رضي الله عنه: «ثم تمضمض واستنشق واستنثر» (متفق عليه).',
    evidenceEn: 'Hadith of Uthman (RA): "Then he rinsed his mouth and nose" (Bukhari & Muslim).',
  ),
  _WuduStep(
    step: 3,
    repeats: 3,
    ruling: _WuduRuling.fard,
    assetPath: 'assets/images/wudu/step_3.jpg',
    titleAr: 'غسل الوجه كاملاً',
    titleEn: 'Wash Entire Face',
    descAr: 'تغسل وجهك من منبت شعر الرأس إلى أسفل الذقن، ومن الأذن إلى الأذن (الغسلة الأولى فرض، والثانية والثالثة سُنّة).',
    descEn: 'Wash from hairline to chin and ear to ear (1st wash is Fard, 2nd & 3rd are Sunnah).',
    evidenceAr: 'قال تعالى: ﴿إِذَا قُمْتُمْ إِلَى الصَّلَاةِ فَاغْسِلُوا وُجُوهَكُمْ﴾ (المائدة: 6).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6): "Wash your faces..."',
  ),
  _WuduStep(
    step: 4,
    repeats: 3,
    ruling: _WuduRuling.fard,
    assetPath: 'assets/images/wudu/step_4.jpg',
    titleAr: 'غسل اليدين إلى المرفقين',
    titleEn: 'Wash Arms to Elbows',
    descAr: 'تبدأ باليمنى من أطراف الأصابع مع إدخال المرفقين ثلاث مرات، ثم اليسرى كذلك.',
    descEn: 'Start with the right arm from fingertips including the elbow (3x), then the left arm (3x).',
    evidenceAr: 'قال تعالى: ﴿وَأَيْدِيَكُمْ إِلَى الْمَرَافِقِ﴾ (المائدة: 6).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6): "...and your forearms to the elbows."',
  ),
  _WuduStep(
    step: 5,
    repeats: 1,
    ruling: _WuduRuling.fard,
    assetPath: 'assets/images/wudu/step_5.jpg',
    titleAr: 'مسح الرأس مرة واحدة',
    titleEn: 'Wipe Head Once',
    descAr: 'تمسح رأسك بيدين مبللتين من مقدّم الرأس إلى القفا ثم تعيدهما إلى المقدّم مرة واحدة.',
    descEn: 'Wipe both wet hands over your head from front to back and back to front once.',
    evidenceAr: 'قال تعالى: ﴿وَامْسَحُوا بِرُءُوسِكُمْ﴾، وحديث عبد الله بن زيد (متفق عليه).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6): "...and wipe over your heads."',
  ),
  _WuduStep(
    step: 6,
    repeats: 1,
    ruling: _WuduRuling.sunnah,
    assetPath: 'assets/images/wudu/step_6.jpg',
    titleAr: 'مسح الأذنين مرة واحدة',
    titleEn: 'Wipe Both Ears Once',
    descAr: 'تمسح داخل الأذنين بالسبابتين وخلفهما بالإبهامين ببقية ماء مسح الرأس مرة واحدة.',
    descEn: 'Wipe inside the ears with index fingers and behind them with thumbs once.',
    evidenceAr: 'حديث ابن عباس رضي الله عنهما: «ومسح برأسه وأذنيه، ظاهرهما وباطنهما» (الترمذي وصححه).',
    evidenceEn: 'Hadith of Ibn Abbas (RA): He wiped his head and ears, inside and out.',
  ),
  _WuduStep(
    step: 7,
    repeats: 3,
    ruling: _WuduRuling.fard,
    assetPath: 'assets/images/wudu/step_7.jpg',
    titleAr: 'غسل الرجلين إلى الكعبين',
    titleEn: 'Wash Feet to Ankles',
    descAr: 'تغسل الرجل اليمنى إلى الكعبين مع تخليل ما بين الأصابع ثلاث مرات، ثم اليسرى كذلك.',
    descEn: 'Wash the right foot including the ankle and between toes (3x), then the left foot (3x).',
    evidenceAr: 'قال تعالى: ﴿وَأَرْجُلَكُمْ إِلَى الْكَعْبَيْنِ﴾ (المائدة: 6).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6): "...and wash your feet to the ankles."',
  ),
  _WuduStep(
    step: 8,
    repeats: 1,
    ruling: _WuduRuling.sunnah,
    assetPath: 'assets/images/wudu/step_8.jpg',
    titleAr: 'الدعاء بعد الوضوء',
    titleEn: 'Dua After Wudu',
    descAr: '«أشهد أن لا إله إلا الله وحده لا شريك له، وأشهد أن محمداً عبده ورسوله، اللهم اجعلني من التوابين واجعلني من المتطهرين».',
    descEn: 'Recite the Shahadah and ask Allah to make you among the repentant and purified.',
    evidenceAr: 'رواه مسلم: «إلا فُتحت له أبواب الجنة الثمانية يدخل من أيها شاء».',
    evidenceEn: 'Sahih Muslim: All eight gates of Paradise are opened for whoever says this.',
  ),
];

/// دليل الوضوء المصور التفاعلي المتحرك + تفصيل كامل لفرائض وسنن الوضوء.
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
  late final PageController _pageCtrl;
  late final AnimationController _animCtrl;
  int _selectedTab = 0; // 0 = الخطوات المصورة، 1 = الفرائض والسنن
  int _index = 0;
  int _doneRepeats = 0;
  bool _showEvidence = false;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController(viewportFraction: 0.92);
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  void _tapWash() {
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
          _pageCtrl.animateToPage(
            _index,
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutCubic,
          );
        } else {
          _doneRepeats = step.repeats;
        }
      }
    });
  }

  void _reset() {
    setState(() {
      _index = 0;
      _doneRepeats = 0;
      _showEvidence = false;
    });
    if (_pageCtrl.hasClients) {
      _pageCtrl.animateToPage(
        0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final isArabic = settings.languageCode == 'ar';
    final useArDigits = isArabic && settings.useArabicDigits;
    final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);

    return Scaffold(
      backgroundColor: AppColors.emeraldDeep,
      appBar: AppBar(
        title: Text(isArabic ? 'كيف تتوضأ بطريقة صحيحة' : 'How to Perform Wudu'),
        actions: [
          if (_selectedTab == 0)
            IconButton(
              onPressed: _reset,
              icon: const Icon(Icons.refresh_rounded, color: AppColors.gold),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // تبويب علوي نظيف: الخطوات المصورة المتحركة | الفرائض والسنن
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.emeraldSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.emeraldBorder),
                ),
                child: Row(
                  children: [
                    _TopModeButton(
                      label: isArabic ? 'الخطوات المصورة' : 'Illustrated Steps',
                      icon: Icons.auto_stories_rounded,
                      selected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
                    _TopModeButton(
                      label: isArabic ? 'الفرائض والسنن' : 'Fard & Sunnah',
                      icon: Icons.checklist_rounded,
                      selected: _selectedTab == 1,
                      onTap: () => setState(() => _selectedTab = 1),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: _selectedTab == 0
                  ? _buildIllustratedFlow(isArabic, f)
                  : _buildFardSunnahBreakdown(isArabic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIllustratedFlow(bool isArabic, String Function(int) f) {
    final current = _kWuduSteps[_index];

    return Column(
      children: [
        // شريط الخطوات 1..8
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: List.generate(_kWuduSteps.length, (i) {
              final active = i == _index;
              final passed = i < _index;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _index = i;
                      _doneRepeats = 0;
                      _showEvidence = false;
                    });
                    _pageCtrl.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: active ? 7 : 5,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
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
        ),

        const SizedBox(height: 12),

        // بطاقات مصورة منزلقة بأنيميشن ناعم
        Expanded(
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: _kWuduSteps.length,
            onPageChanged: (i) {
              setState(() {
                _index = i;
                _doneRepeats = 0;
                _showEvidence = false;
              });
            },
            itemBuilder: (_, idx) {
              final s = _kWuduSteps[idx];
              final isFard = s.ruling == _WuduRuling.fard;

              return AnimatedBuilder(
                animation: _animCtrl,
                builder: (_, __) {
                  final bob = math.sin(_animCtrl.value * 2 * math.pi) * 3.0;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF6EB),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: isFard ? AppColors.gold : const Color(0xFF2B6F56),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      child: Column(
                        children: [
                          // رقم الخطوة + شارة فرض / سُنّة
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF0D261E),
                                  border: Border.all(color: AppColors.gold, width: 1.5),
                                ),
                                child: Text(
                                  f(s.step),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.goldSoft,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: isFard
                                      ? const Color(0xFF0D261E)
                                      : const Color(0xFFE7F3EE),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isFard ? AppColors.gold : const Color(0xFF2B6F56),
                                  ),
                                ),
                                child: Text(
                                  isFard
                                      ? (isArabic ? 'فرض (ركن واجب)' : 'Fard (Obligatory)')
                                      : (isArabic ? 'سُنّة نبوية' : 'Sunnah'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: isFard
                                        ? AppColors.goldSoft
                                        : const Color(0xFF134535),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // الصورة المرسومة مع حركة عائمة ناعمة وبريق ماء
                          GestureDetector(
                            onTap: _tapWash,
                            child: Transform.translate(
                              offset: Offset(0, bob),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.asset(
                                  s.assetPath,
                                  height: 225,
                                  width: 225,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            isArabic ? s.titleAr : s.titleEn,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0D261E),
                            ),
                          ),

                          if (s.repeats > 1) ...[
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(s.repeats, (rIdx) {
                                final filled = idx == _index && rIdx < _doneRepeats;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 30,
                                  height: 30,
                                  margin: const EdgeInsets.symmetric(horizontal: 5),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: filled
                                        ? const Color(0xFF0D261E)
                                        : const Color(0xFFEDE3CC),
                                    border: Border.all(
                                      color: filled ? AppColors.gold : const Color(0xFFC4B38D),
                                    ),
                                  ),
                                  child: Text(
                                    f(rIdx + 1),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: filled
                                          ? AppColors.goldSoft
                                          : const Color(0xFF4A4232),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],

                          const SizedBox(height: 10),

                          Text(
                            isArabic ? s.descAr : s.descEn,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14.5,
                              height: 1.6,
                              color: Color(0xFF2B2720),
                            ),
                          ),

                          const SizedBox(height: 6),

                          TextButton.icon(
                            onPressed: () => setState(() => _showEvidence = !_showEvidence),
                            icon: Icon(
                              _showEvidence ? Icons.expand_less_rounded : Icons.menu_book_outlined,
                              size: 17,
                              color: const Color(0xFF134535),
                            ),
                            label: Text(
                              isArabic ? 'الدليل من القرآن والسنة' : 'Quran & Hadith Evidence',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF134535),
                              ),
                            ),
                          ),
                          if (_showEvidence)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1E8D2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                isArabic ? s.evidenceAr : s.evidenceEn,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.5,
                                  color: Color(0xFF3E3626),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),

        // زر التفاعل السفلي
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            width: double.infinity,
            height: 50,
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
                current.repeats > 1
                    ? (isArabic
                        ? 'اضغط بعد كل غسلة (${f(_doneRepeats)} / ${f(current.repeats)})'
                        : 'Tap per wash (${_doneRepeats} / ${current.repeats})')
                    : (_index < _kWuduSteps.length - 1
                        ? (isArabic ? 'تم — الخطوة التالية' : 'Done — Next Step')
                        : (isArabic ? 'تقبّل الله وضوءك ✓' : 'Wudu Complete ✓')),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFardSunnahBreakdown(bool isArabic) {
    final faraid = isArabic
        ? [
            ('النية بالقلب', 'قصد الوضوء لرفع الحدث قبل البدء.'),
            ('غسل الوجه كاملاً (مرة واحدة)', 'من منبت الشعر للذقن ومن الأذن للأذن.'),
            ('غسل اليدين إلى المرفقين (مرة)', 'مع إدخال المرفقين في الغسل.'),
            ('مسح الرأس (مرة واحدة)', 'مسح الرأس بيد مبللة.'),
            ('غسل الرجلين إلى الكعبين (مرة)', 'مع إدخال الكعبين في الغسل.'),
            ('الترتيب والموالاة', 'الالتزام بالترتيب المذكور في آية المائدة دون فاصل طويل.'),
          ]
        : [
            ('Intention in the heart', 'Intending Wudu before starting.'),
            ('Washing entire face (1x)', 'From hairline to chin, ear to ear.'),
            ('Washing arms to elbows (1x)', 'Including both elbows.'),
            ('Wiping the head (1x)', 'Wiping over the head with wet hands.'),
            ('Washing feet to ankles (1x)', 'Including both ankles.'),
            ('Order & Continuity', 'Following the Quranic order without long pauses.'),
          ];

    final sunan = isArabic
        ? [
            ('التسمية («بسم الله»)', 'قول بسم الله في أول الوضوء.'),
            ('غسل الكفين ثلاثاً في البداية', 'قبل إدخالهما في الإناء أو البدء.'),
            ('المضمضة والاستنشاق ثلاثاً', 'تنظيف الفم والأنف قبل غسل الوجه.'),
            ('التثليث (غسل كل عضو ٣ مرات)', 'الأولى فرض والثانية والثالثة سُنّة، إلا الرأس فمرة واحدة.'),
            ('التيامن', 'البدء باليد اليمنى قبل اليسرى والرجل اليمنى قبل اليسرى.'),
            ('تخليل الأصابع واللحية الكثيفة', 'إيصال الماء بين أصابع اليدين والقدمين.'),
            ('مسح الأذنين', 'ببقية ماء مسح الرأس مرة واحدة.'),
            ('الدعاء بعد الوضوء', 'الشهادتان و«اللهم اجعلني من التوابين واجعلني من المتطهرين».'),
          ]
        : [
            ('Saying Bismillah', 'At the beginning of Wudu.'),
            ('Washing hands 3x first', 'Before rinsing mouth and face.'),
            ('Rinsing mouth & nose 3x', 'Before washing the face.'),
            ('Washing each limb 3x', 'First is Fard, 2nd & 3rd are Sunnah (head is 1x).'),
            ('Starting with the right side', 'Right hand and right foot first.'),
            ('Rubbing between fingers & toes', 'Ensuring water reaches all crevices.'),
            ('Wiping both ears once', 'Inside and behind the ears.'),
            ('Supplication after Wudu', 'Reciting Shahadah and the post-Wudu Dua.'),
          ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        _RulingSectionCard(
          title: isArabic ? 'فرائض وواجبات الوضوء (٦ أركان)' : 'Obligatory Acts of Wudu (6 Fara\'id)',
          subtitle: isArabic
              ? 'لا يصح الوضوء إلا بالإتيان بها جميعاً — دليلها سورة المائدة آية ٦'
              : 'Wudu is incomplete without all six (Surah Al-Ma\'idah 5:6)',
          badgeColor: AppColors.gold,
          items: faraid,
        ),
        const SizedBox(height: 14),
        _RulingSectionCard(
          title: isArabic ? 'سنن الوضوء المستحبة (٨ سنن)' : 'Recommended Sunan of Wudu (8 Sunan)',
          subtitle: isArabic
              ? 'يُؤجر فاعلها ويكمل بها وضوءه على هدي النبي ﷺ، ولا يبطل الوضوء بتركها سهواً'
              : 'Increases reward and follows the Prophet\'s ﷺ complete practice',
          badgeColor: const Color(0xFF43A080),
          items: sunan,
        ),
      ],
    );
  }
}

class _TopModeButton extends StatelessWidget {
  const _TopModeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.gold : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? AppColors.emeraldDeep : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.emeraldDeep : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RulingSectionCard extends StatelessWidget {
  const _RulingSectionCard({
    required this.title,
    required this.subtitle,
    required this.badgeColor,
    required this.items,
  });

  final String title;
  final String subtitle;
  final Color badgeColor;
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.emeraldCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: badgeColor == AppColors.gold ? AppColors.goldSoft : const Color(0xFF7BE0BC),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          ...items.map((pair) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 7),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: badgeColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pair.$1,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pair.$2,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
