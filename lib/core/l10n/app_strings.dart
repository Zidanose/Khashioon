import '../theme/app_theme.dart';
import '../../models/prayer_preset.dart';

/// نصوص التطبيق الكاملة باللغتين العربية والإنجليزية.
class AppStrings {
  const AppStrings(this.languageCode);

  final String languageCode;
  bool get isArabic => languageCode == 'ar';

  String get appName => isArabic ? 'خَاشِعُونَ' : "Khashi'oon";
  String get appSubtitle => isArabic ? 'مُعِينُ المُصَلِّي' : 'Prayer Companion';
  String get homePrompt => isArabic
      ? 'اختر الصلاة ثم ضع الهاتف أمامك في موضع السجود'
      : 'Choose a prayer, then place your phone in front of you at sujood position';

  String get offlineBanner => isArabic
      ? 'يعمل بالكامل بدون إنترنت، باستخدام مستشعر المكالمات فقط، بدون كاميرا أو حفظ بيانات.'
      : 'Works 100% offline using only the call proximity sensor — no camera, no tracking, no data saved.';

  String get settings => isArabic ? 'الإعدادات' : 'Settings';
  String get privacy => isArabic ? 'الخصوصية' : 'Privacy';
  String get language => isArabic ? 'اللغة' : 'Language';
  String get languageToggleLabel => isArabic ? 'EN' : 'عربي';

  // تذكير عدم الإزعاج
  String get dndTitle => isArabic ? 'تذكير لخشوعٍ أتمّ' : 'For Deeper Focus';
  String get dndBody => isArabic
      ? 'يُنصح بتفعيل وضع «عدم الإزعاج» في هاتفك قبل وضع الهاتف في موضع السجود، حتى لا تقطع المكالمات أو الإشعارات صلاتك.'
      : 'We recommend enabling Do Not Disturb before placing your phone on the prayer mat so calls and alerts do not interrupt your prayer.';
  String startPrayerButton(String prayerName) =>
      isArabic ? 'بدء صلاة $prayerName' : 'Start $prayerName Prayer';
  String get dndDontShowAgain => isArabic
      ? 'البدء وعدم إظهار هذا التذكير مجدداً'
      : 'Start and do not show this again';

  // شاشة الصلاة والتنبيه الحي للسجدة والركعة
  String choosePrayerKindPrompt(String id) {
    final name = prayerName(id);
    return isArabic ? 'اختر نوع صلاة $name' : 'Choose $name Prayer Type';
  }

  String dndCompactHint() => isArabic
      ? 'يُنصح بتفعيل وضع «عدم الإزعاج» قبل البدء'
      : 'Tip: Enable Do Not Disturb before starting';

  String optionKindLabel(PrayerKind kind) {
    switch (kind) {
      case PrayerKind.fard:
        return isArabic ? 'الفرض' : 'Fard (Obligatory)';
      case PrayerKind.sunnahBefore:
        return isArabic ? 'سنة قبلية' : 'Sunnah Before';
      case PrayerKind.sunnahAfter:
        return isArabic ? 'سنة بعدية' : 'Sunnah After';
      case PrayerKind.witr:
        return isArabic ? 'الوتر' : 'Witr';
      case PrayerKind.free:
        return isArabic ? 'نافلة / عدّ حر' : 'Nafl / Free';
    }
  }

  String rakaatCountLabel(int? count, {required bool useArabicDigits}) {
    if (count == null) {
      return isArabic ? 'عدّ مفتوح' : 'Open';
    }
    if (isArabic) {
      if (count == 1) return 'ركعة واحدة';
      if (count == 2) return 'ركعتان';
      final n = formatArabicNumber(count, useArabicDigits: useArabicDigits);
      return '$n ركعات';
    }
    return count == 1 ? "1 Rak'ah" : "$count Rak'ahs";
  }

