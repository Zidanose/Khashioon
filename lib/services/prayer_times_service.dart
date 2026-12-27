import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CityLocation {
  const CityLocation({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.lat,
    required this.lng,
    required this.defaultMethod,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final double lat;
  final double lng;
  final String defaultMethod;
}

const List<CityLocation> kPresetCities = [
  CityLocation(id: 'cairo', nameAr: 'القاهرة', nameEn: 'Cairo', lat: 30.0444, lng: 31.2357, defaultMethod: 'egyptian'),
  CityLocation(id: 'alexandria', nameAr: 'الإسكندرية', nameEn: 'Alexandria', lat: 31.2001, lng: 29.9187, defaultMethod: 'egyptian'),
  CityLocation(id: 'makkah', nameAr: 'مكة المكرمة', nameEn: 'Makkah', lat: 21.4225, lng: 39.8262, defaultMethod: 'umm_al_qura'),
  CityLocation(id: 'madinah', nameAr: 'المدينة المنورة', nameEn: 'Madinah', lat: 24.4672, lng: 39.6111, defaultMethod: 'umm_al_qura'),
  CityLocation(id: 'riyadh', nameAr: 'الرياض', nameEn: 'Riyadh', lat: 24.7136, lng: 46.6753, defaultMethod: 'umm_al_qura'),
  CityLocation(id: 'jeddah', nameAr: 'جدة', nameEn: 'Jeddah', lat: 21.4858, lng: 39.1925, defaultMethod: 'umm_al_qura'),
  CityLocation(id: 'dubai', nameAr: 'دبي', nameEn: 'Dubai', lat: 25.2048, lng: 55.2708, defaultMethod: 'dubai'),
  CityLocation(id: 'abudhabi', nameAr: 'أبوظبي', nameEn: 'Abu Dhabi', lat: 24.4539, lng: 54.3773, defaultMethod: 'dubai'),
  CityLocation(id: 'doha', nameAr: 'الدوحة', nameEn: 'Doha', lat: 25.2854, lng: 51.5310, defaultMethod: 'qatar'),
  CityLocation(id: 'kuwait', nameAr: 'الكويت', nameEn: 'Kuwait', lat: 29.3759, lng: 47.9774, defaultMethod: 'kuwait'),
  CityLocation(id: 'manama', nameAr: 'المنامة', nameEn: 'Manama', lat: 26.2285, lng: 50.5860, defaultMethod: 'umm_al_qura'),
  CityLocation(id: 'muscat', nameAr: 'مسقط', nameEn: 'Muscat', lat: 23.5880, lng: 58.3829, defaultMethod: 'umm_al_qura'),
  CityLocation(id: 'amman', nameAr: 'عمّان', nameEn: 'Amman', lat: 31.9454, lng: 35.9284, defaultMethod: 'muslim_world_league'),
  CityLocation(id: 'jerusalem', nameAr: 'القدس', nameEn: 'Jerusalem', lat: 31.7683, lng: 35.2137, defaultMethod: 'muslim_world_league'),
  CityLocation(id: 'beirut', nameAr: 'بيروت', nameEn: 'Beirut', lat: 33.8938, lng: 35.5018, defaultMethod: 'muslim_world_league'),
  CityLocation(id: 'damascus', nameAr: 'دمشق', nameEn: 'Damascus', lat: 33.5138, lng: 36.2765, defaultMethod: 'muslim_world_league'),
  CityLocation(id: 'baghdad', nameAr: 'بغداد', nameEn: 'Baghdad', lat: 33.3152, lng: 44.3661, defaultMethod: 'muslim_world_league'),
  CityLocation(id: 'casablanca', nameAr: 'الدار البيضاء', nameEn: 'Casablanca', lat: 33.5731, lng: -7.5898, defaultMethod: 'muslim_world_league'),
  CityLocation(id: 'tunis', nameAr: 'تونس', nameEn: 'Tunis', lat: 36.8065, lng: 10.1815, defaultMethod: 'muslim_world_league'),
  CityLocation(id: 'algiers', nameAr: 'الجزائر', nameEn: 'Algiers', lat: 36.7538, lng: 3.0588, defaultMethod: 'muslim_world_league'),
  CityLocation(id: 'khartoum', nameAr: 'الخرطوم', nameEn: 'Khartoum', lat: 15.5007, lng: 32.5599, defaultMethod: 'egyptian'),
  CityLocation(id: 'istanbul', nameAr: 'إسطنبول', nameEn: 'Istanbul', lat: 41.0082, lng: 28.9784, defaultMethod: 'turkey'),
  CityLocation(id: 'london', nameAr: 'لندن', nameEn: 'London', lat: 51.5072, lng: -0.1276, defaultMethod: 'muslim_world_league'),
  CityLocation(id: 'new_york', nameAr: 'نيويورك', nameEn: 'New York', lat: 40.7128, lng: -74.0060, defaultMethod: 'north_america'),
];

class PrayerTimeEntry {
  const PrayerTimeEntry({
    required this.key,
    required this.time,
    required this.hasAdhanToggle,
  });

  final String key; // fajr, sunrise, dhuhr, asr, maghrib, isha
  final DateTime time;
  final bool hasAdhanToggle;
}

class NextPrayerInfo {
  const NextPrayerInfo({
    required this.key,
    required this.time,
    required this.remaining,
  });

  final String key;
  final DateTime time;
  final Duration remaining;
}

class AdhanVoiceOption {
  const AdhanVoiceOption({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.assetPath,
    required this.rawResourceName,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String? assetPath;
  final String? rawResourceName;
}

const List<AdhanVoiceOption> kAdhanVoices = [
  AdhanVoiceOption(
    id: 'adhan_naqshabandi',
    nameAr: 'الشيخ سيد النقشبندي',
    nameEn: 'Sheikh Sayed El-Naqshabandi',
    assetPath: 'audio/adhan_naqshabandi.mp3',
    rawResourceName: 'adhan_naqshabandi',
  ),
  AdhanVoiceOption(
    id: 'adhan_makkah',
    nameAr: 'أذان الحرم المكي (مكة المكرمة)',
    nameEn: 'Masjid Al-Haram Adhan (Makkah)',
    assetPath: 'audio/adhan_makkah.mp3',
    rawResourceName: 'adhan_makkah',
  ),
  AdhanVoiceOption(
    id: 'adhan_abdulrahman',
    nameAr: 'الشيخ عبد الرحمن مسعد',
    nameEn: 'Sheikh Abdul Rahman Mossad',
    assetPath: 'audio/adhan_abdulrahman.mp3',
    rawResourceName: 'adhan_abdulrahman',
  ),
  AdhanVoiceOption(
    id: 'default_tone',
    nameAr: 'نغمة إشعار هادئة فقط',
    nameEn: 'Gentle Notification Only',
    assetPath: null,
    rawResourceName: null,
  ),
];

class PrayerTimesController extends ChangeNotifier {
  static const _kLat = 'pt_lat';
  static const _kLng = 'pt_lng';
  static const _kCityAr = 'pt_city_ar';
  static const _kCityEn = 'pt_city_en';
  static const _kMethod = 'pt_method';
  static const _kUsingGps = 'pt_using_gps';
  static const _kVoice = 'pt_adhan_voice';
  static const _kAlertPrefix = 'pt_alert_';

  double _lat = 30.0444;
  double _lng = 31.2357;
  String _cityAr = 'القاهرة';
  String _cityEn = 'Cairo';
  String _methodKey = 'egyptian';
  String _voiceId = 'adhan_naqshabandi';
  bool _usingGps = false;
  bool _locating = false;
  String? _locationError;

  final Map<String, bool> _alertsEnabled = {
    'fajr': true,
    'dhuhr': true,
    'asr': true,
    'maghrib': true,
    'isha': true,
  };

  double get lat => _lat;
  double get lng => _lng;
  String get methodKey => _methodKey;
  String get voiceId => _voiceId;
  bool get usingGps => _usingGps;
  bool get locating => _locating;
  String? get locationError => _locationError;

  AdhanVoiceOption get selectedVoice => kAdhanVoices.firstWhere(
        (v) => v.id == _voiceId,
        orElse: () => kAdhanVoices.first,
      );

  String cityName(bool isArabic) => isArabic ? _cityAr : _cityEn;

  bool isAlertEnabled(String prayerKey) => _alertsEnabled[prayerKey] ?? false;

  double get qiblaDirection => Qibla(Coordinates(_lat, _lng)).direction;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _lat = prefs.getDouble(_kLat) ?? 30.0444;
    _lng = prefs.getDouble(_kLng) ?? 31.2357;
    _cityAr = prefs.getString(_kCityAr) ?? 'القاهرة';
    _cityEn = prefs.getString(_kCityEn) ?? 'Cairo';
    _methodKey = prefs.getString(_kMethod) ?? 'egyptian';
    _voiceId = prefs.getString(_kVoice) ?? 'adhan_naqshabandi';
    _usingGps = prefs.getBool(_kUsingGps) ?? false;
    for (final key in _alertsEnabled.keys) {
      _alertsEnabled[key] = prefs.getBool('$_kAlertPrefix$key') ?? true;
    }
    notifyListeners();
  }

  Future<void> setAdhanVoice(String voiceId) async {
    _voiceId = voiceId;
    await _save();
    notifyListeners();
  }

  Future<void> selectCity(CityLocation city) async {
    _lat = city.lat;
    _lng = city.lng;
    _cityAr = city.nameAr;
    _cityEn = city.nameEn;
    _methodKey = city.defaultMethod;
    _usingGps = false;
    _locationError = null;
    await _save();
    notifyListeners();
  }

  Future<void> setCalculationMethod(String methodKey) async {
    _methodKey = methodKey;
    await _save();
    notifyListeners();
  }

  Future<void> toggleAlert(String prayerKey) async {
    _alertsEnabled[prayerKey] = !(_alertsEnabled[prayerKey] ?? false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_kAlertPrefix$prayerKey', _alertsEnabled[prayerKey]!);
    notifyListeners();
  }

  Future<bool> detectGpsLocation({required bool isArabic}) async {
    _locating = true;
    _locationError = null;
    notifyListeners();

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationError = isArabic
            ? 'خدمة الموقع (GPS) غير مفعّلة على الجهاز.'
            : 'Location services (GPS) are disabled.';
        return false;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _locationError = isArabic
            ? 'لم يتم منح إذن الموقع. يمكنك اختيار مدينتك يدوياً.'
            : 'Location permission denied. You can choose your city manually.';
        return false;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 12),
        ),
      );
      _lat = pos.latitude;
      _lng = pos.longitude;
      _cityAr = 'موقعي الحالي';
      _cityEn = 'Current Location';
      _usingGps = true;
      await _save();
      return true;
    } catch (_) {
      _locationError = isArabic
          ? 'تعذّر تحديد الموقع الآن. يمكنك اختيار مدينتك يدوياً.'
          : 'Could not determine location. You can pick your city manually.';
      return false;
    } finally {
      _locating = false;
      notifyListeners();
    }
  }

  CalculationParameters _buildParams() {
    switch (_methodKey) {
      case 'umm_al_qura':
        return CalculationMethod.umm_al_qura.getParameters();
      case 'muslim_world_league':
        return CalculationMethod.muslim_world_league.getParameters();
      case 'dubai':
        return CalculationMethod.dubai.getParameters();
      case 'kuwait':
        return CalculationMethod.kuwait.getParameters();
      case 'qatar':
        return CalculationMethod.qatar.getParameters();
      case 'north_america':
        return CalculationMethod.north_america.getParameters();
      case 'karachi':
        return CalculationMethod.karachi.getParameters();
      case 'turkey':
        return CalculationMethod.turkey.getParameters();
      case 'egyptian':
      default:
        return CalculationMethod.egyptian.getParameters();
    }
  }

  PrayerTimes prayerTimesForDate(DateTime date) {
    final coords = Coordinates(_lat, _lng);
    final dc = DateComponents.from(date);
    return PrayerTimes(coords, dc, _buildParams());
  }

  List<PrayerTimeEntry> entriesForDate(DateTime date) {
    final pt = prayerTimesForDate(date);
    return [
      PrayerTimeEntry(key: 'fajr', time: pt.fajr, hasAdhanToggle: true),
      PrayerTimeEntry(key: 'sunrise', time: pt.sunrise, hasAdhanToggle: false),
      PrayerTimeEntry(key: 'dhuhr', time: pt.dhuhr, hasAdhanToggle: true),
      PrayerTimeEntry(key: 'asr', time: pt.asr, hasAdhanToggle: true),
      PrayerTimeEntry(key: 'maghrib', time: pt.maghrib, hasAdhanToggle: true),
      PrayerTimeEntry(key: 'isha', time: pt.isha, hasAdhanToggle: true),
    ];
  }

  NextPrayerInfo nextPrayer(DateTime now) {
    final today = entriesForDate(now);
    for (final entry in today) {
      if (entry.key == 'sunrise') continue;
      if (entry.time.isAfter(now)) {
        return NextPrayerInfo(
          key: entry.key,
          time: entry.time,
          remaining: entry.time.difference(now),
        );
      }
    }
    final tomorrow = prayerTimesForDate(now.add(const Duration(days: 1)));
    return NextPrayerInfo(
      key: 'fajr',
      time: tomorrow.fajr,
      remaining: tomorrow.fajr.difference(now),
    );
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setDouble(_kLat, _lat),
      prefs.setDouble(_kLng, _lng),
      prefs.setString(_kCityAr, _cityAr),
      prefs.setString(_kCityEn, _cityEn),
      prefs.setString(_kMethod, _methodKey),
      prefs.setString(_kVoice, _voiceId),
      prefs.setBool(_kUsingGps, _usingGps),
    ]);
  }
}
