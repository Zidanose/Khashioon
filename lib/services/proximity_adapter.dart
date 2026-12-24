import 'dart:async';
import 'package:proximity_sensor/proximity_sensor.dart';

/// واجهة مجردة لمستشعر القرب لسهولة الاختبار البرمجي والمحاكاة.
abstract class ProximityAdapter {
  /// يُصدر `true` عند الاقتراب (السجود) و`false` عند الابتعاد (الرفع).
  Stream<bool> get isNearStream;
}

/// التنفيذ الفعلي المرتبط بمستشعر القرب الحقيقي في أندرويد وآيفون.
class HardwareProximityAdapter implements ProximityAdapter {
  const HardwareProximityAdapter();

  @override
  Stream<bool> get isNearStream {
    return ProximitySensor.events
        .map((int event) => event > 0)
        .distinct()
        .handleError((Object _) {
      // في حال عدم توفر المستشعر على المحاكي أو جهاز معيّن، لا ينهار التطبيق.
    });
  }
}

/// محوّل تجريبي يُستخدم في الاختبارات ووضع المحاكاة.
class SimulatedProximityAdapter implements ProximityAdapter {
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  @override
  Stream<bool> get isNearStream => _controller.stream;

  void emitNear(bool isNear) {
    if (!_controller.isClosed) {
      _controller.add(isNear);
    }
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}
