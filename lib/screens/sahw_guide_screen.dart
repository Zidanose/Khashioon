import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/settings_service.dart';

class _SahwCase {
  const _SahwCase({
    required this.titleAr,
    required this.titleEn,
    required this.whenAr,
    required this.whenEn,
    required this.actionAr,
    required this.actionEn,
    required this.timingBadgeAr,
    required this.timingBadgeEn,
    required this.evidenceAr,
    required this.evidenceEn,
  });

  final String titleAr;
  final String titleEn;
  final String whenAr;
  final String whenEn;
  final String actionAr;
  final String actionEn;
  final String timingBadgeAr;
  final String timingBadgeEn;
  final String evidenceAr;
  final String evidenceEn;
}

const List<_SahwCase> _kSahwCases = [
  _SahwCase(
    titleAr: '١. الزيادة في الصلاة',
    titleEn: '1. Adding Extra Action/Rak\'ah',
    whenAr: 'مثل أن تصلي الظهر خمس ركعات سهواً أو تزيد ركوعاً أو سجوداً.',
    whenEn: 'E.g. praying a 5th rak\'ah by mistake or adding an extra bowing/prostration.',
    actionAr:
        'إن تذكرت أثناء الزيادة تجلس فوراً وتتشهد وتسلم ثم تسجد سجدتين للسهو وتسلم. وإن تذكرت بعد السلام تسجد سجدتين ثم تسلم.',
    actionEn:
        'If remembered during the extra rak\'ah, sit immediately, finish Tashahhud, give Salam, then perform 2 Sujoods and give Salam.',
    timingBadgeAr: 'بعد السلام',
    timingBadgeEn: 'After Salam',
    evidenceAr:
        'عن علقمة عن عبد الله بن مسعود رضي الله عنه: «أنَّ رسولَ اللهِ ﷺ صلَّى الظهرَ خمساً، فقيلَ له: أَزِيدَ في الصلاةِ؟ فقال: وما ذاكَ؟ قالوا: صلَّيْتَ خمساً، فثنى رِجلَيْه، واستقبلَ القبلةَ، فسجدَ سجدتينِ ثم سلَّمَ، فلما أقبل علينا بوجهه قال: إنه لو حدث في الصلاة شيء لنبأتكم به، ولكن إنما أنا بشرٌ مثلكم أنسى كما تنسون، فإذا نسيتُ فذكِّروني» (رواه البخاري: ٤٠١ و١٢٢٦، ومسلم: ٥٧٢).',
    evidenceEn:
        'Narrated Alqamah from Abdullah ibn Mas\'ud (RA): The Messenger of Allah ﷺ prayed five rak\'ahs of Dhuhr and was asked: "Has the prayer been increased?" He said: "Why?" They said: "You prayed five." So he bent his legs, faced the Qibla, performed two prostrations, gave Salam, and said: "I am only a human being like you; I forget just as you forget, so when I forget, remind me" (Sahih al-Bukhari 401 & 1226, Sahih Muslim 572).',
  ),
  _SahwCase(
    titleAr: '٢. النقص في الصلاة (ترك واجب)',
    titleEn: '2. Omitting an Obligation (e.g. Middle Tashahhud)',
    whenAr: 'مثل نسيان التشهد الأوسط والقيام مباشرة للركعة الثالثة.',
    whenEn: 'E.g. forgetting the Middle Tashahhud and standing straight up for the 3rd rak\'ah.',
    actionAr:
        'إذا استتممت قائماً فلا ترجع للتشهد، بل أكمل صلاتك، وفي التشهد الأخير قبل أن تسلم تسجد سجدتين للسهو ثم تسلم.',
    actionEn:
        'Once fully standing, do not sit back down; complete the prayer, and before Salam perform 2 Sujoods then give Salam.',
    timingBadgeAr: 'قبل السلام',
    timingBadgeEn: 'Before Salam',
    evidenceAr:
        'عن عبد الرحمن الأعرج عن عبد الله بن بُحَيْنَةَ رضي الله عنه وهو من أصحاب النبي ﷺ: «أنَّ رسولَ اللهِ ﷺ قام في صلاةِ الظهرِ وعليه جلوسٌ (التشهد الأوسط)، فلما أتمَّ صلاتَه سجدَ سجدتينِ يُكَبِّرُ في كلِّ سجدةٍ وهو جالسٌ قبلَ أن يُسلِّمَ، وسجدهما الناسُ معه مكانَ ما نسيَ من الجلوس» (رواه البخاري: ٨٢٩ و١٢٢٤، ومسلم: ٥٧٠).',
    evidenceEn:
        'Narrated Abdur-Rahman al-A\'raj from Abdullah ibn Buhainah (RA): The Messenger of Allah ﷺ stood up after two rak\'ahs of Dhuhr without sitting for the middle Tashahhud; when he finished his prayer, he performed two prostrations saying Allahu Akbar in each while sitting before Salam, and the people prostrated with him in place of the sitting he forgot (Sahih al-Bukhari 829 & 1224, Sahih Muslim 570).',
  ),
  _SahwCase(
    titleAr: '٣. الشك في عدد الركعات (مع غلبة الظن)',
    titleEn: '3. Doubt With a Stronger Leaning',
    whenAr: 'شككت هل صليت ثلاثاً أم أربعاً، لكن يغلب على ظنك أنها أربع مثلاً.',
    whenEn: 'Unsure if you prayed 3 or 4 rak\'ahs, but you lean more strongly toward one.',
    actionAr:
        'تبني على غالب ظنك وتتم صلاتك، ثم تسلم، وبعد السلام تسجد سجدتين للسهو ثم تسلم.',
    actionEn:
        'Act upon what seems more likely, finish the prayer, give Salam, then perform 2 Sujoods and give Salam.',
    timingBadgeAr: 'بعد السلام',
    timingBadgeEn: 'After Salam',
    evidenceAr:
        'عن إبراهيم عن علقمة عن عبد الله بن مسعود رضي الله عنه قال: قال رسول الله ﷺ: «وإذا شكَّ أحدُكم في صلاتِه، فليتَحَرَّ الصَّوابَ، فليُتِمَّ عليه، ثم ليُسلِّمْ، ثم يسجدُ سجدتينِ» (رواه البخاري: ٤٠١، ومسلم: ٥٧٢).',
    evidenceEn:
        'Narrated Ibrahim from Alqamah from Abdullah ibn Mas\'ud (RA): The Messenger of Allah ﷺ said: "When one of you has doubt in his prayer, let him strive to determine what is most likely correct, complete his prayer upon that, then give Salam, and then perform two prostrations" (Sahih al-Bukhari 401, Sahih Muslim 572).',
  ),
  _SahwCase(
    titleAr: '٤. الشك في عدد الركعات (بدون ترجيح)',
    titleEn: '4. Equal Doubt (No Leaning)',
    whenAr: 'شككت هل صليت ثلاثاً أم أربعاً ولم يترجح عندك أي منهما.',
    whenEn: 'Equally unsure whether you prayed 3 or 4 rak\'ahs with no leaning either way.',
    actionAr:
        'تبني على اليقين وهو الأقل (تعتبرها ثلاثاً) وتأتي بالركعة الرابعة، ثم تسجد سجدتين للسهو قبل السلام ثم تسلم.',
    actionEn:
        'Build on certainty (the lesser number, e.g. 3), pray the 4th rak\'ah, then perform 2 Sujoods before Salam.',
    timingBadgeAr: 'قبل السلام',
    timingBadgeEn: 'Before Salam',
    evidenceAr:
        'عن عطاء بن يسار عن أبي سعيد الخدري رضي الله عنه قال: قال رسول الله ﷺ: «إذا شكَّ أحدُكم في صلاتِه، فلم يَدْرِ كم صلَّى ثلاثاً أم أربعاً، فليَطْرَحِ الشَّكَّ وليَبْنِ على ما استيقنَ، ثم يسجدُ سجدتينِ قبلَ أن يُسلِّمَ؛ فإن كان صلَّى خمساً شَفَعْنَ له صلاتَه، وإن كان صلَّى إتماماً لأربعٍ كانتا ترغيماً للشيطان» (رواه مسلم: ٥٧١).',
    evidenceEn:
        'Narrated Ata ibn Yasar from Abu Sa\'id al-Khudri (RA): The Messenger of Allah ﷺ said: "When one of you doubts in his prayer and does not know whether he prayed three or four, let him cast aside doubt and build upon what he is certain of, then prostrate twice before giving Salam; if he had prayed five they will make his prayer even, and if he prayed four completely they will be a humiliation for Shaytan" (Sahih Muslim 571).',
  ),
  _SahwCase(
    titleAr: '٥. نسيان ركن (مثل الركوع أو السجود أو الفاتحة)',
    titleEn: '5. Forgetting a Pillar (Rukn)',
    whenAr: 'تذكرت أنك نسيت سجدة أو ركوعاً في الركعة السابقة.',
    whenEn: 'Remembering you missed a bowing, prostration, or Al-Fatihah.',
    actionAr:
        'الركن لا يسقط بالسهو: إن تذكرته قبل الشروع في قراءة الركعة التالية ترجع وتأتي به وما بعده، وإن وصلت للركعة التالية فتُلغى الركعة الناقصة وتقوم الحالية مقامها، ثم تسجد للسهو.',
    actionEn:
        'A pillar cannot be skipped: return to perform it if before the next rak\'ah\'s recitation, otherwise the current rak\'ah replaces the incomplete one, then perform Sujood Al-Sahw.',
    timingBadgeAr: 'الإتيان بالركن + سجود السهو',
    timingBadgeEn: 'Perform Pillar + Sujood',
    evidenceAr:
        'عن محمد بن سيرين عن أبي هريرة رضي الله عنه قال: «صلَّى بنا رسولُ اللهِ ﷺ إحدى صلاتَيِ العشيِّ (الظهر أو العصر) ركعتين ثم سلَّم... فقال له ذو اليدين: يا رسولَ الله، أَقَصُرَتِ الصلاةُ أم نسيتَ؟ فقال النبي ﷺ: كلُّ ذلك لم يكن! فقال: قد كان بعضُ ذلك يا رسول الله. فأقبل النبي ﷺ على الناس فقال: أَصَدَقَ ذو اليدين؟ فقالوا: نعم يا رسول الله، فأتمَّ النبي ﷺ ما بقيَ من الصلاةِ ثم سجدَ سجدتينِ وهو جالسٌ بعد التسليم» (رواه البخاري: ٤٨٢ و١٢٢٩، ومسلم: ٥٧٣).',
    evidenceEn:
        'Narrated Muhammad ibn Sirin from Abu Hurairah (RA): The Messenger of Allah ﷺ led us in one of the two afternoon prayers for two rak\'ahs and gave Salam; Dhul-Yadayn asked: "Has the prayer been shortened or did you forget?" After the people confirmed, the Prophet ﷺ completed the remaining two rak\'ahs, gave Salam, and performed two prostrations of forgetfulness (Sahih al-Bukhari 482 & 1229, Sahih Muslim 573).',
  ),
];