  String optionKindShortLabel(PrayerKind kind) {
    switch (kind) {
      case PrayerKind.fard:
        return isArabic ? 'فرض' : 'Fard';
      case PrayerKind.sunnahBefore:
        return isArabic ? 'سنة قبلية' : 'Sunnah Before';
      case PrayerKind.sunnahAfter:
        return isArabic ? 'سنة بعدية' : 'Sunnah After';
      case PrayerKind.witr:
        return isArabic ? 'الوتر' : 'Witr';
      case PrayerKind.free:
        return isArabic ? 'نافلة' : 'Nafl';
    }
  }

  String prayerOptionScreenTitle(PrayerOption option) {
    final name = prayerName(option.prayerId);
    if (isArabic) {
      return option.prayerId == 'nafl' ? 'صلاة نافلة' : 'صلاة $name';
    }
    return option.prayerId == 'nafl' ? 'Nafl Prayer' : '$name Prayer';
  }

  String prayerScreenTitle(String id) {
    final name = prayerName(id);
    if (isArabic) {
      return id == 'nafl' ? 'صلاة نافلة' : 'صلاة $name';
    }
    return id == 'nafl' ? 'Nafl Prayer' : '$name Prayer';
  }

  String rakahOfTotal({
    required int current,
    required int? total,
    required bool useArabicDigits,
  }) {
    final cur = formatArabicNumber(
      current,
      useArabicDigits: isArabic && useArabicDigits,
    );
    if (total == null) {
      return isArabic ? 'الركعة $cur' : "Rak'ah $cur";
    }
    final tot = formatArabicNumber(
      total,
      useArabicDigits: isArabic && useArabicDigits,
    );
    return isArabic ? 'الركعة $cur من $tot' : "Rak'ah $cur of $tot";
  }

  String rakahLabel(int rakah, {required bool useArabicDigits}) {
    final n = formatArabicNumber(
      rakah,
      useArabicDigits: isArabic && useArabicDigits,
    );
    return isArabic ? 'الركعة $n' : "Rak'ah $n";
  }

  String sujoodAlert({
    required int sujood,
    required int rakah,
    required bool useArabicDigits,
    required bool isInSujoodNow,
  }) {
    final s = formatArabicNumber(
      sujood,
      useArabicDigits: isArabic && useArabicDigits,
    );
    final r = formatArabicNumber(
      rakah,
      useArabicDigits: isArabic && useArabicDigits,
    );
    if (isArabic) {
      if (sujood == 0) {
        return 'الركعة $r • بانتظار السجدة الأولى';
      }
      return isInSujoodNow
          ? 'أنت الآن في السجدة $s من الركعة $r'
          : 'السجدة $s من الركعة $r';
    } else {
      if (sujood == 0) {
        return "Rak'ah $r • Ready for Sujood 1";
      }
      return isInSujoodNow
          ? "Sujood $s of Rak'ah $r (Detected)"
          : "Sujood $s of Rak'ah $r";
    }
  }

  String middleTashahhudLabel(int rakah, {required bool useArabicDigits}) {
    final r = formatArabicNumber(
      rakah,
      useArabicDigits: isArabic && useArabicDigits,
    );
    return isArabic
        ? 'التشهد الأوسط • الركعة $r'
        : "Middle Tashahhud • Rak'ah $r";
  }

  String finalTashahhudLabel(int rakah, {required bool useArabicDigits}) {
    final r = formatArabicNumber(
      rakah,
      useArabicDigits: isArabic && useArabicDigits,
    );
    return isArabic
        ? 'التشهد الأخير • أتممت الركعة $r'
        : "Final Tashahhud • Rak'ah $r Complete";
  }

  String get pausedLabel => isArabic ? 'متوقف مؤقتاً' : 'Paused';
  String get holdToEnd =>
      isArabic ? 'اضغط مطوّلاً للإنهاء' : 'Hold to End Prayer';
  String get finishAccepted =>
      isArabic ? 'تقبّل الله • إنهاء الصلاة' : 'May Allah Accept • Finish';
  String get simulateSujood => isArabic ? 'محاكاة سجدة' : 'Simulate Sujood';
  String get undoTooltip =>
      isArabic ? 'تراجع عن آخر سجدة' : 'Undo last sujood';

