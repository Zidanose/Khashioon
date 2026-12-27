import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../models/adhkar_data.dart';

enum AdhkarAdvanceMode {
  /// فاصل زمني محدد بين كل ذكر والآخر ليتمكن المستخدم من الترديد.
  timedPause,

  /// استماع ذكي محلي: يقرأ التطبيق الذكر بصوت طبيعي ثم يستمع للمستخدم وينتقل تلقائياً بعد انتهائه.
  smartListen,
}

enum VoiceRecitationPhase {
  idle,
  speaking,
  waitingForRepeat,
  listeningToUser,
}

/// خدمة قراءة الأذكار بصوت عربي طبيعي مدمج (MP3) مع الترديد (بفاصل زمني أو باستماع ذكي محلي).
class AdhkarVoiceController extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  final SpeechToText _stt = SpeechToText();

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

  static String _audioKeyForDhikr(DhikrItem item) {
    switch (item.id) {
      case 'ap_ikhlas':
        return 'ikhlas';
      case 'ap_falaq':
        return 'falaq';
      case 'ap_nas':
        return 'nas';
      case 'm_sayyid':
      case 'e_sayyid':
        return 'sayyid';
      case 'm_afini':
      case 'e_afini':
        return 'afini';
      case 'm_bismillah':
      case 'e_bismillah':
        return 'bismillah';
      case 'm_raditu':
      case 'e_raditu':
        return 'raditu';
      case 'm_hasbi':
      case 'e_hasbi':
        return 'hasbi';
      case 'm_hayyu':
      case 'e_hayyu':
        return 'hayyu';
      case 'm_salawat':
      case 'e_salawat':
        return 'salawat';
      case 'ap_ajirni':
        return 'ap_yuhyi';
      default:
        return item.id;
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

  Future<void> _playNaturalClip(DhikrItem item, int token) async {
    final key = _audioKeyForDhikr(item);
    final completer = Completer<void>();
    StreamSubscription<void>? sub;
    sub = _player.onPlayerComplete.listen((_) {
      sub?.cancel();
      if (!completer.isCompleted) completer.complete();
    });

    try {
      await _player.stop();
      await _player.play(AssetSource('audio/adhkar/$key.mp3'));
      await completer.future.timeout(
        const Duration(seconds: 45),
        onTimeout: () {},
      );
    } catch (e) {
      debugPrint('Audio clip play error ($key): $e');
    } finally {
      await sub.cancel();
      if (!_isPlaying || _disposed || token != _sessionToken) {
        try {
          await _player.stop();
        } catch (_) {}
      }
    }
  }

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

    while (_isPlaying && !_disposed && token == _sessionToken) {
      final item = getCurrentItem();
      if (item == null) break;

      // 1. قراءة الذكر بالصوت العربي الطبيعي المدمج
      _phase = VoiceRecitationPhase.speaking;
      _countdownRemaining = 0;
      notifyListeners();

      await _playNaturalClip(item, token);

      if (!_isPlaying || _disposed || token != _sessionToken) break;

      // 2. انتظار ترديد المستخدم (إما بالاستماع الذكي أو بالفاصل الزمني)
      if (_mode == AdhkarAdvanceMode.smartListen) {
        final listened = await _listenForUserRecitation(
          token: token,
          isArabic: isArabic,
        );
        if (!listened && _isPlaying && !_disposed && token == _sessionToken) {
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
      await _player.stop();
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
    _player.dispose();
    if (_stt.isListening) {
      _stt.stop();
    }
    super.dispose();
  }
}
