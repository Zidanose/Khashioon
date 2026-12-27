import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/settings_service.dart';

enum _WuduRuling { fard, sunnah }

class _WuduStep {
  const _WuduStep({
    required this.step,
    required this.countLabelAr,
    required this.countLabelEn,
    required this.ruling,
    required this.assetPath,
    required this.titleAr,
    required this.titleEn,
    required this.detailAr,
    required this.detailEn,
    required this.tipAr,
    required this.tipEn,
    required this.evidenceAr,
    required this.evidenceEn,
  });

  final int step;
  final String countLabelAr;
  final String countLabelEn;
  final _WuduRuling ruling;
  final String assetPath;
  final String titleAr;
  final String titleEn;
  final String detailAr;
  final String detailEn;
  final String tipAr;
  final String tipEn;
  final String evidenceAr;
  final String evidenceEn;
}

const List<_WuduStep> _kWuduSteps = [
  _WuduStep(
    step: 1,
    countLabelAr: '٣ مرات',
    countLabelEn: '3 times',
    ruling: _WuduRuling.sunnah,
    assetPath: 'assets/images/wudu/step_1.jpg',
    titleAr: 'النية والتسمية وغسل الكفين',
    titleEn: 'Intention, Bismillah & Washing Hands',
    detailAr:
        'تستحضر نية الوضوء في قلبك (لا يُتلفظ بها)، ثم تقول «بسم الله»، وتغسل كفيك إلى الرسغين ثلاث مرات مع تخليل ما بين الأصابع.',
    detailEn:
        'Make intention in your heart, say "Bismillah", and wash both hands up to the wrists three times including between the fingers.',
    tipAr: 'تنبيه: النية محلها القلب وهي فرض، أما التسمية وغسل الكفين في البداية فسُنّة.',
    tipEn: 'Tip: Intention in the heart is Fard; Bismillah and initial handwashing are Sunnah.',
    evidenceAr: 'قال ﷺ: «إنما الأعمال بالنيات»، وحديث عثمان: «فغسل كفيه ثلاث مرات» (متفق عليه).',
    evidenceEn: 'Bukhari & Muslim: "Actions are judged by intentions" & Hadith of Uthman (RA).',
  ),
  _WuduStep(
    step: 2,
    countLabelAr: '٣ مرات',
    countLabelEn: '3 times',
    ruling: _WuduRuling.sunnah,
    assetPath: 'assets/images/wudu/step_2.jpg',
    titleAr: 'المضمضة والاستنشاق والاستنثار',
    titleEn: 'Rinsing Mouth & Nose',
    detailAr:
        'تأخذ غرفة ماء بيدك اليمنى فتتمضمض بها (تحرّك الماء في الفم ثم تمجه)، وتستنشق الماء بنفسك في أنفك ثم تستنثره باليد اليسرى، وتكرر ذلك ثلاث مرات.',
    detailEn:
        'Take water in your right hand to rinse your mouth thoroughly, sniff water gently into the nose and blow it out using your left hand (3x).',
    tipAr: 'تنبيه: يُسنّ المبالغة في الاستنشاق إلا إذا كنت صائماً فتستنشق برفق.',
    tipEn: 'Tip: Be thorough when sniffing water unless you are fasting.',
    evidenceAr: 'حديث عثمان رضي الله عنه: «ثم تمضمض واستنشق واستنثر ثلاث مرات» (متفق عليه).',
    evidenceEn: 'Bukhari & Muslim: "Then he rinsed his mouth and nose three times."',
  ),
  _WuduStep(
    step: 3,
    countLabelAr: '٣ مرات (الأولى فرض)',
    countLabelEn: '3 times (1st is Fard)',
    ruling: _WuduRuling.fard,
    assetPath: 'assets/images/wudu/step_3.jpg',
    titleAr: 'غسل الوجه كاملاً',
    titleEn: 'Washing the Entire Face',
    detailAr:
        'تغسل وجهك كاملاً طولاً من منبت شعر الرأس المعتاد إلى أسفل الذقن، وعرضاً من الأذن إلى الأذن، مع تخليل اللحية الكثيفة إن وجدت.',
    detailEn:
        'Wash your entire face from the hairline down to the chin and from ear to ear, running wet fingers through a thick beard.',
    tipAr: 'خطأ شائع: ترك جوانب الوجه أمام الأذنين أو أسفل الذقن جافاً يبطل الوضوء.',
    tipEn: 'Common mistake: Leaving the sides near the ears or under the chin dry.',
    evidenceAr: 'قال الله تعالى: ﴿إِذَا قُمْتُمْ إِلَى الصَّلَاةِ فَاغْسِلُوا وُجُوهَكُمْ﴾ (المائدة: ٦).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6): "Wash your faces..."',
  ),
  _WuduStep(
    step: 4,
    countLabelAr: '٣ مرات (الأولى فرض)',
    countLabelEn: '3 times (1st is Fard)',
    ruling: _WuduRuling.fard,
    assetPath: 'assets/images/wudu/step_4.jpg',
    titleAr: 'غسل اليدين إلى المرفقين',
    titleEn: 'Washing Arms up to Elbows',
    detailAr:
        'تبدأ باليد اليمنى من أطراف الأصابع حتى تشمل المرفق (الكوع) بالكامل ثلاث مرات، ثم تفعل باليد اليسرى كذلك، مع نزع ما يمنع وصول الماء كالساعة الضيقة.',
    detailEn:
        'Start with the right arm from fingertips including the entire elbow (3x), then the left arm (3x).',
    tipAr: 'خطأ شائع: غسل الساعد فقط ونسيان الكف أو عدم إدخال المرفق كاملاً في الغسل.',
    tipEn: 'Common mistake: Forgetting to include the hand or leaving the elbow dry.',
    evidenceAr: 'قال الله تعالى: ﴿وَأَيْدِيَكُمْ إِلَى الْمَرَافِقِ﴾ (المائدة: ٦).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6): "...and your forearms to the elbows."',
  ),
  _WuduStep(
    step: 5,
    countLabelAr: 'مرة واحدة فقط',
    countLabelEn: 'Once only',
    ruling: _WuduRuling.fard,
    assetPath: 'assets/images/wudu/step_5.jpg',
    titleAr: 'مسح الرأس',
    titleEn: 'Wiping Over the Head',
    detailAr:
        'تبلّ يديك بالماء ثم تبدأ بمسح الرأس من مقدّمه عند الجبهة حتى تصل إلى قفاه، ثم تعيد يديك إلى الموضع الذي بدأت منه — كل ذلك يُحسب مرة واحدة.',
    detailEn:
        'With wet hands, wipe from the front of the head back to the nape of the neck and return to the front — this counts as one wipe.',
    tipAr: 'تنبيه مهم: الرأس يُمسح مرة واحدة فقط ولا يُكرر ثلاث مرات كباقي الأعضاء.',
    tipEn: 'Important: The head is wiped once only, not three times.',
    evidenceAr: 'قال تعالى: ﴿وَامْسَحُوا بِرُءُوسِكُمْ﴾، وحديث عبد الله بن زيد (متفق عليه).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6) & Bukhari/Muslim (Hadith of Abdullah ibn Zayd).',
  ),
  _WuduStep(
    step: 6,
    countLabelAr: 'مرة واحدة',
    countLabelEn: 'Once',
    ruling: _WuduRuling.sunnah,
    assetPath: 'assets/images/wudu/step_6.jpg',
    titleAr: 'مسح الأذنين',
    titleEn: 'Wiping Both Ears',
    detailAr:
        'ببقية بلل مسح الرأس، تُدخل السبابتين في صماخ الأذنين لمسح باطنهما، وتمسح بالإبهامين ظاهر الأذنين من الخلف مرة واحدة.',
    detailEn:
        'Using the remaining moisture from wiping the head, wipe inside the ears with index fingers and behind them with thumbs once.',
    tipAr: 'تنبيه: لا تحتاج لأخذ ماء جديد للأذنين، بل يُمسحان ببقية ماء الرأس.',
    tipEn: 'Tip: No fresh water is required; use the remaining moisture from the head.',
    evidenceAr: 'حديث ابن عباس رضي الله عنهما: «ومسح برأسه وأذنيه ظاهرهما وباطنهما» (الترمذي).',
    evidenceEn: 'At-Tirmidhi: Ibn Abbas (RA) reported the Prophet ﷺ wiped his head and ears inside and out.',
  ),
  _WuduStep(
    step: 7,
    countLabelAr: '٣ مرات (الأولى فرض)',
    countLabelEn: '3 times (1st is Fard)',
    ruling: _WuduRuling.fard,
    assetPath: 'assets/images/wudu/step_7.jpg',
    titleAr: 'غسل الرجلين إلى الكعبين',
    titleEn: 'Washing Feet to the Ankles',
    detailAr:
        'تغسل الرجل اليمنى من أطراف الأصابع مع تخليل ما بينها حتى يشمل الماء الكعبين (العظمتين البارزتين) والعَقِب (مؤخرة القدم) ثلاث مرات، ثم اليسرى كذلك.',
    detailEn:
        'Wash the right foot thoroughly between the toes up to and including both ankles and the heel (3x), then the left foot (3x).',
    tipAr: 'خطأ شائع: إهمال مؤخرة القدم (العَقِب)؛ فقد قال ﷺ: «ويلٌ للأعقاب من النار».',
    tipEn: 'Common mistake: Missing the back of the heels — make sure water covers the entire heel.',
    evidenceAr: 'قال الله تعالى: ﴿وَأَرْجُلَكُمْ إِلَى الْكَعْبَيْنِ﴾ (المائدة: ٦).',
    evidenceEn: 'Quran (Al-Ma\'idah 5:6): "...and wash your feet to the ankles."',
  ),
  _WuduStep(
    step: 8,
    countLabelAr: 'مرة واحدة',
    countLabelEn: 'Once',
    ruling: _WuduRuling.sunnah,
    assetPath: 'assets/images/wudu/step_8.jpg',
    titleAr: 'الدعاء بعد الفراغ من الوضوء',
    titleEn: 'Supplication After Wudu',
    detailAr:
        'بعد إتمام الوضوء تقول: «أشهد أن لا إله إلا الله وحده لا شريك له، وأشهد أن محمداً عبده ورسوله، اللهم اجعلني من التوابين واجعلني من المتطهرين».',
    detailEn:
        'After completing Wudu, recite the Shahadah and ask Allah to make you among the repentant and purified.',
    tipAr: 'فضل عظيم: تُفتح لقائله أبواب الجنة الثمانية يدخل من أيها شاء.',
    tipEn: 'Great reward: All eight gates of Paradise are opened for whoever recites it.',
    evidenceAr: 'رواه مسلم والترمذي عن عمر بن الخطاب رضي الله عنه.',
    evidenceEn: 'Sahih Muslim & At-Tirmidhi (narrated by Umar ibn Al-Khattab RA).',
  ),
];

