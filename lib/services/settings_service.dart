import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// إعدادات المستخدم المحفوظة محلياً على الجهاز بدون إنترنت.
class AppSettings {
  const AppSettings({
    this.languageCode = 'ar',
    this.sensorMode = 'camera',
    this.distanceSensitivity = 3,
    this.debounceSeconds = 3,
    this.minSujoodHoldMs = 0,
    this.hapticFeedback = true,
    this.showDndReminder = true,
    this.autoDndAndroid = true,
    this.dimScreen = true,
    this.useArabicDigits = true,
    this.simulationMode = false,
    this.voiceDhikrEnabled = false,
    this.voiceDhikrIntervalMinutes = 30,
  });

  /// لغة التطبيق: 'ar' للعربية أو 'en' للإنجليزية.
  final String languageCode;

  /// طريقة الاستشعار: 'camera' (عن بُعد 15–40 سم) أو 'proximity' (مستشعر المكالمات).
  final String sensorMode;

  /// حساسية مسافة الاستشعار عن بُعد: 1 قريب، 2 متوسط، 3 بعيد.
  final int distanceSensitivity;

  /// الحد الأدنى للزمن بين سجدتين (بالثواني) لتجنب العدّ بالخطأ.
  final int debounceSeconds;

  /// مدة الثبات أمام المستشعر (بالملي ثانية) لتجاهل مرور اليد السريع.
  final int minSujoodHoldMs;

  /// اهتزاز خفيف جداً عند استشعار السجدة وإتمام الركعة (بدون صوت).
  final bool hapticFeedback;

  /// عرض تذكير تفعيل وضع «عدم الإزعاج» قبل بدء الصلاة.
  final bool showDndReminder;

  /// تفعيل الصامت / عدم الإزعاج تلقائياً أثناء الصلاة على أندرويد واستعادته بعدها.
  final bool autoDndAndroid;

  /// تعتيم رقم الركعة على الخلفية السوداء لراحة العين في الظلام.
  final bool dimScreen;

  /// عرض الأرقام بصيغة عربية (١، ٢، ٣) أو إنجليزية (1, 2, 3).
  final bool useArabicDigits;

  /// إظهار زر محاكاة السجدة في شاشة الصلاة لتجربة التطبيق بدون مستشعر.
  final bool simulationMode;

  /// تفعيل التذكير الصوتي في الخلفية («صلِّ على النبي» و«وحّد الله»).
  final bool voiceDhikrEnabled;

  /// الفاصل الزمني للتذكير الصوتي الخلفي بالدقائق (15 / 30 / 60 / 120).
  final int voiceDhikrIntervalMinutes;

  AppSettings copyWith({
    String? languageCode,
    String? sensorMode,
    int? distanceSensitivity,
    int? debounceSeconds,
    int? minSujoodHoldMs,
    bool? hapticFeedback,
    bool? showDndReminder,
    bool? autoDndAndroid,
    bool? dimScreen,
    bool? useArabicDigits,
    bool? simulationMode,
    bool? voiceDhikrEnabled,
    int? voiceDhikrIntervalMinutes,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      sensorMode: sensorMode ?? this.sensorMode,
      distanceSensitivity: distanceSensitivity ?? this.distanceSensitivity,
      debounceSeconds: debounceSeconds ?? this.debounceSeconds,
      minSujoodHoldMs: minSujoodHoldMs ?? this.minSujoodHoldMs,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      showDndReminder: showDndReminder ?? this.showDndReminder,
      autoDndAndroid: autoDndAndroid ?? this.autoDndAndroid,
      dimScreen: dimScreen ?? this.dimScreen,
      useArabicDigits: useArabicDigits ?? this.useArabicDigits,
      simulationMode: simulationMode ?? this.simulationMode,
      voiceDhikrEnabled: voiceDhikrEnabled ?? this.voiceDhikrEnabled,
      voiceDhikrIntervalMinutes:
          voiceDhikrIntervalMinutes ?? this.voiceDhikrIntervalMinutes,
    );
  }
}

class SettingsController extends ChangeNotifier {
  static const _kLang = 'language_code';
  static const _kSensorMode = 'sensor_mode';
  static const _kSensitivity = 'distance_sensitivity';
  static const _kDebounce = 'debounce_seconds';
  static const _kHoldMs = 'min_sujood_hold_ms';
  static const _kHaptic = 'haptic_feedback';
  static const _kDnd = 'show_dnd_reminder';
  static const _kAutoDnd = 'auto_dnd_android';
  static const _kDim = 'dim_screen';
  static const _kArabicDigits = 'use_arabic_digits';
  static const _kSimulation = 'simulation_mode';
  static const _kVoiceDhikrEnabled = 'voice_dhikr_enabled';
  static const _kVoiceDhikrInterval = 'voice_dhikr_interval_min';

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _settings = AppSettings(
      languageCode: prefs.getString(_kLang) ?? 'ar',
      sensorMode: prefs.getString(_kSensorMode) ?? 'camera',
      distanceSensitivity: 3, // مثبّت في الخلفية على مسافة ~40 سم
      debounceSeconds: prefs.getInt(_kDebounce) ?? 3,
      minSujoodHoldMs: 0, // استجابة فورية بدون تأخير قراءة أثناء السجود
      hapticFeedback: prefs.getBool(_kHaptic) ?? true,
      showDndReminder: prefs.getBool(_kDnd) ?? true,
      autoDndAndroid: prefs.getBool(_kAutoDnd) ?? true,
      dimScreen: prefs.getBool(_kDim) ?? true,
      useArabicDigits: prefs.getBool(_kArabicDigits) ?? true,
      simulationMode: prefs.getBool(_kSimulation) ?? false,
      voiceDhikrEnabled: prefs.getBool(_kVoiceDhikrEnabled) ?? false,
      voiceDhikrIntervalMinutes: prefs.getInt(_kVoiceDhikrInterval) ?? 30,
    );
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    final nextLang = _settings.languageCode == 'ar' ? 'en' : 'ar';
    await update(_settings.copyWith(languageCode: nextLang));
  }

  Future<void> update(AppSettings next) async {
    _settings = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_kLang, next.languageCode),
      prefs.setString(_kSensorMode, next.sensorMode),
      prefs.setInt(_kSensitivity, next.distanceSensitivity),
      prefs.setInt(_kDebounce, next.debounceSeconds),
      prefs.setInt(_kHoldMs, next.minSujoodHoldMs),
      prefs.setBool(_kHaptic, next.hapticFeedback),
      prefs.setBool(_kDnd, next.showDndReminder),
      prefs.setBool(_kAutoDnd, next.autoDndAndroid),
      prefs.setBool(_kDim, next.dimScreen),
      prefs.setBool(_kArabicDigits, next.useArabicDigits),
      prefs.setBool(_kSimulation, next.simulationMode),
      prefs.setBool(_kVoiceDhikrEnabled, next.voiceDhikrEnabled),
      prefs.setInt(_kVoiceDhikrInterval, next.voiceDhikrIntervalMinutes),
    ]);
  }
}
