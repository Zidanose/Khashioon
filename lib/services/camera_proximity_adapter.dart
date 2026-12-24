import 'dart:async';
import 'package:camera/camera.dart';
import 'proximity_adapter.dart';

/// محوّل الاستشعار عن بُعد (١٥–٤٠ سم بدون تلامس) عبر الكاميرا الأمامية محلياً.
///
/// يقرأ متوسط سطوع الإضاءة في الذاكرة فقط (بدون التقاط صور أو فيديو أو صوت
/// وبدون اتصال بالإنترنت). عند اقتراب المصلي أثناء السجود ينخفض السطوع بسبب
/// الظل فيُصدر `true` فوراً، وعند الرفع يعود السطوع فيُصدر `false`.
class CameraProximityAdapter implements ProximityAdapter {
  CameraProximityAdapter({
    this.sensitivity = 2,
  }) {
    _init();
  }

  /// مستوى الحساسية / مسافة الاستشعار:
  /// 1 = قريب (~15 سم)، 2 = متوسط (~25 سم)، 3 = بعيد (~35–45 سم).
  final int sensitivity;

  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  CameraController? _cameraController;
  bool _disposed = false;
  bool _isNear = false;
  double? _baselineLuma;
  int _calibrationFrames = 0;
  DateTime _lastSampleTime = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  Stream<bool> get isNearStream => _controller.stream;

  double get _triggerRatio {
    switch (sensitivity) {
      case 1:
        return 0.56; // قريب: يحتاج انخفاض 44% في الإضاءة
      case 3:
        return 0.82; // بعيد: يستجيب عند انخفاض 18% في الإضاءة
      case 2:
      default:
        return 0.70; // متوسط: يستجيب عند انخفاض 30% في الإضاءة
    }
  }

  double get _releaseRatio {
    switch (sensitivity) {
      case 1:
        return 0.72;
      case 3:
        return 0.90;
      case 2:
      default:
        return 0.82;
    }
  }

  Future<void> _init() async {
    try {
      final cameras = await availableCameras();
      if (_disposed || cameras.isEmpty) return;

      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        frontCamera,
        ResolutionPreset.low,
        enableAudio: false,
      );
      _cameraController = controller;

      await controller.initialize();
      if (_disposed) {
        await controller.dispose();
        return;
      }

      await controller.startImageStream(_onFrame);
    } catch (_) {
      // في حال رفض إذن الكاميرا أو تشغيلها على محاكي، لا ينهار التطبيق.
    }
  }

  void _onFrame(CameraImage image) {
    if (_disposed || _controller.isClosed) return;

    final now = DateTime.now();
    if (now.difference(_lastSampleTime).inMilliseconds < 110) return;
    _lastSampleTime = now;

    final luma = _computeAverageLuma(image);
    if (luma == null) return;

    // معايرة تلقائية للإضاءة الأساسية في أول ٣ إطارات
    if (_baselineLuma == null || _calibrationFrames < 3) {
      _baselineLuma = _baselineLuma == null
          ? luma
          : (_baselineLuma! * 0.5) + (luma * 0.5);
      _calibrationFrames++;
      return;
    }

    final base = _baselineLuma!;
    // تجنب القسمة أو الضوضاء في الظلام شبه التام
    if (base < 8.0) {
      _baselineLuma = (base * 0.9) + (luma * 0.1);
      return;
    }

    if (!_isNear) {
      if (luma < base * _triggerRatio) {
        _isNear = true;
        _controller.add(true);
      } else {
        // تكيّف بطيء مع تغيّر إضاءة الغرفة الطبيعي
        _baselineLuma = (base * 0.96) + (luma * 0.04);
      }
    } else {
      if (luma > base * _releaseRatio) {
        _isNear = false;
        _controller.add(false);
      }
    }
  }

  double? _computeAverageLuma(CameraImage image) {
    if (image.planes.isEmpty) return null;
    final bytes = image.planes[0].bytes;
    if (bytes.isEmpty) return null;

    if (image.format.group == ImageFormatGroup.bgra8888) {
      // صيغة iOS الافتراضية: BGRA8888 (4 بايت لكل بكسل)
      double sum = 0;
      int count = 0;
      const step = 64; // قراءة بكسل واحد كل 16 بكسل لتوفير البطارية
      for (var i = 0; i + 2 < bytes.length; i += step) {
        final b = bytes[i];
        final g = bytes[i + 1];
        final r = bytes[i + 2];
        sum += (0.299 * r) + (0.587 * g) + (0.114 * b);
        count++;
      }
      return count == 0 ? null : sum / count;
    } else {
      // صيغة Android الافتراضية: YUV420 (القناة 0 هي السطوع Y مباشرة)
      double sum = 0;
      int count = 0;
      const step = 16;
      for (var i = 0; i < bytes.length; i += step) {
        sum += bytes[i];
        count++;
      }
      return count == 0 ? null : sum / count;
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    final controller = _cameraController;
    _cameraController = null;
    if (controller != null) {
      try {
        if (controller.value.isStreamingImages) {
          await controller.stopImageStream();
        }
      } catch (_) {}
      try {
        await controller.dispose();
      } catch (_) {}
    }
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}