  // الإعدادات
  String get sensorTestTitle =>
      isArabic ? 'فحص الاستشعار التلقائي' : 'Test Smart Dual Sensor';
  String get sensorTestNear => isArabic
      ? 'تم رصد الاقتراب بنجاح — يعمل بكفاءة'
      : 'Proximity detected — Working smoothly';
  String get sensorTestFar => isArabic
      ? 'مرّر يدك فوق الشاشة للتجربة (يعمل عن بُعد وفي الظلام تلقائياً)'
      : 'Hover your hand above the screen (Distance + Dark sensor active together)';

  String get sensorModeTitle =>
      isArabic ? 'طريقة استشعار السجود' : 'Sujood Sensing Mode';
  String get sensorModeCamera =>
      isArabic ? 'عن بُعد (١٥–٤٠ سم)' : 'Distance (15–40 cm)';
  String get sensorModeProximity =>
      isArabic ? 'مستشعر المكالمات' : 'Call Sensor (Dark)';
  String get sensorModeCameraHint => isArabic
      ? 'يحس بالاقتراب بدون تلامس عبر قياس الظل محلياً بدون تصوير.'
      : 'Senses from a comfortable distance via local light-drop only (no photos).';
  String get sensorModeProximityHint => isArabic
      ? 'يعمل في الظلام الدامس عند الاقتراب القريب من أعلى الشاشة.'
      : 'Works in pitch darkness when close to the top earpiece.';

  String get sensitivityTitle =>
      isArabic ? 'مسافة الاستشعار (الحساسية)' : 'Sensing Distance (Sensitivity)';
  String sensitivityLabel(int level) {
    if (level == 1) return isArabic ? 'قريب (~١٥ سم)' : 'Close (~15 cm)';
    if (level == 3) return isArabic ? 'بعيد (~٤٠ سم)' : 'Far (~40 cm)';
    return isArabic ? 'متوسط (~٢٥ سم)' : 'Medium (~25 cm)';
  }

  String get debounceTitle => isArabic
      ? 'الفاصل الزمني بين السجدتين'
      : 'Minimum Time Between Sujoods';
  String get debounceSub => isArabic
      ? 'يمنع احتساب الحركة السريعة كسجدتين متتاليتين.'
      : 'Prevents quick movement from being counted twice.';
  String secondsLabel(int sec, {required bool useArabicDigits}) {
    final n = formatArabicNumber(
      sec,
      useArabicDigits: isArabic && useArabicDigits,
    );
    return isArabic ? '$n ثوانٍ' : '$n sec';
  }

  String get dimScreenTitle =>
      isArabic ? 'إضاءة خافتة في شاشة الصلاة' : 'Dimmed Prayer Display';
  String get dimScreenSub => isArabic
      ? 'لون هادئ مريح للعين في الإضاءة المنخفضة'
      : 'Gentle, low-glare appearance in dark rooms';

  String get dndToggleTitle =>
      isArabic ? 'تذكير وضع «عدم الإزعاج»' : 'Do Not Disturb Reminder';
  String get dndToggleSub => isArabic
      ? 'تنبيه لطيف قبل بدء الصلاة'
      : 'Gentle reminder before starting prayer';

  String get hapticTitle =>
      isArabic ? 'اهتزاز خفيف عند السجود والركعة' : 'Gentle Haptic Feedback';
  String get hapticSub => isArabic
      ? 'اهتزاز هادئ يؤكد رصد السجدة دون صوت'
      : 'Subtle silent vibration when sujood is sensed';

  String get arabicDigitsTitle => isArabic
      ? 'استخدام الأرقام العربية (١، ٢، ٣)'
      : 'Use Eastern Arabic Numerals (١، ٢، ٣)';

