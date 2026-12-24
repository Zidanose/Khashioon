import 'dart:async';
import 'package:flutter/foundation.dart';
import 'proximity_adapter.dart';

/// الحالة الحالية للمصلي داخل جلسة الصلاة.
enum PrayerPhase {
  /// المصلي واقف أو راكع أو جالس بين السجدتين.
  praying,

  /// المصلي في حالة سجود حالياً (الوجه قريب من المستشعر).
  inSujood,

  /// أتمّ السجدة الثانية من الركعة الأخيرة (في التشهد الأخير).
  finalTashahhud,
}

/// محرك عدّ السجدات والركعات باستخدام مستشعر القرب.
///
/// القاعدة الشرعية والعملية:
/// - يبدأ المصلي في الركعة 1 (0 سجدات).
/// - عند السجدة الأولى (بعد الثبات مدة `minSujoodHold` ومراعاة `debounce`):
///   تُسجَّل السجدة 1 من الركعة الحالية (`● ○`).
/// - عند السجدة الثانية:
///   تُسجَّل السجدة 2 من الركعة الحالية (`● ●`).
/// - عند الرفع من السجدة الثانية:
///   - إذا كانت هذه الركعة الأخيرة في صلاة محددة → ينتقل لمرحلة «التشهد الأخير».
///   - وإلا (تبقّت ركعات أو في الوضع الحر) → ينتقل للركعة التالية (`currentRakah + 1`)
///     وتعود نقاط السجود إلى (`○ ○`).
class PrayerEngine extends ChangeNotifier {
  PrayerEngine({
    required this.targetRakaat,
    required ProximityAdapter proximityAdapter,
    Duration debounceDuration = const Duration(seconds: 3),
    Duration minSujoodHold = const Duration(milliseconds: 400),
    DateTime Function()? clock,
    this.onSujoodDetected,
    this.onRakahCompleted,
  })  : _proximityAdapter = proximityAdapter,
        _debounceDuration = debounceDuration,
        _minSujoodHold = minSujoodHold,
        _clock = clock ?? DateTime.now;

  final int? targetRakaat;
  final ProximityAdapter _proximityAdapter;
  final Duration _debounceDuration;
  final Duration _minSujoodHold;
  final DateTime Function() _clock;
  final void Function(int sujoodNumber, int rakahNumber)? onSujoodDetected;
  final VoidCallback? onRakahCompleted;

  StreamSubscription<bool>? _subscription;
  Timer? _holdTimer;

  int _currentRakah = 1;
  int _sujoodInCurrentRakah = 0; // 0, 1, or 2
  int _totalSujoodCount = 0;
  bool _isNear = false;
  bool _isPaused = false;
  bool _countedDuringCurrentNear = false;
  DateTime? _lastSujoodTime;
  PrayerPhase _phase = PrayerPhase.praying;

  int get currentRakah => _currentRakah;
  int get sujoodInCurrentRakah => _sujoodInCurrentRakah;
  int get totalSujoodCount => _totalSujoodCount;
  bool get isNear => _isNear;
  bool get isPaused => _isPaused;
  PrayerPhase get phase => _phase;
  bool get isFinalTashahhud => _phase == PrayerPhase.finalTashahhud;

  /// بدء الاستماع لمستشعر القرب.
  void start() {
    _subscription?.cancel();
    _subscription = _proximityAdapter.isNearStream.listen(_handleProximityEvent);
  }

  /// إيقاف مؤقت أو استئناف العدّ.
  void togglePause() {
    _isPaused = !_isPaused;
    if (_isPaused) {
      _holdTimer?.cancel();
    }
    notifyListeners();
  }

  void _handleProximityEvent(bool near) {
    if (_isPaused) return;
    _isNear = near;

    if (near) {
      _onApproach();
    } else {
      _onRise();
    }
    notifyListeners();
  }

  void _onApproach() {
    if (_phase == PrayerPhase.finalTashahhud) return;

    _countedDuringCurrentNear = false;
    _holdTimer?.cancel();

    if (_minSujoodHold <= Duration.zero) {
      _confirmSujoodIfEligible();
    } else {
      _holdTimer = Timer(_minSujoodHold, _confirmSujoodIfEligible);
    }
  }

  void _confirmSujoodIfEligible() {
    if (!_isNear || _isPaused || _countedDuringCurrentNear) return;
    if (_phase == PrayerPhase.finalTashahhud) return;

    final now = _clock();
    if (_lastSujoodTime != null &&
        now.difference(_lastSujoodTime!) < _debounceDuration) {
      // حركة سريعة أو ارتداد خلال فترة الحماية (Debounce) → تُتجاهل
      return;
    }

    _countedDuringCurrentNear = true;
    _lastSujoodTime = now;
    _totalSujoodCount++;
    _sujoodInCurrentRakah++;
    _phase = PrayerPhase.inSujood;
    onSujoodDetected?.call(_sujoodInCurrentRakah, _currentRakah);
    notifyListeners();
  }

  void _onRise() {
    _holdTimer?.cancel();

    if (_phase == PrayerPhase.finalTashahhud) return;

    if (_sujoodInCurrentRakah >= 2) {
      onRakahCompleted?.call();
      if (targetRakaat != null && _currentRakah >= targetRakaat!) {
        _phase = PrayerPhase.finalTashahhud;
      } else {
        _currentRakah++;
        _sujoodInCurrentRakah = 0;
        _phase = PrayerPhase.praying;
      }
    } else {
      _phase = PrayerPhase.praying;
    }
  }

  /// محاكاة سجدة كاملة (نزول ثم رفع) لاختبار التطبيق بسهولة.
  void simulateSujood() {
    if (_isPaused || _phase == PrayerPhase.finalTashahhud) return;

    _totalSujoodCount++;
    _sujoodInCurrentRakah++;
    _lastSujoodTime = _clock();

    if (_sujoodInCurrentRakah >= 2) {
      onRakahCompleted?.call();
      if (targetRakaat != null && _currentRakah >= targetRakaat!) {
        _phase = PrayerPhase.finalTashahhud;
      } else {
        _currentRakah++;
        _sujoodInCurrentRakah = 0;
        _phase = PrayerPhase.praying;
      }
    } else {
      _phase = PrayerPhase.praying;
    }
    notifyListeners();
  }

  /// التراجع عن آخر سجدة في حال حدوث خطأ غير مقصود.
  void undoLastSujood() {
    if (_totalSujoodCount == 0) return;

    _totalSujoodCount--;
    if (_phase == PrayerPhase.finalTashahhud) {
      _phase = PrayerPhase.praying;
      _sujoodInCurrentRakah = 1;
    } else if (_sujoodInCurrentRakah > 0) {
      _sujoodInCurrentRakah--;
    } else if (_currentRakah > 1) {
      _currentRakah--;
      _sujoodInCurrentRakah = 1;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}
