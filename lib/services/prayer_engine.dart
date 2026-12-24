import 'dart:async';
import 'package:flutter/foundation.dart';
import 'proximity_adapter.dart';

/// الحالة الحالية للمصلي داخل جلسة الصلاة.
enum PrayerPhase {
  /// المصلي واقف أو راكع أو جالس بين السجدتين.
  praying,

  /// المصلي في حالة سجود حالياً (الوجه قريب من المستشعر).
  inSujood,

  /// أتمّ السجدة الثانية من الركعة الثانية في صلاة من ٣ أو ٤ ركعات (التشهد الأوسط).
  middleTashahhud,

  /// أتمّ السجدة الثانية من الركعة الأخيرة (في التشهد الأخير).
  finalTashahhud,
}

/// محرك عدّ السجدات والركعات باستخدام المستشعر الهجين (مستشعر القرب + الاستشعار عن بُعد).
class PrayerEngine extends ChangeNotifier {
  PrayerEngine({
    required this.targetRakaat,
    required ProximityAdapter proximityAdapter,
    Duration debounceDuration = const Duration(seconds: 3),
    Duration minSujoodHold = const Duration(milliseconds: 200),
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
  bool get isMiddleTashahhud => _phase == PrayerPhase.middleTashahhud;
  bool get isFinalTashahhud => _phase == PrayerPhase.finalTashahhud;
  bool get isInTashahhud => isMiddleTashahhud || isFinalTashahhud;

  bool get _shouldPauseForMiddleTashahhud =>
      targetRakaat != null && targetRakaat! >= 3 && _currentRakah == 2;

  /// بدء الاستماع للمستشعرات.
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
      return;
    }

    // عند السجود الأول بعد «التشهد الأوسط» ننتقل تلقائياً للركعة الثالثة (السجدة ١)
    if (_phase == PrayerPhase.middleTashahhud) {
      _currentRakah++;
      _sujoodInCurrentRakah = 0;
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

    if (_phase == PrayerPhase.finalTashahhud ||
        _phase == PrayerPhase.middleTashahhud) {
      return;
    }

    if (_sujoodInCurrentRakah >= 2) {
      onRakahCompleted?.call();
      if (targetRakaat != null && _currentRakah >= targetRakaat!) {
        _phase = PrayerPhase.finalTashahhud;
      } else if (_shouldPauseForMiddleTashahhud) {
        _phase = PrayerPhase.middleTashahhud;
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

    if (_phase == PrayerPhase.middleTashahhud) {
      _currentRakah++;
      _sujoodInCurrentRakah = 0;
    }

    _totalSujoodCount++;
    _sujoodInCurrentRakah++;
    _lastSujoodTime = _clock();

    if (_sujoodInCurrentRakah >= 2) {
      onRakahCompleted?.call();
      if (targetRakaat != null && _currentRakah >= targetRakaat!) {
        _phase = PrayerPhase.finalTashahhud;
      } else if (_shouldPauseForMiddleTashahhud) {
        _phase = PrayerPhase.middleTashahhud;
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
    if (_phase == PrayerPhase.finalTashahhud ||
        _phase == PrayerPhase.middleTashahhud) {
      _phase = PrayerPhase.praying;
      _sujoodInCurrentRakah = 1;
    } else if (_sujoodInCurrentRakah > 0) {
      _sujoodInCurrentRakah--;
      if (_sujoodInCurrentRakah == 0 &&
          _currentRakah == 3 &&
          targetRakaat != null &&
          targetRakaat! >= 3) {
        _currentRakah = 2;
        _sujoodInCurrentRakah = 2;
        _phase = PrayerPhase.middleTashahhud;
      }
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