  String get simulationTitle => isArabic
      ? 'وضع التجربة (محاكاة السجود)'
      : 'Test Mode (Simulate Sujood)';
  String get simulationSub => isArabic
      ? 'يُظهر زرّاً مؤقتاً لتجربة العدّ باللمس'
      : 'Shows a temporary tap button to test counting';

  String get privacyRowTitle =>
      isArabic ? 'الخصوصية وآلية العمل' : 'Privacy & How It Works';
  String get privacyRowSub => isArabic
      ? 'بدون إنترنت، بدون كاميرا، بدون تتبع'
      : 'Offline only, no camera, no tracking';

  // الصامت التلقائي لأندرويد وأتمتة آيفون (وضع الطيران / عدم الإزعاج)
  String get autoSilenceTitle => isArabic
      ? 'صامت تلقائي أثناء الصلاة (أندرويد)'
      : 'Auto Silent / DND During Prayer (Android)';
  String get autoSilenceSub => isArabic
      ? 'يمنع المكالمات والإشعارات فور البدء ويعيد الهاتف لوضعه تلقائياً عند الانتهاء'
      : 'Silences calls & alerts on start and restores automatically when finished';
  String get dndPermissionGranted => isArabic
      ? 'صلاحية «عدم الإزعاج» مفعّلة بنجاح'
      : 'Do Not Disturb access granted';
  String get dndPermissionNeeded => isArabic
      ? 'اضغط هنا لمنح صلاحية «عدم الإزعاج» (مرة واحدة)'
      : 'Tap here to grant Do Not Disturb permission (one-time)';

  String get iosAutoRowTitle => isArabic
      ? 'وضع الطيران والصامت التلقائي (آيفون)'
      : 'Auto Airplane & DND Setup (iPhone)';
  String get iosAutoRowSub => isArabic
      ? 'تفعيل وإيقاف تلقائي في ٣ خطوات عبر تطبيق الاختصارات'
      : 'Automatic on/off in 3 steps via Apple Shortcuts';

  String get iosAutoScreenTitle => isArabic
      ? 'الأتمتة التلقائية على آيفون'
      : 'iPhone Auto Silence';
  String get iosAutoIntro => isArabic
      ? 'لأن نظام iOS يحمي إعدادات وضع الطيران والصامت، يمكنك ربط تطبيق «خَاشِعُونَ» بتطبيق الاختصارات (Shortcuts) المدمج في الآيفون مرة واحدة ليعمل تلقائياً عند كل صلاة:'
      : "Because iOS protects Airplane Mode and Focus settings, link Khashi'oon once with Apple’s built-in Shortcuts app so it runs automatically every prayer:";

  String get iosStep1Title => isArabic
      ? '١. افتح تطبيق «الاختصارات» (Shortcuts)'
      : '1. Open Apple Shortcuts';
  String get iosStep1Desc => isArabic
      ? 'اختر تبويب «التحكم التلقائي» (Automation) من الأسفل ثم اضغط «+» واختر «التطبيق» (App).'
      : 'Tap the "Automation" tab at the bottom, tap "+", then choose "App".';

  String get iosStep2Title => isArabic
      ? '٢. عند فتح تطبيق «خَاشِعُونَ»'
      : "2. When Khashi'oon Is Opened";
  String get iosStep2Desc => isArabic
      ? 'اختر تطبيق «خَاشِعُونَ» مع خيار «مفتوح» (Is Opened) و«تشغيل فوري» (Run Immediately)، ثم أضف إجراء «تعيين نمط الطيران: تشغيل» أو «تعيين التركيز: عدم الإزعاج».'
      : 'Select "Khashi\'oon", choose "Is Opened" + "Run Immediately", then add "Set Airplane Mode: On" (or "Set Focus: Do Not Disturb").';

