import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/settings_service.dart';

enum _PrayerRuling { rukn, wajib, sunnah }

class _PrayerStep {
  const _PrayerStep({
    required this.step,
    required this.ruling,
    required this.assetPath,
    required this.titleAr,
    required this.titleEn,
    required this.dhikrAr,
    required this.dhikrEn,
    required this.detailAr,
    required this.detailEn,
    required this.tipAr,
    required this.tipEn,
    required this.evidenceAr,
    required this.evidenceEn,
  });

  final int step;
  final _PrayerRuling ruling;
  final String assetPath;
  final String titleAr;
  final String titleEn;
  final String dhikrAr;
  final String dhikrEn;
  final String detailAr;
  final String detailEn;
  final String tipAr;
  final String tipEn;
  final String evidenceAr;
  final String evidenceEn;
}

const List<_PrayerStep> _kPrayerSteps = [
  _PrayerStep(
    step: 1,
    ruling: _PrayerRuling.rukn,
    assetPath: 'assets/images/prayer/step_1.jpg',
    titleAr: 'استقبال القبلة وتكبيرة الإحرام',
    titleEn: 'Facing Qibla & Takbirat Al-Ihram',
    dhikrAr: '«اللَّهُ أَكْبَرُ»',
    dhikrEn: '"Allahu Akbar"',
    detailAr:
        'تقف مستقبلاً القبلة ببدنك كله مع استحضار نية الصلاة في قلبك (دون التلفظ بها)، وترفع يديك حذو منكبيك أو فروع أذنيك وأصابعك مضمومة ممدودة متجهة للقبلة وتقول: «اللَّهُ أَكْبَرُ».',
    detailEn:
        'Stand facing the Qibla with intention in your heart, raise both hands to shoulder or earlobe level with palms facing forward, and say "Allahu Akbar".',
    tipAr: 'تنبيه مهم: لا تنعقد الصلاة إلا بتكبيرة الإحرام مع النطق بها بلسانك لا بقلبك فقط.',
    tipEn: 'Important: Prayer only begins when you pronounce "Allahu Akbar" audibly to yourself.',
    evidenceAr:
        'عن أبي هريرة رضي الله عنه أن رسول الله ﷺ علَّم المسيء صلاته فقال: «إذا قُمْتَ إلى الصَّلاةِ فأسبغِ الوضوءَ، ثمَّ استَقْبِلِ القِبْلَةَ فكَبِّرْ...» (رواه البخاري: ٦٢٥١، ومسلم: ٣٩٧). وعن عبد الله بن عمر رضي الله عنهما قال: «رأيتُ رسولَ اللهِ ﷺ إذا افتتحَ الصَّلاةَ رفعَ يديهِ حتَّى يُحاذيَ مَنْكِبَيْهِ» (رواه البخاري: ٧٣٥، ومسلم: ٣٩٠).',
    evidenceEn:
        'Narrated Abu Hurairah (RA): The Messenger of Allah ﷺ said: "When you stand for prayer, perform Wudu thoroughly, then face the Qibla and say Takbir..." (Sahih al-Bukhari 6251, Sahih Muslim 397). Narrated Ibn Umar (RA): "I saw the Messenger of Allah ﷺ raise his hands up to his shoulders when opening the prayer" (Bukhari 735, Muslim 390).',
  ),
  _PrayerStep(
    step: 2,
    ruling: _PrayerRuling.rukn,
    assetPath: 'assets/images/prayer/step_2.jpg',
    titleAr: 'القيام ودعاء الاستفتاح وقراءة الفاتحة',
    titleEn: 'Standing, Opening Dua & Al-Fatihah',
    dhikrAr: 'دعاء الاستفتاح ← الاستعاذة والبسملة ← سورة الفاتحة + سورة قصيرة',
    dhikrEn: 'Opening Dua → Al-Fatihah + Short Surah',
    detailAr:
        'تضع يدك اليمنى على اليسرى على صدرك، وتنظر إلى موضع سجودك بخشوع، وتقرأ دعاء الاستفتاح: «سبحانك اللهم وبحمدك وتبارك اسمك وتعالى جدك ولا إله غيرك»، ثم تتعوذ وتبسمل وتقرأ الفاتحة آية آية، وتقرأ بعدها ما تيسر من القرآن في الركعتين الأوليين.',
    detailEn:
        'Place your right hand over your left on your chest, look calmly at the place of prostration, recite the opening dua, then recite Surah Al-Fatihah followed by another Surah in the first two rak\'ahs.',
    tipAr: 'تنبيه مهم: قراءة الفاتحة ركن في كل ركعة؛ لا تصح الصلاة بدونها.',
    tipEn: 'Important: Reciting Al-Fatihah is a pillar (Rukn) in every rak\'ah.',
    evidenceAr:
        'عن عبادة بن الصامت رضي الله عنه أن رسول الله ﷺ قال: «لا صلاةَ لمن لم يقرأْ بفاتحةِ الكتابِ» (رواه البخاري: ٧٥٦، ومسلم: ٣٩٤). وعن سهل بن سعد رضي الله عنه قال: «كان الناسُ يُؤمَرون أن يضعَ الرجلُ اليدَ اليُمنى على ذراعِه اليُسرى في الصَّلاةِ» (رواه البخاري: ٧٤٠).',
    evidenceEn:
        'Narrated Ubadah ibn As-Samit (RA): The Messenger of Allah ﷺ said: "There is no prayer for the one who does not recite the Opening of the Book (Al-Fatihah)" (Sahih al-Bukhari 756, Sahih Muslim 394). Narrated Sahl ibn Sa\'d (RA): "People were commanded to place the right hand on the left forearm in prayer" (Bukhari 740).',
  ),
  _PrayerStep(
    step: 3,
    ruling: _PrayerRuling.rukn,
    assetPath: 'assets/images/prayer/step_3.jpg',
    titleAr: 'الركوع والطمأنينة فيه',
    titleEn: 'Bowing (Ruku) with Tranquility',
    dhikrAr: '«سُبْحَانَ رَبِّيَ الْعَظِيمِ» (٣ مرات)',
    dhikrEn: '"Subhana Rabbiyal-Azim" (3x)',
    detailAr:
        'تكبّر رافعاً يديك حذو منكبيك، ثم تركع حتى يستوي ظهرك ورأسك أفقياً كخط مستقيم، وتُمكّن كفيك من ركبتيك مفرِّجاً أصابعك، وتطمئن حتى يأخذ كل مفصل موضعه وتقول: «سُبْحَانَ رَبِّيَ الْعَظِيمِ» ثلاث مرات.',
    detailEn:
        'Say Allahu Akbar raising your hands, bow until your back and head are completely flat and straight, hold your knees firmly with spread fingers, stay calm and say "Subhana Rabbiyal-Azim" 3 times.',
    tipAr: 'خطأ شائع: الاستعجال في الركوع أو تقوّس الظهر أو رفع الرأس لأعلى.',
    tipEn: 'Common mistake: Rushing the bowing or curving the back instead of keeping it flat.',
    evidenceAr:
        'عن أبي حميد الساعدي رضي الله عنه في صفة صلاة النبي ﷺ قال: «وإذا ركع أمكن يديه من ركبتيه، ثم هَصَرَ ظهرَهُ (سوّاه)» (رواه البخاري: ٨٢٨). وعن حذيفة بن اليمان رضي الله عنه: «أنه صلى مع النبي ﷺ فكان يقول في ركوعه: سُبْحَانَ رَبِّيَ الْعَظِيمِ» (رواه مسلم: ٧٧٢). وفي حديث أبي هريرة رضي الله عنه: «ثم اركع حتى تطمئن راكعاً» (رواه البخاري: ٧٥٧، ومسلم: ٣٩٧).',
    evidenceEn:
        'Narrated Abu Humayd As-Sa\'idi (RA): "When the Prophet ﷺ bowed, he placed his hands firmly on his knees and leveled his back" (Bukhari 828). Narrated Hudhayfah (RA): He ﷺ used to say in Ruku: "Subhana Rabbiyal-Azim" (Muslim 772). And in Abu Hurairah\'s hadith: "Then bow until you are at ease in bowing" (Bukhari 757, Muslim 397).',
  ),
  _PrayerStep(
    step: 4,
    ruling: _PrayerRuling.rukn,
    assetPath: 'assets/images/prayer/step_4.jpg',
    titleAr: 'الرفع من الركوع والاعتدال قائماً',
    titleEn: 'Rising & Standing Straight (I\'tidal)',
    dhikrAr: '«سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ» ← «رَبَّنَا وَلَكَ الْحَمْدُ حَمْداً كَثِيراً طَيِّباً مُبَارَكاً فِيهِ»',
    dhikrEn: '"Sami\'Allahu liman hamidah" → "Rabbana wa lakal-hamd"',
    detailAr:
        'ترفع رأسك من الركوع رافعاً يديك حذو منكبيك قائلاً: «سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ» (للمنفرد والإمام)، ثم تعتدل قائماً تماماً حتى يرجع كل فقار إلى مكانه وتقول: «رَبَّنَا وَلَكَ الْحَمْدُ حَمْداً كَثِيراً طَيِّباً مُبَارَكاً فِيهِ».',
    detailEn:
        'Rise from bowing while raising your hands saying "Sami\'Allahu liman hamidah", stand completely upright and calm, and say "Rabbana wa lakal-hamd, hamdan kathiran tayyiban mubarakan fih".',
    tipAr: 'خطأ شائع: الهويّ للسجود قبل أن يستقيم الظهر تماماً في القيام.',
    tipEn: 'Common mistake: Dropping straight into Sujood before standing fully upright.',
    evidenceAr:
        'عن رفاعة بن رافع الزرقي رضي الله عنه قال: «كنا يوماً نصلي وراء النبي ﷺ، فلما رفع رأسه من الركعة قال: سمع الله لمن حمده، قال رجل وراءه: ربنا ولك الحمد حمداً كثيراً طيباً مباركاً فيه، فلما انصرف قال: من المتكلم؟ قال: أنا، قال: رأيتُ بضعاً وثلاثين ملكاً يبتدرونها أيُّهم يكتبُها أوَّلُ» (رواه البخاري: ٧٩٩).',
    evidenceEn:
        'Narrated Rifa\'ah ibn Rafi\' (RA): When the Prophet ﷺ rose from bowing saying "Sami\'Allahu liman hamidah", a man behind him said: "Rabbana wa lakal-hamd, hamdan kathiran tayyiban mubarakan fih." The Prophet ﷺ said: "I saw over thirty angels rushing to see who would write it down first" (Sahih al-Bukhari 799).',
  ),
  _PrayerStep(
    step: 5,
    ruling: _PrayerRuling.rukn,
    assetPath: 'assets/images/prayer/step_5.jpg',
    titleAr: 'السجود على الأعضاء السبعة',
    titleEn: 'Prostration (Sujood) on Seven Bones',
    dhikrAr: '«سُبْحَانَ رَبِّيَ الْأَعْلَى» (٣ مرات) + الدعاء',
    dhikrEn: '"Subhana Rabbiyal-A\'la" (3x) + Dua',
    detailAr:
        'تكبّر وتهوي ساجداً على الأعضاء السبعة: الجبهة مع الأنف، والكفين حذو منكبيك أو أذنيك، والركبتين، وأطراف أصابع القدمين متجهة للقبلة. ارفع مرفقيك عن الأرض وجافِ عضديك عن جنبيك، وقل: «سُبْحَانَ رَبِّيَ الْأَعْلَى» ثلاث مرات وأكثر من الدعاء.',
    detailEn:
        'Say Allahu Akbar and prostrate on seven bones: forehead with nose, both palms, both knees, and the toes of both feet. Keep elbows lifted off the floor, say "Subhana Rabbiyal-A\'la" 3 times and make dua.',
    tipAr: 'خطأ شائع: بسط الذراعين على الأرض أو رفع الأنف أو القدمين عن الأرض أثناء السجود.',
    tipEn: 'Common mistake: Resting forearms flat on the ground or lifting feet/nose off the mat.',
    evidenceAr:
        'عن عبد الله بن عباس رضي الله عنهما قال: قال النبي ﷺ: «أُمِرْتُ أن أسجدَ على سبعةِ أعظمٍ: على الجبهةِ — وأشار بيده على أنفِه — واليدينِ، والركبتينِ، وأطرافِ القدمينِ» (رواه البخاري: ٨١٢، ومسلم: ٤٩٠). وعن أبي هريرة رضي الله عنه أن رسول الله ﷺ قال: «أقربُ ما يكونُ العبدُ من ربِّه وهو ساجدٌ، فأكثروا الدعاءَ» (رواه مسلم: ٤٨٢).',
    evidenceEn:
        'Narrated Ibn Abbas (RA): The Prophet ﷺ said: "I have been commanded to prostrate on seven bones: the forehead (and he pointed to his nose), the two hands, the two knees, and the toes of both feet" (Bukhari 812, Muslim 490). Narrated Abu Hurairah (RA): "The closest a servant is to his Lord is while prostrating, so increase in dua" (Sahih Muslim 482).',
  ),
  _PrayerStep(
    step: 6,
    ruling: _PrayerRuling.rukn,
    assetPath: 'assets/images/prayer/step_6.jpg',
    titleAr: 'الجلوس بين السجدتين ثم السجدة الثانية',
    titleEn: 'Sitting Between Prostrations & 2nd Sujood',
    dhikrAr: '«رَبِّ اغْفِرْ لِي، رَبِّ اغْفِرْ لِي»',
    dhikrEn: '"Rabbighfir li, Rabbighfir li"',
    detailAr:
        'ترفع رأسك مكبّراً وتجلس مطمئناً مفترشاً رجلك اليسرى (تجلس عليها) ناصباً رجلك اليمنى وأصابعها للقبلة، ويداك على فخذيك، وتقول: «رَبِّ اغْفِرْ لِي، رَبِّ اغْفِرْ لِي»، ثم تكبر وتسجد السجدة الثانية كالأولى تماماً.',
    detailEn:
        'Rise saying Allahu Akbar and sit calmly on your left foot with the right foot upright, hands resting on thighs, saying "Rabbighfir li" twice, then perform the second prostration.',
    tipAr: 'خطأ شائع: عدم الاطمئنان بين السجدتين والعودة للسجدة الثانية بسرعة قبل استواء الظهر.',
    tipEn: 'Common mistake: Rushing back into the second Sujood without sitting completely upright.',
    evidenceAr:
        'عن حذيفة بن اليمان رضي الله عنه أن النبي ﷺ كان يقول بين السجدتين: «رَبِّ اغْفِرْ لِي، رَبِّ اغْفِرْ لِي» (رواه النسائي: ١١٤٥، وأبو داود: ٨٧٤، وصححه الألباني). وعن أبي هريرة رضي الله عنه أن النبي ﷺ قال للمسيء صلاته: «ثم ارفع حتى تطمئن جالساً، ثم اسجد حتى تطمئن ساجداً» (رواه البخاري: ٧٥٧، ومسلم: ٣٩٧).',
    evidenceEn:
        'Narrated Hudhayfah (RA): Between the two prostrations, the Prophet ﷺ used to say: "Rabbighfir li, Rabbighfir li" (An-Nasa\'i 1145, Abu Dawud 874). Narrated Abu Hurairah (RA): "Then rise until you are at ease sitting, then prostrate until you are at ease prostrating" (Bukhari 757, Muslim 397).',
  ),
  _PrayerStep(
    step: 7,
    ruling: _PrayerRuling.rukn,
    assetPath: 'assets/images/prayer/step_7.jpg',
    titleAr: 'التشهد والصلاة الإبراهيمية',
    titleEn: 'Tashahhud & Salawat on the Prophet ﷺ',
    dhikrAr: '«التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ...» + الصلاة الإبراهيمية',
    dhikrEn: 'At-Tahiyyat + Durood Ibrahim',
    detailAr:
        'بعد الركعة الثانية (التشهد الأوسط) وفي آخر الصلاة (التشهد الأخير)، تجلس وتضع يدك اليسرى مبسوطة على فخذك الأيسر، وتقبض أصابع اليمنى مشيراً بالسبابة نحو القبلة ناظراً إليها، وتقرأ التحيات، وفي التشهد الأخير تزيد الصلاة الإبراهيمية وتستعيذ بالله من أربع.',
    detailEn:
        'Sit calmly with your left hand open on your left thigh and right index finger pointing forward in Tashahhud. Recite At-Tahiyyat, and in the final sitting add Salawat Ibrahimiyyah and seek refuge from four trials.',
    tipAr: 'تنبيه: يُستحب الدعاء في آخر التشهد الأخير قبل السلام فهو من مواطن الإجابة.',
    tipEn: 'Tip: Making personal dua right before Salam is a blessed time for answered prayers.',
    evidenceAr:
        'عن عبد الله بن مسعود رضي الله عنه قال: علمني رسول الله ﷺ التشهد وكفي بين كفيه كما يعلمني السورة من القرآن: «التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلَامُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ، وَأَشْهَدُ أَنَّ مُحَمَّداً عَبْدُهُ وَرَسُولُهُ» (رواه البخاري: ٦٢٦٥، ومسلم: ٤٠٢).',
    evidenceEn:
        'Narrated Abdullah ibn Mas\'ud (RA): The Messenger of Allah ﷺ taught me the Tashahhud with my hand between his hands just as he taught me a Surah of the Quran: "At-Tahiyyatu lillahi was-salawatu wat-tayyibat..." (Sahih al-Bukhari 6265, Sahih Muslim 402).',
  ),
  _PrayerStep(
    step: 8,
    ruling: _PrayerRuling.rukn,
    assetPath: 'assets/images/prayer/step_8.jpg',
    titleAr: 'التسليم وختام الصلاة',
    titleEn: 'Tasleem (Ending the Prayer)',
    dhikrAr: '«السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ» (يميناً ثم يساراً)',
    dhikrEn: '"Assalamu alaykum wa rahmatullah" (Right then Left)',
    detailAr:
        'بعد الفراغ من التشهد الأخير والدعاء، تلتفت برأسك يميناً حتى يُرى بياض خدك الأيمن قائلاً: «السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ»، ثم تلتفت يساراً قائلاً: «السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ»، وبذلك تتم صلاتك وتبدأ أذكار ما بعد الصلاة.',
    detailEn:
        'Turn your head calmly to the right saying "Assalamu alaykum wa rahmatullah", then to the left saying "Assalamu alaykum wa rahmatullah", completing your prayer.',
    tipAr: 'سنة بعد السلام: الاستغفار ثلاثاً ثم «اللهم أنت السلام ومنك السلام تباركت يا ذا الجلال والإكرام».',
    tipEn: 'Sunnah after Salam: Say Astaghfirullah 3 times and recite the post-prayer Adhkar.',
    evidenceAr:
        'عن عامر بن سعد عن أبيه سعد بن أبي وقاص رضي الله عنه قال: «كنتُ أرى رسولَ اللهِ ﷺ يُسلِّمُ عن يمينِه وعن يسارِه حتَّى أرى بياضَ خَدِّهِ» (رواه مسلم: ٥٨٢). وعن علي بن أبي طالب رضي الله عنه عن النبي ﷺ قال: «مِفتاحُ الصَّلاةِ الطُّهورُ، وتحريمُها التَّكبيرُ، وتحليلُها التَّسليمُ» (رواه أبو داود: ٦١، والترمذي: ٣، وصححه الألباني).',
    evidenceEn:
        'Narrated Sa\'d ibn Abi Waqqas (RA): "I used to see the Messenger of Allah ﷺ giving Salam to his right and to his left until I could see the whiteness of his cheek" (Sahih Muslim 582). Narrated Ali (RA): The Prophet ﷺ said: "The key to prayer is purification, its opening is Takbir, and its closing is Tasleem" (Abu Dawud 61, Tirmidhi 3).',
  ),
];

