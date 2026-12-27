import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../models/adhkar_data.dart';

enum AdhkarAdvanceMode {
  /// فاصل زمني محدد بين كل ذكر والآخر ليتمكن المستخدم من الترديد.
  timedPause,

  /// استماع ذكي محلي: يقرأ التطبيق الذكر ثم يستمع للمستخدم وينتقل تلقائياً بعد انتهائه من الترديد.
  smartListen,
}

enum VoiceRecitationPhase {
  idle,
  speaking,
  waitingForRepeat,
  listeningToUser,
}

/// خدمة قراءة الأذكار صوتياً مع الترديد (بفاصل زمني أو باستماع ذكي محلي).
class AdhkarVoiceController extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();

  bool _ttsReady = false;
  bool _sttAvailable = false;
  bool _isPlaying = false;
  bool _disposed = false;
  int _sessionToken = 0;

  AdhkarAdvanceMode _mode = AdhkarAdvanceMode.timedPause;
  int _pauseSeconds = 5;
  bool _announceCount = true;

  VoiceRecitationPhase _phase = VoiceRecitationPhase.idle;
  int _countdownRemaining = 0;
  String? _statusNote;
  Timer? _countdownTimer;

  bool get isPlaying => _isPlaying;
  AdhkarAdvanceMode get mode => _mode;
  int get pauseSeconds => _pauseSeconds;
  bool get announceCount => _announceCount;
  VoiceRecitationPhase get phase => _phase;
  int get countdownRemaining => _countdownRemaining;
  String? get statusNote => _statusNote;

  Future<void> _ensureTts() async {
    if (_ttsReady) return;
    try {
      await _tts.setLanguage('ar-SA');
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.0);
      await _tts.awaitSpeakCompletion(true);
      _ttsReady = true;
    } catch (e) {
      debugPrint('TTS init error: $e');
    }
  }

  Future<bool> _ensureStt() async {
    if (_sttAvailable) return true;
    try {
      _sttAvailable = await _stt.initialize(
        onError: (e) => debugPrint('STT error: ${e.errorMsg}'),
      );
      return _sttAvailable;
    } catch (e) {
      debugPrint('STT init error: $e');
      return false;
    }
  }

  void setMode(AdhkarAdvanceMode next) {
    if (_mode == next) return;
    _mode = next;
    _statusNote = null;
    notifyListeners();
  }

  void setPauseSeconds(int seconds) {
    _pauseSeconds = seconds.clamp(2, 20);
    notifyListeners();
  }

  void setAnnounceCount(bool value) {
    _announceCount = value;
    notifyListeners();
  }

  /// بدء القراءة التفاعلية انطلاقاً من الذكر الحالي.
  /// [getCurrentItem] تعيد الذكر الحالي (أو null عند الانتهاء).
  /// [isFirstRepetitionOfCurrent] لمعرفة هل نذكر العدد ("تُقال ٣ مرات") أم لا.
  /// [onStepComplete] تُستدعى بعد انتهاء ترديد المستخدم لزيادة العداد والانتقال للذكر التالي.
  Future<void> start({
    required DhikrItem? Function() getCurrentItem,
    required bool Function() isFirstRepetitionOfCurrent,
    required Future<void> Function() onStepComplete,
    required bool isArabic,
  }) async {
    await stop();
    final token = ++_sessionToken;
    _isPlaying = true;
    _statusNote = null;
    notifyListeners();

    await _ensureTts();

    while (_isPlaying && !_disposed && token == _sessionToken) {
      final item = getCurrentItem();
      if (item == null) break;

      final isFirstRep = isFirstRepetitionOfCurrent();
      final spokenText = (isFirstRep && _announceCount)
          ? '${spokenCountIntroAr(item)}${item.textAr}'
          : item.textAr;

      // 1. قراءة الذكر بصوت هادئ
      _phase = VoiceRecitationPhase.speaking;
      _countdownRemaining = 0;
      notifyListeners();

      try {
        await _tts.speak(spokenText);
      } catch (e) {
        debugPrint('TTS speak error: $e');
      }

      if (!_isPlaying || _disposed || token != _sessionToken) break;

      // 2. انتظار ترديد المستخدم (إما بالاستماع الذكي أو بالفاصل الزمني)
      if (_mode == AdhkarAdvanceMode.smartListen) {
        final listened = await _listenForUserRecitation(
          token: token,
          isArabic: isArabic,
        );
        if (!listened && _isPlaying && !_disposed && token == _sessionToken) {
          // تراجع تلقائي للفاصل الزمني إذا لم يتوفر الميكروفون أو الإذن
          await _waitTimedPause(token: token, item: item);
        }
      } else {
        await _waitTimedPause(token: token, item: item);
      }

      if (!_isPlaying || _disposed || token != _sessionToken) break;

      // 3. احتساب التكرار والانتقال للذكر التالي
      await onStepComplete();
    }

    if (token == _sessionToken && !_disposed) {
      _isPlaying = false;
      _phase = VoiceRecitationPhase.idle;
      _countdownRemaining = 0;
      notifyListeners();
    }
  }

  Future<bool> _listenForUserRecitation({
    required int token,
    required bool isArabic,
  }) async {
    final ready = await _ensureStt();
    if (!ready) {
      _statusNote = isArabic
          ? 'تعذّر تشغيل الاستماع الصوتي — تم التبديل مؤقتاً للفاصل الزمني.'
          : 'Voice sensing unavailable — using timed pause instead.';
      notifyListeners();
      return false;
    }

    _phase = VoiceRecitationPhase.listeningToUser;
    _statusNote = null;
    notifyListeners();

    final completer = Completer<void>();
    var heardSpeech = false;
    Timer? silenceFallback;

    void finish() {
      silenceFallback?.cancel();
      if (!completer.isCompleted) completer.complete();
    }

    // مهلة أمان قصوى حتى لا يتوقف التطبيق للأبد إن لم يتكلم المستخدم
    silenceFallback = Timer(Duration(seconds: _pauseSeconds + 14), finish);

    try {
      await _stt.listen(
        localeId: 'ar_EG',
        listenFor: const Duration(seconds: 22),
        pauseFor: const Duration(milliseconds: 1800),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
        ),
        onResult: (result) {
          if (result.recognizedWords.trim().isNotEmpty) {
            heardSpeech = true;
          }
          if (result.finalResult && heardSpeech) {
            finish();
          }
        },
      );

      // مراقبة توقف الاستماع بعد صمت المستخدم
      Timer.periodic(const Duration(milliseconds: 300), (t) {
        if (!_isPlaying || _disposed || token != _sessionToken) {
          t.cancel();
          finish();
          return;
        }
        if (!_stt.isListening && (heardSpeech || completer.isCompleted)) {
          t.cancel();
          finish();
        }
      });

      await completer.future;
      if (_stt.isListening) {
        await _stt.stop();
      }
      return true;
    } catch (e) {
      debugPrint('STT listen failed: $e');
      finish();
      return false;
    }
  }

  Future<void> _waitTimedPause({
    required int token,
    required DhikrItem item,
  }) async {
    // في النصوص الطويلة مثل آية الكرسي نضيف ثواني إضافية تلقائياً لراحة القارئ
    final extraForLongText = item.textAr.length > 140 ? 4 : 0;
    final totalSec = _pauseSeconds + extraForLongText;

    _phase = VoiceRecitationPhase.waitingForRepeat;
    _countdownRemaining = totalSec;
    notifyListeners();

    final completer = Completer<void>();
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPlaying || _disposed || token != _sessionToken) {
        timer.cancel();
        if (!completer.isCompleted) completer.complete();
        return;
      }
      _countdownRemaining--;
      if (_countdownRemaining <= 0) {
        timer.cancel();
        _countdownRemaining = 0;
        notifyListeners();
        if (!completer.isCompleted) completer.complete();
      } else {
        notifyListeners();
      }
    });

    await completer.future;
  }

  Future<void> stop() async {
    _sessionToken++;
    _isPlaying = false;
    _phase = VoiceRecitationPhase.idle;
    _countdownRemaining = 0;
    _countdownTimer?.cancel();
    _countdownTimer = null;
    try {
      await _tts.stop();
    } catch (_) {}
    try {
      if (_stt.isListening) {
        await _stt.stop();
      }
    } catch (_) {}
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _countdownTimer?.cancel();
    _tts.stop();
    if (_stt.isListening) {
      _stt.stop();
    }
    super.dispose();
  }
}