  String get iosStep3Title => isArabic
      ? '٣. عند إغلاق تطبيق «خَاشِعُونَ»'
      : "3. When Khashi'oon Is Closed";
  String get iosStep3Desc => isArabic
      ? 'كرّر نفس الخطوة مع خيار «مغلق» (Is Closed) واجعل الإجراء «إيقاف نمط الطيران» أو «إيقاف عدم الإزعاج» ليعود هاتفك طبيعياً فور انتهاء الصلاة.'
      : 'Repeat once more with "Is Closed" and set the action to "Turn Off" so your iPhone returns to normal right after prayer.';

  // شاشة الخصوصية
  String get privacyOfflineTitle =>
      isArabic ? 'يعمل بالكامل بدون إنترنت' : '100% Offline';
  String get privacyOfflineDesc => isArabic
      ? 'لا يتصل التطبيق بأي خوادم خارجية ولا يحتاج اتصالاً بالإنترنت في أي وقت.'
      : 'The app never connects to external servers and requires no internet connection.';

  String get privacySensorTitle => isArabic
      ? 'استشعار محلي بدون تصوير أو حفظ'
      : 'Local Sensing Only — Zero Recording';
  String get privacySensorDesc => isArabic
      ? 'في وضع الاستشعار عن بُعد يُستخدم مستشعر الكاميرا الأمامية لقياس تغيّر سطوع الإضاءة فقط في الذاكرة دون التقاط أو حفظ أي صور أو صوت، ويمكنك التبديل لمستشعر المكالمات في أي وقت.'
      : 'In Distance mode, the front camera measures ambient brightness changes in memory only — no photos, video, or audio are ever captured or stored. You can switch to the call proximity sensor anytime.';

  String get privacyNoDataTitle => isArabic
      ? 'لا يجمع أو يشارك أي بيانات'
      : 'No Data Collected or Shared';
  String get privacyNoDataDesc => isArabic
      ? 'لا توجد حسابات، ولا إعلانات، ولا أدوات تتبع. تُحفظ تفضيلاتك البسيطة محلياً على جهازك فقط.'
      : 'No accounts, no ads, no analytics. Only your simple preferences are stored locally on your device.';

  // أسماء الصلوات
  String prayerName(String id) {
    switch (id) {
      case 'fajr':
        return isArabic ? 'الفجر' : 'Fajr';
      case 'dhuhr':
        return isArabic ? 'الظهر' : 'Dhuhr';
      case 'asr':
        return isArabic ? 'العصر' : 'Asr';
      case 'maghrib':
        return isArabic ? 'المغرب' : 'Maghrib';
      case 'isha':
        return isArabic ? 'العشاء' : 'Isha';
      case 'nafl':
      default:
        return isArabic ? 'نافلة / حر' : 'Nafl / Free';
    }
  }

  String prayerSubtitle(String id) {
    switch (id) {
      case 'fajr':
        return isArabic ? 'الفرض وسنة قبلية' : 'Fard & Sunnah Before';
      case 'dhuhr':
        return isArabic
            ? 'الفرض والسنن القبلية والبعدية'
            : 'Fard, Before & After';
      case 'asr':
        return isArabic ? 'الفرض وسنة قبلية' : 'Fard & Sunnah Before';
      case 'maghrib':
        return isArabic ? 'الفرض وسنة بعدية' : 'Fard & Sunnah After';
      case 'isha':
        return isArabic ? 'الفرض والبعدية والوتر' : 'Fard, After & Witr';
      case 'nafl':
      default:
        return isArabic
            ? 'عدّ مفتوح للقيام والسنن'
            : 'Open counter for Sunnah & Qiyam';
    }
  }

  // التبويبات الرئيسية (v2.0)
  String get tabPrayer => isArabic ? 'الصلاة' : 'Prayer';
  String get tabPrayerTimes => isArabic ? 'المواقيت' : 'Times';
  String get tabQibla => isArabic ? 'القبلة' : 'Qibla';
  String get tabAdhkar => isArabic ? 'الأذكار' : 'Adhkar';

