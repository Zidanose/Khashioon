enum AdhkarCategory {
  afterPrayer,
  morning,
  evening,
  sleep,
}

class DhikrItem {
  const DhikrItem({
    required this.id,
    required this.textAr,
    required this.translationEn,
    required this.count,
    this.sourceAr = '',
    this.sourceEn = '',
    this.isQuran = false,
  });

  final String id;
  final String textAr;
  final String translationEn;
  final int count;
  final String sourceAr;
  final String sourceEn;
  final bool isQuran;
}

/// عبارة منطوقة طبيعية لذكر عدد التكرار قبل قراءة الذكر صوتياً.
String spokenCountIntroAr(DhikrItem item) {
  final prefix = item.isQuran ? 'قال الله تعالى، ' : '';
  if (item.count <= 1) {
    return prefix;
  }
  switch (item.count) {
    case 3:
      return '${prefix}تُقال ثلاث مرات: ';
    case 4:
      return '${prefix}تُقال أربع مرات: ';
    case 7:
      return '${prefix}تُقال سبع مرات: ';
    case 10:
      return '${prefix}تُقال عشر مرات: ';
    case 33:
      return '${prefix}تُقال ثلاثاً وثلاثين مرة: ';
    case 100:
      return '${prefix}تُقال مائة مرة: ';
    default:
      return '${prefix}تُقال ${item.count} مرات: ';
  }
}

List<DhikrItem> adhkarForCategory(AdhkarCategory category) {
  switch (category) {
    case AdhkarCategory.afterPrayer:
      return kAfterPrayerAdhkar;
    case AdhkarCategory.morning:
      return kMorningAdhkar;
    case AdhkarCategory.evening:
      return kEveningAdhkar;
    case AdhkarCategory.sleep:
      return kSleepAdhkar;
  }
}

const DhikrItem _kAyatAlKursi = DhikrItem(
  id: 'ayat_kursi',
  isQuran: true,
  count: 1,
  sourceAr: 'آية الكرسي — سورة البقرة',
  sourceEn: 'Ayat al-Kursi — Surah Al-Baqarah',
  textAr:
      'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ.',
  translationEn:
      'Allah — there is no deity except Him, the Ever-Living, the Sustainer of all existence. Neither drowsiness overtakes Him nor sleep...',
);

const DhikrItem _kIkhlas = DhikrItem(
  id: 'ikhlas',
  isQuran: true,
  count: 3,
  sourceAr: 'سورة الإخلاص',
  sourceEn: 'Surah Al-Ikhlas',
  textAr:
      'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ.',
  translationEn:
      'Say, He is Allah, the One. Allah, the Eternal Refuge. He neither begets nor is born, nor is there to Him any equivalent.',
);

const DhikrItem _kFalaq = DhikrItem(
  id: 'falaq',
  isQuran: true,
  count: 3,
  sourceAr: 'سورة الفلق',
  sourceEn: 'Surah Al-Falaq',
  textAr:
      'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِن شَرِّ مَا خَلَقَ ۝ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ.',
  translationEn:
      'Say, I seek refuge in the Lord of daybreak, from the evil of that which He created...',
);

const DhikrItem _kNas = DhikrItem(
  id: 'nas',
  isQuran: true,
  count: 3,
  sourceAr: 'سورة الناس',
  sourceEn: 'Surah An-Nas',
  textAr:
      'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ.',
  translationEn:
      'Say, I seek refuge in the Lord of mankind, the Sovereign of mankind, the God of mankind...',
);