/// دليل تعليمي مصوّر لصفة صلاة النبي ﷺ بالأحاديث الكاملة مع السند والتخريج
/// + تبويب لأركان الصلاة وواجباتها وسننها ومبطلاتها.
class PrayerGuideScreen extends StatefulWidget {
  const PrayerGuideScreen({
    super.key,
    required this.settingsController,
  });

  final SettingsController settingsController;

  @override
  State<PrayerGuideScreen> createState() => _PrayerGuideScreenState();
}

class _PrayerGuideScreenState extends State<PrayerGuideScreen> {
  late final PageController _pageCtrl;
  int _selectedTab = 0; // 0 = الشرح المصور، 1 = الأركان والواجبات والمبطلات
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
    _autoTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted) return;
      final next = (_index + 1) % _kPrayerSteps.length;
      _pageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
      if (next == _kPrayerSteps.length - 1) {
        Future<void>.delayed(const Duration(seconds: 6), () {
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
        title: Text(isArabic ? 'صفة الصلاة الصحيحة' : 'How to Pray Properly'),
        actions: [
          if (_selectedTab == 0)
            TextButton.icon(
              onPressed: _toggleAutoPlay,
              icon: Icon(
                _autoPlaying ? Icons.pause_circle_rounded : Icons.play_circle_fill_rounded,
                color: AppColors.gold,
                size: 20,
              ),
              label: Text(
                _autoPlaying
                    ? (isArabic ? 'إيقاف' : 'Pause')
                    : (isArabic ? 'عرض تلقائي' : 'Auto-Play'),
                style: const TextStyle(
                  color: AppColors.goldSoft,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // التبديل بين الشرح المصور والأركان والواجبات والمبطلات
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.emeraldSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.emeraldBorder),
                ),
                child: Row(
                  children: [
                    _PrayerGuideTab(
                      label: isArabic ? 'الشرح المصوّر خطوة بخطوة' : 'Visual Step Guide',
                      selected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
                    _PrayerGuideTab(
                      label: isArabic ? 'الأركان والواجبات والمبطلات' : 'Pillars & Rules',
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

            if (_selectedTab == 0) ...[
              // مؤشر التقدم
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: List.generate(_kPrayerSteps.length, (i) {
                    final active = i == _index;
                    final done = i < _index;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          _stopAutoPlay();
                          _pageCtrl.animateToPage(
                            i,
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOutCubic,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          height: active ? 6 : 4,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.gold
                                : done
                                    ? AppColors.goldDim
                                    : AppColors.emeraldBorder,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  itemCount: _kPrayerSteps.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final s = _kPrayerSteps[i];
                    final isRukn = s.ruling == _PrayerRuling.rukn;
                    final badgeLabel = isRukn
                        ? (isArabic ? 'ركن أساسي' : 'Pillar (Rukn)')
                        : (isArabic ? 'واجب / سنة' : 'Obligation / Sunnah');

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(6, 0, 6, 16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.emeraldCard,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.emeraldBorder),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // الصورة التوضيحية
                            AspectRatio(
                              aspectRatio: 16 / 9.5,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    s.assetPath,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: AppColors.emeraldSurface,
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.mosque_rounded,
                                        color: AppColors.gold,
                                        size: 56,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.emeraldDeep.withValues(alpha: 0.88),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: AppColors.gold),
                                      ),
                                      child: Text(
                                        isArabic
                                            ? 'الخطوة ${f(s.step)} من ${f(_kPrayerSteps.length)}'
                                            : 'Step ${s.step} / ${_kPrayerSteps.length}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.goldSoft,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    left: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isRukn
                                            ? AppColors.gold
                                            : AppColors.emeraldSurface.withValues(alpha: 0.92),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        badgeLabel,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: isRukn
                                              ? AppColors.emeraldDeep
                                              : AppColors.goldSoft,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isArabic ? s.titleAr : s.titleEn,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.goldSoft,
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // الذكر المأثور في هذا الموضع
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.emeraldSurface,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: AppColors.goldDim),
                                    ),
                                    child: Text(
                                      isArabic
                                          ? 'ماذا تقول: ${s.dhikrAr}'
                                          : 'What to say: ${s.dhikrEn}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.goldSoft,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  // الشرح التفصيلي
                                  Text(
                                    isArabic ? s.detailAr : s.detailEn,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      height: 1.7,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  // تنبيه مهم / خطأ شائع
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: const Color(0x22D4AF37),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: AppColors.goldDim),
                                    ),
                                    child: Text(
                                      isArabic ? s.tipAr : s.tipEn,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        height: 1.55,
                                        color: AppColors.goldSoft,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  // الحديث الكامل مع السند والتخريج
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.emeraldSurface,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: AppColors.emeraldBorder),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isArabic
                                              ? 'الدليل من السنة النبوية (بالسند):'
                                              : 'Prophetic Hadith Evidence:',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.gold,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          isArabic ? s.evidenceAr : s.evidenceEn,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            height: 1.65,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // أزرار التنقل أسفل العرض
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.goldSoft,
                          side: const BorderSide(color: AppColors.emeraldBorder),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _index > 0
                            ? () {
                                _stopAutoPlay();
                                _pageCtrl.previousPage(
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeOutCubic,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: Text(isArabic ? 'السابق' : 'Previous'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.emeraldDeep,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _index < _kPrayerSteps.length - 1
                            ? () {
                                _stopAutoPlay();
                                _pageCtrl.nextPage(
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeOutCubic,
                                );
                              }
                            : () {
                                _stopAutoPlay();
                                _pageCtrl.animateToPage(
                                  0,
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeOutCubic,
                                );
                              },
                        icon: Icon(
                          _index < _kPrayerSteps.length - 1
                              ? Icons.arrow_forward_rounded
                              : Icons.replay_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _index < _kPrayerSteps.length - 1
                              ? (isArabic ? 'الخطوة التالية' : 'Next Step')
                              : (isArabic ? 'إعادة العرض' : 'Replay'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Expanded(
                child: _PrayerRulesOverviewTab(isArabic: isArabic),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PrayerGuideTab extends StatelessWidget {
  const _PrayerGuideTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.gold : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: selected ? AppColors.emeraldDeep : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _PrayerRulesOverviewTab extends StatelessWidget {
  const _PrayerRulesOverviewTab({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
      children: [
        _RuleCard(
          title: isArabic
              ? 'أركان الصلاة (١٤ ركناً لا تسقط عمداً ولا سهواً)'
              : 'Pillars of Prayer (14 Arkān)',
          badge: isArabic ? 'فرض لازم' : 'Essential',
          highlight: true,
          items: isArabic
              ? const [
                  '١. القيام في الفرض مع القدرة.',
                  '٢. تكبيرة الإحرام («الله أكبر»).',
                  '٣. قراءة سورة الفاتحة في كل ركعة.',
                  '٤. الركوع في كل ركعة.',
                  '٥. الرفع من الركوع والاعتدال قائماً.',
                  '٦. السجود على الأعضاء السبعة (سجدتان).',
                  '٧. الرفع من السجود والجلوس بين السجدتين.',
                  '٨. الطمأنينة في جميع الأفعال.',
                  '٩. التشهد الأخير والجلوس له.',
                  '١٠. الصلاة على النبي ﷺ في التشهد الأخير.',
                  '١١. الترتيب بين الأركان.',
                  '١٢. التسليم.',
                ]
              : const [
                  '1. Standing in obligatory prayers if able.',
                  '2. Opening Takbir ("Allahu Akbar").',
                  '3. Reciting Surah Al-Fatihah.',
                  '4. Bowing (Ruku) & rising straight from it.',
                  '5. Prostrating on seven bones & sitting between prostrations.',
                  '6. Tranquility (Tuma\'ninah) in every posture.',
                  '7. Final Tashahhud, Salawat on the Prophet ﷺ, proper order, and Tasleem.',
                ],
          evidence: isArabic
              ? 'عن مالك بن الحويرث رضي الله عنه قال: قال رسول الله ﷺ: «صَلُّوا كَمَا رَأَيْتُمُونِي أُصَلِّي» (رواه البخاري: ٦٣١).'
              : 'Narrated Malik ibn Al-Huwayrith (RA): The Messenger of Allah ﷺ said: "Pray as you have seen me praying" (Sahih al-Bukhari 631).',
        ),
        const SizedBox(height: 12),
        _RuleCard(
          title: isArabic
              ? 'واجبات الصلاة (تُجبر بسجود السهو إذا نُسيت)'
              : 'Obligations (Wajibat — compensated by Sujood Al-Sahw)',
          badge: isArabic ? 'واجبات' : 'Obligatory',
          highlight: false,
          items: isArabic
              ? const [
                  '• جميع التكبيرات غير تكبيرة الإحرام.',
                  '• قول «سمع الله لمن حمده» للإمام والمنفرد، و«ربنا ولك الحمد» للجميع.',
                  '• قول «سبحان ربي العظيم» مرة في الركوع، و«سبحان ربي الأعلى» مرة في السجود.',
                  '• قول «رب اغفر لي» بين السجدتين.',
                  '• التشهد الأوسط والجلوس له.',
                ]
              : const [
                  '• All transition Takbirs other than the opening Takbir.',
                  '• Saying "Sami\'Allahu liman hamidah" and "Rabbana wa lakal-hamd".',
                  '• Saying "Subhana Rabbiyal-Azim" once in Ruku and "Subhana Rabbiyal-A\'la" once in Sujood.',
                  '• Saying "Rabbighfir li" between prostrations.',
                  '• Middle Tashahhud and sitting for it.',
                ],
          evidence: isArabic
              ? 'عن عبد الله بن بحينة رضي الله عنه: «أن النبي ﷺ قام من اثنتين من الظهر لم يجلس بينهما، فلما قضى صلاته سجد سجدتين قبل أن يسلم ثم سلم» (رواه البخاري: ٨٢٩، ومسلم: ٥٧٠).'
              : 'Narrated Abdullah ibn Buhainah (RA): The Prophet ﷺ omitted the middle Tashahhud by forgetfulness and compensated it with two prostrations before Salam (Bukhari 829, Muslim 570).',
        ),
        const SizedBox(height: 12),
        _RuleCard(
          title: isArabic ? 'مبطلات الصلاة' : 'Nullifiers of Prayer',
          badge: isArabic ? 'انتبه' : 'Caution',
          highlight: false,
          items: isArabic
              ? const [
                  '• انتقاض الوضوء أثناء الصلاة.',
                  '• الكلام العمد بغير مصلحة الصلاة أو الضحك بصوت (القهقهة).',
                  '• الأكل أو الشرب عمداً أثناء الصلاة.',
                  '• الحركة الكثيرة المتوالية لغير ضرورة، أو الانحراف عن القبلة عمداً.',
                  '• ترك ركن من الأركان عمداً أو انكشاف العورة عمداً.',
                ]
              : const [
                  '• Breaking Wudu during prayer.',
                  '• Intentional worldly speech or laughing aloud.',
                  '• Eating or drinking intentionally.',
                  '• Excessive continuous unnecessary movement or turning away from Qibla.',
                  '• Intentionally omitting a pillar (Rukn).',
                ],
          evidence: isArabic
              ? 'عن زيد بن أرقم رضي الله عنه قال: «كنا نتكلم في الصلاة يكلم الرجل صاحبه وهو إلى جنبه في الصلاة حتى نزلت ﴿وَقُومُوا لِلَّهِ قَانِتِينَ﴾ فأُمرنا بالسكوت ونُهينا عن الكلام» (رواه البخاري: ١٢٠٠، ومسلم: ٥٣٩).'
              : 'Narrated Zayd ibn Arqam (RA): "We used to speak in prayer until the verse {And stand before Allah devoutly obedient} was revealed, so we were commanded to remain silent and forbidden from speaking" (Bukhari 1200, Muslim 539).',
        ),
      ],
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({
    required this.title,
    required this.badge,
    required this.highlight,
    required this.items,
    required this.evidence,
  });

  final String title;
  final String badge;
  final bool highlight;
  final List<String> items;
  final String evidence;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.emeraldCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlight ? AppColors.gold : AppColors.emeraldBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.goldSoft,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: highlight ? AppColors.gold : AppColors.emeraldSurface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: highlight ? AppColors.emeraldDeep : AppColors.goldSoft,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                line,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppColors.emeraldSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.emeraldBorder),
            ),
            child: Text(
              evidence,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.6,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