  // مواقيت الصلاة والمؤذن
  String get sunriseLabel => isArabic ? 'الشروق' : 'Sunrise';
  String get nextPrayerLabel => isArabic ? 'الصلاة القادمة' : 'Next Prayer';
  String get chooseCityTitle => isArabic ? 'اختر مدينتك' : 'Choose Your City';
  String get calcMethodTitle =>
      isArabic ? 'طريقة الحساب' : 'Calculation Method';
  String get detectLocationTooltip =>
      isArabic ? 'تحديد موقعي تلقائياً' : 'Detect My Location';
  String get adhanAlertTooltip =>
      isArabic ? 'تفعيل أو إيقاف تنبيه الأذان' : 'Toggle Adhan Alert';

  // بوصلة القبلة
  String get qiblaCalibrating =>
      isArabic ? 'حرّك الهاتف على شكل 8 لمعايرة البوصلة' : 'Move phone in a figure-8 to calibrate compass';
  String get qiblaAligned =>
      isArabic ? 'أنت الآن باتجاه القبلة تماماً' : 'Aligned with the Qibla';
  String qiblaTurnHint(bool turnRight) {
    if (isArabic) {
      return turnRight ? 'أدِر الهاتف قليلاً نحو اليمين' : 'أدِر الهاتف قليلاً نحو اليسار';
    }
    return turnRight ? 'Turn slightly to the right' : 'Turn slightly to the left';
  }

  String get qiblaFlatHint => isArabic
      ? 'ضع الهاتف بشكل أفقي وبعيداً عن المعادن والمغناطيس للحصول على أدق اتجاه.'
      : 'Hold your phone flat and away from metal or magnets for best accuracy.';

  // الأذكار والتسبيح
  String get adhkarHubSubtitle => isArabic
      ? 'أذكار صحيحة مع قراءة صوتية وترديد تفاعلي بدون إنترنت'
      : 'Authentic adhkar with interactive voice recitation offline';
  String get adhkarAfterPrayer =>
      isArabic ? 'أذكار بعد الصلاة' : 'After-Prayer Adhkar';
  String get adhkarAfterPrayerSub => isArabic
      ? 'الاستغفار، آية الكرسي، المعوذات، والتسبيح ٣٣'
      : 'Istighfar, Ayat al-Kursi, Mu\'awwidhat & Tasbeeh 33';
  String get adhkarMorning => isArabic ? 'أذكار الصباح' : 'Morning Adhkar';
  String get adhkarMorningSub => isArabic
      ? 'حصن المسلم اليومي عند الصباح مع الترديد الصوتي'
      : 'Daily morning remembrance with voice repeat mode';
  String get adhkarEvening => isArabic ? 'أذكار المساء' : 'Evening Adhkar';
  String get adhkarEveningSub => isArabic
      ? 'حصن المسلم عند المساء مع الترديد الصوتي'
      : 'Daily evening remembrance with voice repeat mode';
  String get adhkarSleep => isArabic ? 'أذكار النوم' : 'Sleep Adhkar';
  String get adhkarSleepSub => isArabic
      ? 'آية الكرسي، المعوذات، أواخر البقرة، وأدعية النوم الصحيحة'
      : 'Ayat al-Kursi, Mu\'awwidhat, Al-Baqarah ending & sleep duas';
  String get tasbeehTitle => isArabic ? 'السبحة والتسبيح' : 'Tasbeeh Counter';
  String get tasbeehSub => isArabic
      ? 'سبحة هادئة بأهداف ٣٣ و ٩٩ و ١٠٠ ومجموع يومي'
      : 'Calm tap counter with 33, 99, 100 targets & daily total';

  String get openAfterPrayerAdhkar => isArabic
      ? 'تقبّل الله • ابدأ أذكار بعد الصلاة'
      : 'May Allah Accept • Start After-Prayer Adhkar';