final List<DhikrItem> kAfterPrayerAdhkar = [
  const DhikrItem(
    id: 'ap_istighfar',
    count: 1,
    sourceAr: 'رواه مسلم',
    sourceEn: 'Sahih Muslim',
    textAr:
        'أَسْتَغْفِرُ اللَّهَ، أَسْتَغْفِرُ اللَّهَ، أَسْتَغْفِرُ اللَّهَ. اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
    translationEn:
        'I seek the forgiveness of Allah (3x). O Allah, You are Peace and from You comes peace. Blessed are You, O Possessor of majesty and honor.',
  ),
  const DhikrItem(
    id: 'ap_tahlil',
    count: 1,
    sourceAr: 'متفق عليه',
    sourceEn: 'Al-Bukhari & Muslim',
    textAr:
        'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ.',
    translationEn:
        'None has the right to be worshipped but Allah alone, without partner. O Allah, none can withhold what You give, and none can give what You withhold.',
  ),
  const DhikrItem(
    id: 'ap_tamam',
    count: 1,
    sourceAr: 'رواه مسلم',
    sourceEn: 'Sahih Muslim',
    textAr:
        'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَلَا نَعْبُدُ إِلَّا إِيَّاهُ، لَهُ النِّعْمَةُ وَلَهُ الْفَضْلُ وَلَهُ الثَّنَاءُ الْحَسَنُ، لَا إِلَهَ إِلَّا اللَّهُ مُخْلِصِينَ لَهُ الدِّينَ وَلَوْ كَرِهَ الْكَافِرُونَ.',
    translationEn:
        'None has the right to be worshipped except Allah alone; there is no power nor might except by Allah; to Him belongs all grace, favor, and goodly praise.',
  ),
  const DhikrItem(
    id: 'ap_subhan',
    count: 33,
    sourceAr: 'رواه مسلم',
    sourceEn: 'Sahih Muslim',
    textAr:
        'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَاللَّهُ أَكْبَرُ (ثلاثاً وثلاثين). لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
    translationEn:
        'Glory be to Allah, all praise is due to Allah, and Allah is the Greatest (33 times each), completing 100 with Tahlil.',
  ),
  _kAyatAlKursi,
  _kIkhlas,
  _kFalaq,
  _kNas,
  const DhikrItem(
    id: 'ap_yuhyi',
    count: 1,
    sourceAr: 'بعد الفجر والمغرب (أو عشر مرات) — رواه الترمذي',
    sourceEn: 'After Fajr & Maghrib — At-Tirmidhi',
    textAr:
        'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، يُحْيِي وَيُمِيتُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
    translationEn:
        'None has the right to be worshipped except Allah alone; He gives life and causes death, and He is over all things omnipotent.',
  ),
  const DhikrItem(
    id: 'ap_ilman',
    count: 1,
    sourceAr: 'بعد صلاة الفجر — رواه ابن ماجه',
    sourceEn: 'After Fajr Prayer — Ibn Majah',
    textAr:
        'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْماً نَافِعاً، وَرِزْقاً طَيِّباً، وَعَمَلاً مُتَقَبَّلاً.',
    translationEn:
        'O Allah, I ask You for beneficial knowledge, goodly provision, and acceptable deeds.',
  ),
  const DhikrItem(
    id: 'ap_ajirni',
    count: 7,
    sourceAr: 'بعد الفجر والمغرب — رواه أبو داود وأحمد',
    sourceEn: 'After Fajr & Maghrib — Abu Dawud & Ahmad',
    textAr: 'اللَّهُمَّ أَجِرْنِي مِنَ النَّارِ.',
    translationEn: 'O Allah, protect me from the Hellfire.',
  ),
  const DhikrItem(
    id: 'ap_ainni',
    count: 1,
    sourceAr: 'رواه أبو داود والنسائي',
    sourceEn: 'Abu Dawud & An-Nasa\'i',
    textAr: 'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ، وَشُكْرِكَ، وَحُسْنِ عِبَادَتِكَ.',
    translationEn:
        'O Allah, help me to remember You, to give thanks to You, and to worship You in the best of manners.',
  ),
];

const List<DhikrItem> kMorningAdhkar = [
  _kAyatAlKursi,
  _kIkhlas,
  _kFalaq,
  _kNas,
  DhikrItem(
    id: 'm_asbahna',
    count: 1,
    sourceAr: 'رواه مسلم',
    sourceEn: 'Sahih Muslim',
    textAr:
        'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ.',
    translationEn:
        'We have reached the morning and at this very time all sovereignty belongs to Allah, and all praise is for Allah...',
  ),
  DhikrItem(
    id: 'm_sayyid',
    count: 1,
    sourceAr: 'سيد الاستغفار — رواه البخاري',
    sourceEn: 'Master Supplication for Forgiveness — Al-Bukhari',
    textAr:
        'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
    translationEn:
        'O Allah, You are my Lord, none has the right to be worshipped except You. You created me and I am Your servant...',
  ),
  DhikrItem(
    id: 'm_bika',
    count: 1,
    sourceAr: 'رواه الترمذي',
    sourceEn: 'At-Tirmidhi',
    textAr:
        'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ.',
    translationEn:
        'O Allah, by Your leave we have reached the morning and by Your leave we reach the evening, by Your leave we live and die, and unto You is our resurrection.',
  ),
  DhikrItem(
    id: 'm_afini',
    count: 3,
    sourceAr: 'رواه أبو داود',
    sourceEn: 'Abu Dawud',
    textAr:
        'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ.',
    translationEn:
        'O Allah, grant my body health, grant my hearing health, grant my sight health. None has the right to be worshipped except You.',
  ),
  DhikrItem(
    id: 'm_bismillah',
    count: 3,
    sourceAr: 'رواه أبو داود والترمذي',
    sourceEn: 'Abu Dawud & At-Tirmidhi',
    textAr:
        'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
    translationEn:
        'In the name of Allah with whose name nothing is harmed on earth nor in the heavens, and He is the All-Hearing, the All-Knowing.',
  ),
  DhikrItem(
    id: 'm_raditu',
    count: 3,
    sourceAr: 'رواه أحمد والترمذي',
    sourceEn: 'Ahmad & At-Tirmidhi',
    textAr:
        'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.',
    translationEn:
        'I am pleased with Allah as a Lord, with Islam as a religion, and with Muhammad (peace be upon him) as a Prophet.',
  ),
  DhikrItem(
    id: 'm_hasbi',
    count: 7,
    sourceAr: 'رواه أبو داود',
    sourceEn: 'Abu Dawud',
    textAr:
        'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.',
    translationEn:
        'Allah is sufficient for me; there is no deity except Him. On Him I have relied, and He is the Lord of the Great Throne.',
  ),
  DhikrItem(
    id: 'm_hayyu',
    count: 3,
    sourceAr: 'رواه الحاكم والنسائي',
    sourceEn: 'Al-Hakim & An-Nasa\'i',
    textAr:
        'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ.',
    translationEn:
        'O Ever-Living, O Sustainer, in Your mercy I seek relief; rectify for me all of my affairs and do not leave me to myself even for the blink of an eye.',
  ),
  DhikrItem(
    id: 'm_salawat',
    count: 10,
    sourceAr: 'رواه الطبراني',
    sourceEn: 'At-Tabarani',
    textAr: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ.',
    translationEn: 'O Allah, send peace and blessings upon our Prophet Muhammad.',
  ),
];

