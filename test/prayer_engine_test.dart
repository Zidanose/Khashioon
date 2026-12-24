import 'package:flutter_test/flutter_test.dart';
import 'package:fathakkir/services/prayer_engine.dart';
import 'package:fathakkir/services/proximity_adapter.dart';

void main() {
  group('PrayerEngine', () {
    late SimulatedProximityAdapter adapter;
    late DateTime currentTime;

    setUp(() {
      adapter = SimulatedProximityAdapter();
      currentTime = DateTime(2026, 1, 1, 5, 0, 0);
    });

    tearDown(() async {
      await adapter.dispose();
    });

    Future<void> performSujood({
      required Duration advanceBeforeSujood,
    }) async {
      currentTime = currentTime.add(advanceBeforeSujood);
      adapter.emitNear(true);
      await Future<void>.delayed(Duration.zero);
      adapter.emitNear(false);
      await Future<void>.delayed(Duration.zero);
    }

    test('صلاة الفجر (ركعتان): يعدّ السجدات وينتقل للتشهد الأخير في الركعة 2',
        () async {
      var completedRakaatCallbacks = 0;
      final engine = PrayerEngine(
        targetRakaat: 2,
        proximityAdapter: adapter,
        debounceDuration: const Duration(seconds: 3),
        minSujoodHold: Duration.zero,
        clock: () => currentTime,
        onRakahCompleted: () => completedRakaatCallbacks++,
      )..start();

      expect(engine.currentRakah, 1);
      expect(engine.sujoodInCurrentRakah, 0);
      expect(engine.isFinalTashahhud, isFalse);

      // الركعة الأولى — السجدة 1
      await performSujood(advanceBeforeSujood: const Duration(seconds: 5));
      expect(engine.currentRakah, 1);
      expect(engine.sujoodInCurrentRakah, 1);

      // الركعة الأولى — السجدة 2 → ينتقل للركعة 2 عند الرفع
      await performSujood(advanceBeforeSujood: const Duration(seconds: 4));
      expect(engine.currentRakah, 2);
      expect(engine.sujoodInCurrentRakah, 0);
      expect(completedRakaatCallbacks, 1);

      // الركعة الثانية — السجدة 1
      await performSujood(advanceBeforeSujood: const Duration(seconds: 10));
      expect(engine.currentRakah, 2);
      expect(engine.sujoodInCurrentRakah, 1);

      // الركعة الثانية — السجدة 2 → التشهد الأخير بدون زيادة الرقم إلى 3
      await performSujood(advanceBeforeSujood: const Duration(seconds: 4));
      expect(engine.currentRakah, 2);
      expect(engine.sujoodInCurrentRakah, 2);
      expect(engine.isFinalTashahhud, isTrue);
      expect(completedRakaatCallbacks, 2);

      engine.dispose();
    });

    test('يتجاهل الحركة السريعة خلال فترة الحماية (Debounce)', () async {
      final engine = PrayerEngine(
        targetRakaat: 4,
        proximityAdapter: adapter,
        debounceDuration: const Duration(seconds: 3),
        minSujoodHold: Duration.zero,
        clock: () => currentTime,
      )..start();

      // السجدة الأولى تُحتسب
      await performSujood(advanceBeforeSujood: const Duration(seconds: 5));
      expect(engine.sujoodInCurrentRakah, 1);

      // حركة بعد ثانية واحدة فقط → يجب تجاهلها
      await performSujood(advanceBeforeSujood: const Duration(seconds: 1));
      expect(engine.sujoodInCurrentRakah, 1);
      expect(engine.totalSujoodCount, 1);

      // بعد مرور 3 ثوانٍ إضافية → تُحتسب السجدة الثانية وتكتمل الركعة الأولى
      await performSujood(advanceBeforeSujood: const Duration(seconds: 3));
      expect(engine.currentRakah, 2);
      expect(engine.sujoodInCurrentRakah, 0);
      expect(engine.totalSujoodCount, 2);

      engine.dispose();
    });

    test('الوضع الحر (النوافل) يستمر بالعدّ دون توقف', () {
      final engine = PrayerEngine(
        targetRakaat: null,
        proximityAdapter: adapter,
        clock: () => currentTime,
      );

      for (var i = 0; i < 10; i++) {
        engine.simulateSujood();
      }

      expect(engine.currentRakah, 6);
      expect(engine.sujoodInCurrentRakah, 0);
      expect(engine.isFinalTashahhud, isFalse);

      engine.dispose();
    });

    test('صلاة المغرب (٣ ركعات): يُظهر التشهد الأوسط في الركعة ٢ ثم الأخير في ٣',
        () async {
      final engine = PrayerEngine(
        targetRakaat: 3,
        proximityAdapter: adapter,
        debounceDuration: const Duration(seconds: 3),
        minSujoodHold: Duration.zero,
        clock: () => currentTime,
      )..start();

      // الركعة ١ (سجدتان) → ينتقل للركعة ٢
      await performSujood(advanceBeforeSujood: const Duration(seconds: 5));
      await performSujood(advanceBeforeSujood: const Duration(seconds: 4));
      expect(engine.currentRakah, 2);
      expect(engine.isMiddleTashahhud, isFalse);

      // الركعة ٢ (سجدتان) → يدخل «التشهد الأوسط» مع بقاء الرقم ٢
      await performSujood(advanceBeforeSujood: const Duration(seconds: 10));
      await performSujood(advanceBeforeSujood: const Duration(seconds: 4));
      expect(engine.currentRakah, 2);
      expect(engine.isMiddleTashahhud, isTrue);
      expect(engine.isInTashahhud, isTrue);

      // أول سجدة في الركعة ٣ → ينتقل تلقائياً للركعة ٣ (السجدة ١)
      await performSujood(advanceBeforeSujood: const Duration(seconds: 20));
      expect(engine.currentRakah, 3);
      expect(engine.sujoodInCurrentRakah, 1);
      expect(engine.isMiddleTashahhud, isFalse);

      // السجدة ٢ في الركعة ٣ → «التشهد الأخير»
      await performSujood(advanceBeforeSujood: const Duration(seconds: 4));
      expect(engine.currentRakah, 3);
      expect(engine.isFinalTashahhud, isTrue);

      engine.dispose();
    });

    test('التراجع عن آخر سجدة يُعيد الحالة بدقة', () {
      final engine = PrayerEngine(
        targetRakaat: 2,
        proximityAdapter: adapter,
        clock: () => currentTime,
      );

      engine.simulateSujood(); // ركعة 1 - سجدة 1
      engine.simulateSujood(); // ركعة 2 - سجدة 0
      expect(engine.currentRakah, 2);
      expect(engine.sujoodInCurrentRakah, 0);

      engine.undoLastSujood();
      expect(engine.currentRakah, 1);
      expect(engine.sujoodInCurrentRakah, 1);

      engine.dispose();
    });
  });
}