  // القراءة الصوتية للأذكار والترديد
  String get voiceSettingsTitle =>
      isArabic ? 'إعدادات القراءة والترديد' : 'Voice & Repeat Settings';
  String get modeTimedPause => isArabic ? 'فاصل زمني' : 'Timed Pause';
  String get modeTimedPauseSub => isArabic
      ? 'ينتظر ثوانٍ محددة بعد كل ذكر لترديده'
      : 'Waits a set pause after each dhikr';
  String get modeSmartListen => isArabic ? 'استماع ذكي' : 'Smart Listen';
  String get modeSmartListenSub => isArabic
      ? 'يحس بانتهاء ترديدك فينتقل تلقائياً للذكر التالي'
      : 'Senses when you finish repeating & advances';
  String get shortSmartListen => isArabic ? 'ذكي' : 'Smart';
  String get pauseIntervalLabel =>
      isArabic ? 'الفاصل الزمني للترديد' : 'Repeat Pause Interval';
  String get announceCountLabel =>
      isArabic ? 'نطق عدد التكرار قبل الذكر' : 'Announce Repetition Count';
  String get startRecitationLabel =>
      isArabic ? 'اقرأ وردد وراء التطبيق' : 'Read Aloud & Repeat';
  String get stopRecitationLabel =>
      isArabic ? 'إيقاف القراءة الصوتية' : 'Stop Voice Recitation';
  String get voiceSpeakingNow =>
      isArabic ? 'جارٍ قراءة الذكر...' : 'Reading dhikr aloud...';
  String get voiceListeningNow => isArabic
      ? 'دورك الآن — ردّد الذكر وسأنتقل تلقائياً بعد انتهائك'
      : 'Your turn — repeat now, auto-advancing when you finish';
  String voiceRepeatCountdown(String sec) => isArabic
      ? 'دورك للترديد الآن — التالي خلال $sec ثوانٍ'
      : 'Your turn to repeat — next in ${sec}s';

  String get remainingLabel => isArabic ? 'متبقٍ' : 'left';
  String get resetLabel => isArabic ? 'إعادة البدء' : 'Reset';
  String get adhkarCompletedTitle =>
      isArabic ? 'تقبّل الله ذكرك وجعله في ميزان حسناتك' : 'May Allah accept your remembrance';
  String get readAgainLabel => isArabic ? 'قراءة مرة أخرى' : 'Read Again';
  String get openTargetLabel => isArabic ? 'مفتوح' : 'Open';
  String get tapAnywhereToCount =>
      isArabic ? 'المس أي مكان في الشاشة للتسبيح' : 'Tap anywhere on screen to count';
  String get dailyTasbeehLabel => isArabic ? 'مجموع اليوم' : 'Today\'s Total';

  // أصوات المؤذن والمصحف الشريف (v2.1)
  String get tabQuran => isArabic ? 'المصحف' : 'Quran';
  String get quranTitle => isArabic ? 'المصحف الشريف' : 'Holy Quran';
  String get continueReadingLabel =>
      isArabic ? 'متابعة القراءة' : 'Continue Reading';
  String get searchSurahHint =>
      isArabic ? 'ابحث باسم السورة أو رقمها...' : 'Search by surah name or number...';
  String get toggleQuranViewTooltip =>
      isArabic ? 'تبديل بين المصحف المتصل وآية بآية' : 'Toggle Mushaf / Verse-by-Verse view';
  String get prevSurahLabel => isArabic ? 'السابقة' : 'Previous';
  String get nextSurahLabel => isArabic ? 'التالية' : 'Next';
  String bookmarkSavedMessage(int verse, {required bool useArabicDigits}) {
    final v = formatArabicNumber(verse, useArabicDigits: isArabic && useArabicDigits);
    return isArabic ? 'تم حفظ علامة الوقف عند الآية $v' : 'Bookmark saved at Ayah $v';
  }

  String get adhanVoiceTitle => isArabic ? 'صوت المؤذن' : 'Adhan Voice';
  String get previewVoiceTooltip => isArabic ? 'سماع الصوت' : 'Preview voice';
}