const List<DhikrItem> kEveningAdhkar = [
  _kAyatAlKursi,
  _kIkhlas,
  _kFalaq,
  _kNas,
  DhikrItem(
    id: 'e_amsayna',
    count: 1,
    sourceAr: 'رواه مسلم',
    sourceEn: 'Sahih Muslim',
    textAr:
        'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا.',
    translationEn:
        'We have reached the evening and at this very time all sovereignty belongs to Allah, and all praise is for Allah...',
  ),
  DhikrItem(
    id: 'e_sayyid',
    count: 1,
    sourceAr: 'سيد الاستغفار — رواه البخاري',
    sourceEn: 'Master Supplication for Forgiveness — Al-Bukhari',
    textAr:
        'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
    translationEn:
        'O Allah, You are my Lord, none has the right to be worshipped except You. You created me and I am Your servant...',
  ),
  DhikrItem(
    id: 'e_bika',
    count: 1,
    sourceAr: 'رواه الترمذي',
    sourceEn: 'At-Tirmidhi',
    textAr:
        'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.',
    translationEn:
        'O Allah, by Your leave we have reached the evening and by Your leave we reach the morning, by Your leave we live and die, and unto You is our return.',
  ),
  DhikrItem(
    id: 'e_kalimat',
    count: 3,
    sourceAr: 'رواه مسلم',
    sourceEn: 'Sahih Muslim',
    textAr: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
    translationEn:
        'I seek refuge in the perfect words of Allah from the evil of what He has created.',
  ),
  DhikrItem(
    id: 'e_afini',
    count: 3,
    sourceAr: 'رواه أبو داود',
    sourceEn: 'Abu Dawud',
    textAr:
        'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ.',
    translationEn:
        'O Allah, grant my body health, grant my hearing health, grant my sight health.',
  ),
  DhikrItem(
    id: 'e_bismillah',
    count: 3,
    sourceAr: 'رواه أبو داود والترمذي',
    sourceEn: 'Abu Dawud & At-Tirmidhi',
    textAr:
        'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
    translationEn:
        'In the name of Allah with whose name nothing is harmed on earth nor in the heavens.',
  ),
  DhikrItem(
    id: 'e_raditu',
    count: 3,
    sourceAr: 'رواه أحمد والترمذي',
    sourceEn: 'Ahmad & At-Tirmidhi',
    textAr:
        'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.',
    translationEn:
        'I am pleased with Allah as a Lord, with Islam as a religion, and with Muhammad (peace be upon him) as a Prophet.',
  ),
  DhikrItem(
    id: 'e_hasbi',
    count: 7,
    sourceAr: 'رواه أبو داود',
    sourceEn: 'Abu Dawud',
    textAr:
        'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.',
    translationEn:
        'Allah is sufficient for me; there is no deity except Him.',
  ),
  DhikrItem(
    id: 'e_hayyu',
    count: 3,
    sourceAr: 'رواه الحاكم والنسائي',
    sourceEn: 'Al-Hakim & An-Nasa\'i',
    textAr:
        'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ.',
    translationEn:
        'O Ever-Living, O Sustainer, in Your mercy I seek relief.',
  ),
  DhikrItem(
    id: 'e_salawat',
    count: 10,
    sourceAr: 'رواه الطبراني',
    sourceEn: 'At-Tabarani',
    textAr: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ.',
    translationEn: 'O Allah, send peace and blessings upon our Prophet Muhammad.',
  ),
];