/// دليل تعليمي مصوّر للوضوء يُشاهد قبل الوضوء (مع تشغيل عرض توضيحي تلقائي مثل الفيديو
/// وتفصيل كامل للشرح والأخطاء الشائعة والفرائض والسنن ونواقض الوضوء).
class WuduGuideScreen extends StatefulWidget {
  const WuduGuideScreen({
    super.key,
    required this.settingsController,
  });

  final SettingsController settingsController;

  @override
  State<WuduGuideScreen> createState() => _WuduGuideScreenState();
}

class _WuduGuideScreenState extends State<WuduGuideScreen> {
  late final PageController _pageCtrl;
  int _selectedTab = 0; // 0 = الشرح المصور، 1 = الفرائض والسنن والنواقض
  int _index = 0;
  bool _autoPlaying = false;
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController(viewportFraction: 0.94);
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  void _toggleAutoPlay() {
    if (_autoPlaying) {
      _stopAutoPlay();
      return;
    }
    setState(() => _autoPlaying = true);
    _autoTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      final next = (_index + 1) % _kWuduSteps.length;
      _pageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
      if (next == _kWuduSteps.length - 1) {
        // يتوقف تلقائياً بعد انتهاء العرض الكامل
        Future<void>.delayed(const Duration(seconds: 5), () {
          if (mounted) _stopAutoPlay();
        });
      }
    });
  }

  void _stopAutoPlay() {
    _autoTimer?.cancel();
    _autoTimer = null;
    if (_autoPlaying && mounted) {
      setState(() => _autoPlaying = false);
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
        title: Text(isArabic ? 'شرح الوضوء الصحيح' : 'Complete Wudu Guide'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // تبويب علوي: الشرح المصور | الفرائض والسنن
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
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
                      label: isArabic ? 'الشرح المصور' : 'Visual Guide',
                      icon: Icons.photo_library_outlined,
                      selected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
                    _TopModeButton(
                      label: isArabic ? 'الفرائض والسنن' : 'Fard & Sunnah',
                      icon: Icons.checklist_rounded,
                      selected: _selectedTab == 1,
                      onTap: () {
                        _stopAutoPlay();
                        setState(() => _selectedTab = 1);
                      },
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: _selectedTab == 0
                  ? _buildVisualGuide(isArabic, f)
                  : _buildFardSunnahBreakdown(isArabic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisualGuide(bool isArabic, String Function(int) f) {
    return Column(
      children: [
        // شريط تحكم علوي مصغر: تشغيل العرض التوضيحي التلقائي + اختيار أي خطوة مباشرة
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: List.generate(_kWuduSteps.length, (i) {
                    final active = i == _index;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          _stopAutoPlay();
                          _pageCtrl.animateToPage(
                            i,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          );
                        },
                        child: Container(
                          height: active ? 7 : 5,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: active
                                ? AppColors.goldSoft
                                : i < _index
                                    ? AppColors.gold
                                    : AppColors.emeraldBorder,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 10),
              TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: _autoPlaying ? AppColors.gold : AppColors.emeraldSurface,
                  foregroundColor: _autoPlaying ? AppColors.emeraldDeep : AppColors.goldSoft,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.goldDim),
                  ),
                ),
                onPressed: _toggleAutoPlay,
                icon: Icon(
                  _autoPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  size: 18,
                ),
                label: Text(
                  _autoPlaying
                      ? (isArabic ? 'إيقاف' : 'Pause')
                      : (isArabic ? 'عرض تلقائي' : 'Auto Play'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),

        // بطاقات الشرح المصورة الثابتة والواضحة (سحب أفقي حر بين الخطوات)
        Expanded(
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: _kWuduSteps.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, idx) {
              final s = _kWuduSteps[idx];
              final isFard = s.ruling == _WuduRuling.fard;

              return Container(
                margin: const EdgeInsets.fromLTRB(5, 0, 5, 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF6EB),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isFard ? AppColors.gold : const Color(0xFF2B6F56),
                    width: 1.8,
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // رقم الخطوة + التكرار + شارة فرض/سنة
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF0D261E),
                              border: Border.all(color: AppColors.gold, width: 1.4),
                            ),
                            child: Text(
                              f(s.step),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.goldSoft,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDE3CC),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isArabic ? s.countLabelAr : s.countLabelEn,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF3E3626),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isFard
                                  ? const Color(0xFF0D261E)
                                  : const Color(0xFFE3F2EC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isFard ? AppColors.gold : const Color(0xFF2B6F56),
                              ),
                            ),
                            child: Text(
                              isFard
                                  ? (isArabic ? 'فرض واجب' : 'Fard')
                                  : (isArabic ? 'سُنّة نبوية' : 'Sunnah'),
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: isFard
                                    ? AppColors.goldSoft
                                    : const Color(0xFF134535),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // الصورة التوضيحية الثابتة الواضحة
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            s.assetPath,
                            height: 215,
                            width: 215,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      Text(
                        isArabic ? s.titleAr : s.titleEn,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0D261E),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // الشرح التفصيلي الواضح
                      Text(
                        isArabic ? s.detailAr : s.detailEn,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.7,
                          color: Color(0xFF23201A),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // صندوق التنبيه / الخطأ الشائع
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5E9C8),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFD4AF37)),
                        ),
                        child: Text(
                          isArabic ? s.tipAr : s.tipEn,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.55,
                            color: Color(0xFF4A3808),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // الدليل الشرعي واضح ومباشر
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECE3CE),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          isArabic
                              ? 'الدليل: ${s.evidenceAr}'
                              : 'Evidence: ${s.evidenceEn}',
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.55,
                            color: Color(0xFF3E3626),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFardSunnahBreakdown(bool isArabic) {
    final faraid = isArabic
        ? [
            ('١. النية بالقلب', 'قصد الوضوء لرفع الحدث قبل البدء (لا يُتلفظ بها).'),
            ('٢. غسل الوجه كاملاً (مرة)', 'من منبت الشعر للذقن ومن الأذن للأذن.'),
            ('٣. غسل اليدين إلى المرفقين (مرة)', 'مع إدخال المرفقين في الغسل.'),
            ('٤. مسح الرأس (مرة واحدة)', 'مسح الرأس بيد مبللة من المقدّم للقفا ثم العودة.'),
            ('٥. غسل الرجلين إلى الكعبين (مرة)', 'مع إدخال الكعبين ومؤخرة القدم (العَقِب).'),
            ('٦. الترتيب والموالاة', 'الالتزام بترتيب آية المائدة دون فاصل زمني طويل بين الأعضاء.'),
          ]
        : [
            ('1. Intention in the heart', 'Intending Wudu before starting.'),
            ('2. Washing entire face (1x)', 'From hairline to chin, ear to ear.'),
            ('3. Washing arms to elbows (1x)', 'Including both elbows completely.'),
            ('4. Wiping the head (1x)', 'Wiping over the head with wet hands.'),
            ('5. Washing feet to ankles (1x)', 'Including both ankles and heels.'),
            ('6. Order & Continuity', 'Following the Quranic order without long breaks.'),
          ];

    final sunan = isArabic
        ? [
            ('التسمية («بسم الله»)', 'في بداية الوضوء قبل غسل الكفين.'),
            ('غسل الكفين ثلاثاً', 'في بداية الوضوء مع تخليل الأصابع.'),
            ('المضمضة والاستنشاق ثلاثاً', 'تنظيف الفم والأنف قبل غسل الوجه.'),
            ('التثليث (٣ مرات)', 'الأولى فرض والثانية والثالثة سُنّة — إلا الرأس فمرة واحدة فقط.'),
            ('التيامن', 'البدء باليد اليمنى والرجل اليمنى قبل اليسرى.'),
            ('تخليل الأصابع واللحية الكثيفة', 'إيصال الماء بين أصابع اليدين والقدمين.'),
            ('مسح الأذنين', 'ببقية ماء مسح الرأس مرة واحدة.'),
            ('الدعاء بعد الوضوء', 'الشهادتان و«اللهم اجعلني من التوابين واجعلني من المتطهرين».'),
          ]
        : [
            ('Saying Bismillah', 'At the start of Wudu.'),
            ('Washing hands 3x first', 'Before rinsing mouth and face.'),
            ('Rinsing mouth & nose 3x', 'Before washing the face.'),
            ('Washing each limb 3x', 'First is Fard, 2nd & 3rd are Sunnah (head is 1x).'),
            ('Starting with the right side', 'Right hand and right foot first.'),
            ('Rubbing between fingers & toes', 'Ensuring water reaches all crevices.'),
            ('Wiping both ears once', 'Inside and behind the ears.'),
            ('Supplication after Wudu', 'Reciting Shahadah and post-Wudu Dua.'),
          ];

    final nawaqid = isArabic
        ? [
            ('الخارج من السبيلين', 'من بول أو غائط أو ريح.'),
            ('زوال العقل', 'بالنوم العميق المستغرق أو الإغماء.'),
            ('أكل لحم الإبل', 'لحديث النبي ﷺ الصحيح في الأمر بالوضوء منه (رواه مسلم).'),
          ]
        : [
            ('Anything exiting private parts', 'Urine, stool, or passing wind.'),
            ('Deep sleep or unconsciousness', 'Losing awareness completely.'),
            ('Eating camel meat', 'Per authentic Hadith in Sahih Muslim.'),
          ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        _RulingSectionCard(
          title: isArabic ? 'فرائض وواجبات الوضوء (٦ أركان)' : 'Obligatory Acts (6 Fara\'id)',
          subtitle: isArabic
              ? 'لا يصح الوضوء إلا بالإتيان بها جميعاً — دليلها سورة المائدة آية ٦'
              : 'Wudu is invalid if any of these six are missed (Al-Ma\'idah 5:6)',
          badgeColor: AppColors.gold,
          items: faraid,
        ),
        const SizedBox(height: 14),
        _RulingSectionCard(
          title: isArabic ? 'سنن الوضوء المستحبة (٨ سنن)' : 'Recommended Sunan (8 Sunan)',
          subtitle: isArabic
              ? 'تزيد الأجر وتكمل هدي النبي ﷺ، ولا يبطل الوضوء بتركها سهواً'
              : 'Increases reward and completes the Sunnah of the Prophet ﷺ',
          badgeColor: const Color(0xFF43A080),
          items: sunan,
        ),
        const SizedBox(height: 14),
        _RulingSectionCard(
          title: isArabic ? 'نواقض الوضوء (ما يبطل الوضوء)' : 'Nullifiers of Wudu',
          subtitle: isArabic
              ? 'إذا حدث أحدها وجب إعادة الوضوء قبل الصلاة'
              : 'Wudu must be renewed before prayer if any of these occur',
          badgeColor: const Color(0xFFD97757),
          items: nawaqid,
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
              color: badgeColor == AppColors.gold ? AppColors.goldSoft : badgeColor,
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
