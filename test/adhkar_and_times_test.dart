import 'package:fathakkir/models/adhkar_data.dart';
import 'package:fathakkir/services/prayer_times_service.dart';
import 'package:fathakkir/services/wird_and_stats_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/quran.dart' as quran;

void main() {
  group('Adhkar data & spoken count intros', () {
    test('all three categories are populated with valid counts', () {
      for (final category in AdhkarCategory.values) {
        final items = adhkarForCategory(category);
        expect(items, isNotEmpty);
        for (final item in items) {
          expect(item.textAr.trim(), isNotEmpty);
          expect(item.count, greaterThanOrEqualTo(1));
        }
      }
    });

    test('spokenCountIntroAr announces repetition counts naturally', () {
      const quranThree = DhikrItem(
        id: 't1',
        textAr: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
        translationEn: 'Say He is Allah the One',
        count: 3,
        isQuran: true,
      );
      expect(spokenCountIntroAr(quranThree), contains('قال الله تعالى'));
      expect(spokenCountIntroAr(quranThree), contains('ثلاث مرات'));

      const tasbeeh33 = DhikrItem(
        id: 't2',
        textAr: 'سُبْحَانَ اللَّهِ',
        translationEn: 'Glory be to Allah',
        count: 33,
      );
      expect(spokenCountIntroAr(tasbeeh33), contains('ثلاثاً وثلاثين'));
    });
  });

  group('Offline prayer times & Qibla calculation', () {
    test('calculates ordered prayer times and valid Qibla for Cairo', () {
      final controller = PrayerTimesController();
      final date = DateTime(2026, 12, 27, 12, 0);
      final entries = controller.entriesForDate(date);
      expect(entries.length, 6);
      expect(entries[0].key, 'fajr');
      expect(entries[5].key, 'isha');
      for (var i = 1; i < entries.length; i++) {
        expect(entries[i].time.isAfter(entries[i - 1].time), isTrue);
      }
      // Cairo Qibla is roughly southeast (~136 degrees)
      expect(controller.qiblaDirection, inInclusiveRange(130, 142));
      expect(kAdhanVoices.length, greaterThanOrEqualTo(3));
      expect(controller.selectedVoice.id, 'adhan_naqshabandi');
    });

    test('bundled offline Quran contains all 114 surahs', () {
      expect(quran.totalSurahCount, 114);
      expect(quran.getVerseCount(1), 7);
      expect(quran.getSurahNameArabic(1), isNotEmpty);
      expect(quran.getVerse(1, 1), isNotEmpty);
      expect(quran.getPageData(1), isNotEmpty);
    });

    test('WirdAndStatsController computes daily page range and highlights correctly', () {
      final wc = WirdAndStatsController();
      expect(wc.pagesPerDay, 21); // ceil(604 / 30) = 21
      expect(wc.isPageInTodayWird(1), isTrue);
      expect(wc.isPageInTodayWird(21), isTrue);
      expect(wc.isPageInTodayWird(22), isFalse);
    });
  });
}