const List<DhikrItem> kSleepAdhkar = [
  _kAyatAlKursi,
  _kIkhlas,
  _kFalaq,
  _kNas,
  DhikrItem(
    id: 'sl_baqarah_end',
    isQuran: true,
    count: 1,
    sourceAr: 'أواخر سورة البقرة (285–286)',
    sourceEn: 'Last 2 Ayahs of Surah Al-Baqarah',
    textAr:
        'آمَنَ الرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ مِن رَّبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِّن رُّسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ ۝ لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَا إِن نَّسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِن قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنتَ مَوْلَانَا فَانصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ.',
    translationEn:
        'The Messenger has believed in what was revealed to him from his Lord, and so have the believers...',
  ),
  DhikrItem(
    id: 'sl_bismika_rabbi',
    count: 1,
    sourceAr: 'متفق عليه',
    sourceEn: 'Al-Bukhari & Muslim',
    textAr:
        'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ.',
    translationEn:
        'In Your name my Lord, I lie down and in Your name I rise; if You take my soul then have mercy on it, and if You return it then protect it as You protect Your righteous servants.',
  ),
  DhikrItem(
    id: 'sl_khalaqta',
    count: 1,
    sourceAr: 'رواه مسلم',
    sourceEn: 'Sahih Muslim',
    textAr:
        'اللَّهُمَّ إِنَّكَ خَلَقْتَ نَفْسِي وَأَنْتَ تَوَفَّاهَا لَكَ مَمَاتُهَا وَمَحْيَاهَا، إِنْ أَحْيَيْتَهَا فَاحْفَظْهَا، وَإِنْ أَمَتَّهَا فَاغْفِرْ لَهَا. اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَافِيَةَ.',
    translationEn:
        'O Allah, You created my soul and You take it; to You belong its death and life. If You keep it alive protect it, and if You cause it to die forgive it. O Allah, I ask You for well-being.',
  ),
  DhikrItem(
    id: 'sl_qini',
    count: 3,
    sourceAr: 'رواه أبو داود والترمذي',
    sourceEn: 'Abu Dawud & At-Tirmidhi',
    textAr: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.',
    translationEn:
        'O Allah, protect me from Your punishment on the Day You resurrect Your servants.',
  ),
  DhikrItem(
    id: 'sl_amutu',
    count: 1,
    sourceAr: 'رواه البخاري',
    sourceEn: 'Sahih Al-Bukhari',
    textAr: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.',
    translationEn: 'In Your name, O Allah, I die and I live.',
  ),
  DhikrItem(
    id: 'sl_atamana',
    count: 1,
    sourceAr: 'رواه مسلم',
    sourceEn: 'Sahih Muslim',
    textAr:
        'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا، وَكَفَانَا وَآوَانَا، فَكَمْ مِمَّنْ لَا كَافِيَ لَهُ وَلَا مُؤْوِيَ.',
    translationEn:
        'All praise is due to Allah who fed us, gave us drink, sufficed us, and sheltered us; how many have none to suffice or shelter them.',
  ),
  DhikrItem(
    id: 'sl_alimal_ghayb',
    count: 1,
    sourceAr: 'رواه الترمذي وأبو داود',
    sourceEn: 'At-Tirmidhi & Abu Dawud',
    textAr:
        'اللَّهُمَّ عَالِمَ الْغَيْبِ وَالشَّهَادَةِ فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي، وَمِنْ شَرِّ الشَّيْطَانِ وَشِرْكِهِ، وَأَنْ أَقْتَرِفَ عَلَى نَفْسِي سُوءًا أَوْ أَجُرَّهُ إِلَى مُسْلِمٍ.',
    translationEn:
        'O Allah, Knower of the unseen and the seen, Creator of the heavens and the earth, I seek refuge in You from the evil of myself and from the evil of Satan.',
  ),
  DhikrItem(
    id: 'sl_aslamtu',
    count: 1,
    sourceAr: 'متفق عليه',
    sourceEn: 'Al-Bukhari & Muslim',
    textAr:
        'اللَّهُمَّ أَسْلَمْتُ نَفْسِي إِلَيْكَ، وَفَوَّضْتُ أَمْرِي إِلَيْكَ، وَوَجَّهْتُ وَجْهِي إِلَيْكَ، وَأَلْجَأْتُ ظَهْرِي إِلَيْكَ، رَغْبَةً وَرَهْبَةً إِلَيْكَ، لَا مَلْجَأَ وَلَا مَنْجَا مِنْكَ إِلَّا إِلَيْكَ، آمَنْتُ بِكِتَابِكَ الَّذِي أَنْزَلْتَ وَبِنَبِيِّكَ الَّذِي أَرْسَلْتَ.',
    translationEn:
        'O Allah, I have submitted myself to You, entrusted my affair to You, turned my face to You, and relied upon You in hope and fear; there is no refuge from You except with You.',
  ),
];