class SahwGuideScreen extends StatelessWidget {
  const SahwGuideScreen({
    super.key,
    required this.settingsController,
  });

  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    final isArabic = settingsController.settings.languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.emeraldDeep,
      appBar: AppBar(
        title: Text(isArabic ? 'أحكام سجود السهو بالأدلة' : 'Sujood Al-Sahw Guide'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.emeraldSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.emeraldBorder),
              ),
              child: Text(
                isArabic
                    ? 'صفة سجود السهو: سجدتان كسجود الصلاة العادي، يقول فيهما «سبحان ربي الأعلى» وبينهما «رب اغفر لي»، ولا يُشترط لهما تشهد جديد.'
                    : 'How to perform it: Two prostrations just like regular prayer, saying "Subhana Rabbiyal-A\'la" in each and "Rabbighfir li" between them.',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.65,
                  color: AppColors.goldSoft,
                ),
              ),
            ),
            const SizedBox(height: 14),
            ..._kSahwCases.map((c) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.emeraldCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.emeraldBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isArabic ? c.titleAr : c.titleEn,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldSoft,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.emeraldBorder),
                          ),
                          child: Text(
                            isArabic ? c.timingBadgeAr : c.timingBadgeEn,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isArabic ? c.whenAr : c.whenEn,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isArabic ? 'المطلوب: ${c.actionAr}' : 'Action: ${c.actionEn}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.6,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.emeraldBorder),
                      ),
                      child: Text(
                        isArabic ? 'الدليل: ${c.evidenceAr}' : 'Evidence: ${c.evidenceEn}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.55,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
