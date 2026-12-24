import 'dart:async';
import 'camera_proximity_adapter.dart';
import 'proximity_adapter.dart';

/// محوّل هجين يشغّل **مستشعر المكالمات** و**الاستشعار عن بُعد بالكاميرا** معاً تلقائياً.
///
/// - في الإضاءة العادية أو الخافتة: يستجيب الاستشعار عن بُعد من مسافة ١٥–٤٠ سم بدون تلامس.
/// - في الظلام الدامس: يستجيب مستشعر المكالمات (الأشعة تحت الحمراء) تلقائياً.
/// - يُصدر `true` إذا رصد أيٌّ من المستشعرين اقتراباً، ولا يُصدر `false` إلا بعد ابتعاد كليهما.
class HybridProximityAdapter implements ProximityAdapter {
  HybridProximityAdapter({
    int sensitivity = 2,
  })  : _hardware = const HardwareProximityAdapter(),
        _camera = CameraProximityAdapter(sensitivity: sensitivity) {
    _hwSub = _hardware.isNearStream.listen((near) {
      _hwNear = near;
      _emitCombined();
    });
    _camSub = _camera.isNearStream.listen((near) {
      _camNear = near;
      _emitCombined();
    });
  }

  final HardwareProximityAdapter _hardware;
  final CameraProximityAdapter _camera;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  StreamSubscription<bool>? _hwSub;
  StreamSubscription<bool>? _camSub;

  bool _hwNear = false;
  bool _camNear = false;
  bool _lastEmitted = false;

  @override
  Stream<bool> get isNearStream => _controller.stream;

  void _emitCombined() {
    if (_controller.isClosed) return;
    final combined = _hwNear || _camNear;
    if (combined != _lastEmitted) {
      _lastEmitted = combined;
      _controller.add(combined);
    }
  }

  Future<void> dispose() async {
    await _hwSub?.cancel();
    await _camSub?.cancel();
    await _camera.dispose();
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}
