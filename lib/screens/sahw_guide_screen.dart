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
        'حديث عبد الله بن مسعود رضي الله عنه أن النبي ﷺ صلى الظهر خمساً، فلما سلم قيل له: أزيد في الصلاة؟ فثنى رجليه وسجد سجدتين ثم سلم (متفق عليه).',
    evidenceEn:
        'Ibn Mas\'ud (RA): The Prophet ﷺ prayed 5 rak\'ahs of Dhuhr, then after Salam performed 2 prostrations and gave Salam (Bukhari & Muslim).',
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
        'حديث عبد الله بن بحينة رضي الله عنه أن النبي ﷺ قام من اثنتين من الظهر لم يجلس بينهما، فلما قضى صلاته سجد سجدتين قبل أن يسلم ثم سلم (متفق عليه).',
    evidenceEn:
        'Ibn Buhainah (RA): The Prophet ﷺ stood after two rak\'ahs without sitting for Tashahhud, then prostrated twice before Salam (Bukhari & Muslim).',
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
        'قال ﷺ: «وإذا شك أحدكم في صلاته فليتحرَّ الصواب، فليتم عليه، ثم ليسلم، ثم يسجد سجدتين» (متفق عليه).',
    evidenceEn:
        'Prophet ﷺ: "Let him strive to determine what is most likely correct, complete it, give Salam, then prostrate twice" (Bukhari & Muslim).',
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
        'قال ﷺ: «إذا شك أحدكم في صلاته فلم يدر كم صلى ثلاثاً أم أربعاً فليطرح الشك وليبنِ على ما استيقن، ثم يسجد سجدتين قبل أن يسلم» (رواه مسلم).',
    evidenceEn:
        'Sahih Muslim: "Let him cast aside doubt and build upon what he is certain of, then prostrate twice before Salam."',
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
        'حديث ذي اليدين رضي الله عنه أن النبي ﷺ أتم ما بقي من صلاته ثم سجد سجدتي السهو (متفق عليه).',
    evidenceEn:
        'Hadith of Dhul-Yadayn (RA): The Prophet ﷺ completed the missed rak\'ahs and then performed Sujood Al-Sahw (Bukhari & Muslim).',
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
                border: Border.all(color: AppColors.goldDim),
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
                            border: Border.all(color: AppColors.gold),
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
