import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// خدمة خطة الورد اليومي للقرآن + إحصائيات الإنجاز اليومية والشهرية (أوفلاين 100%).
class WirdAndStatsController extends ChangeNotifier {
  static const int totalMushafPages = 604;

  static const _kWirdActive = 'wird_active';
  static const _kWirdTargetDays = 'wird_target_days';
  static const _kWirdStartPage = 'wird_today_start_page';
  static const _kWirdCurrentPage = 'wird_current_page';
  static const _kWirdLastDate = 'wird_last_date';
  static const _kKhatmahCountMonth = 'stats_khatmah_month';
  static const _kKhatmahTotal = 'stats_khatmah_total';
  static const _kStatsMonthKey = 'stats_month_key';
  static const _kTasbeehMonth = 'stats_tasbeeh_month';
  static const _kAdhkarCompletedMonth = 'stats_adhkar_month';
  static const _kAdhkarTodayCount = 'stats_adhkar_today';
  static const _kAdhkarTodayDate = 'stats_adhkar_today_date';
  static const _kBookmarkPage = 'mushaf_ribbon_bookmark_page';

  bool _wirdActive = true;
  int _targetDays = 30; // الافتراضي: ختمة في شهر (20 صفحة يومياً)
  int _todayStartPage = 1;
  int _currentPage = 1;
  int? _bookmarkedPage;
  int _monthlyKhatmahs = 0;
  int _totalKhatmahs = 0;
  int _monthlyTasbeeh = 0;
  int _monthlyAdhkar = 0;
  int _todayAdhkar = 0;

  bool get wirdActive => _wirdActive;
  int get targetDays => _targetDays;
  int get currentPage => _currentPage;
  int? get bookmarkedPage => _bookmarkedPage;
  int get monthlyKhatmahs => _monthlyKhatmahs;
  int get totalKhatmahs => _totalKhatmahs;
  int get monthlyTasbeeh => _monthlyTasbeeh;
  int get monthlyAdhkar => _monthlyAdhkar;
  int get todayAdhkar => _todayAdhkar;

  int get pagesPerDay => (totalMushafPages / _targetDays).ceil().clamp(1, totalMushafPages);

  int get todayStartPage => _todayStartPage.clamp(1, totalMushafPages);

  int get todayEndPage =>
      (_todayStartPage + pagesPerDay - 1).clamp(1, totalMushafPages);

  /// هل الصفحة [page] تقع ضمن ورد اليوم؟ (تُلوّن بلون مميز في المصحف)
  bool isPageInTodayWird(int page) {
    if (!_wirdActive) return false;
    return page >= todayStartPage && page <= todayEndPage;
  }

  /// عدد الصفحات المقروءة من ورد اليوم.
  int get todayPagesDone {
    if (_currentPage < todayStartPage) return 0;
    if (_currentPage > todayEndPage) return todayEndPage - todayStartPage + 1;
    return (_currentPage - todayStartPage + 1).clamp(0, pagesPerDay);
  }

  double get todayWirdProgress {
    final totalToday = (todayEndPage - todayStartPage + 1).clamp(1, totalMushafPages);
    return (todayPagesDone / totalToday).clamp(0.0, 1.0);
  }

  double get khatmahProgress =>
      (_currentPage / totalMushafPages).clamp(0.0, 1.0);

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  String _monthKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}';
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final curMonth = _monthKey();
    final savedMonth = prefs.getString(_kStatsMonthKey);

    _wirdActive = prefs.getBool(_kWirdActive) ?? true;
    _targetDays = (prefs.getInt(_kWirdTargetDays) ?? 30).clamp(5, 180);
    _currentPage = (prefs.getInt(_kWirdCurrentPage) ?? 1).clamp(1, totalMushafPages);
    _todayStartPage = (prefs.getInt(_kWirdStartPage) ?? _currentPage).clamp(1, totalMushafPages);
    _bookmarkedPage = prefs.getInt(_kBookmarkPage);
    _totalKhatmahs = prefs.getInt(_kKhatmahTotal) ?? 0;

    if (savedMonth == curMonth) {
      _monthlyKhatmahs = prefs.getInt(_kKhatmahCountMonth) ?? 0;
      _monthlyTasbeeh = prefs.getInt(_kTasbeehMonth) ?? 0;
      _monthlyAdhkar = prefs.getInt(_kAdhkarCompletedMonth) ?? 0;
    } else {
      _monthlyKhatmahs = 0;
      _monthlyTasbeeh = 0;
      _monthlyAdhkar = 0;
      await prefs.setString(_kStatsMonthKey, curMonth);
    }

    final savedToday = prefs.getString(_kAdhkarTodayDate);
    if (savedToday == _todayKey()) {
      _todayAdhkar = prefs.getInt(_kAdhkarTodayCount) ?? 0;
    } else {
      _todayAdhkar = 0;
    }

    // في يوم جديد: نبدأ ورد اليوم من الصفحة التالية لآخر صفحة قرأها المستخدم
    final savedWirdDate = prefs.getString(_kWirdLastDate);
    if (savedWirdDate != null && savedWirdDate != _todayKey()) {
      _todayStartPage = _currentPage;
      await prefs.setInt(_kWirdStartPage, _todayStartPage);
    }
    await prefs.setString(_kWirdLastDate, _todayKey());
    notifyListeners();
  }

  Future<void> configureWird({
    required bool active,
    required int targetDays,
    int? startFromPage,
  }) async {
    _wirdActive = active;
    _targetDays = targetDays.clamp(5, 180);
    if (startFromPage != null) {
      _currentPage = startFromPage.clamp(1, totalMushafPages);
      _todayStartPage = _currentPage;
    }
    await _save();
    notifyListeners();
  }

  Future<bool> recordPageVisited(int page) async {
    final clamped = page.clamp(1, totalMushafPages);
    var completedKhatmah = false;
    if (clamped > _currentPage || clamped == totalMushafPages) {
      _currentPage = clamped;
      if (_currentPage >= totalMushafPages) {
        _monthlyKhatmahs++;
        _totalKhatmahs++;
        _currentPage = 1;
        _todayStartPage = 1;
        completedKhatmah = true;
      }
      await _save();
      notifyListeners();
    }
    return completedKhatmah;
  }

  Future<void> toggleBookmarkPage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    if (_bookmarkedPage == page) {
      _bookmarkedPage = null;
      await prefs.remove(_kBookmarkPage);
    } else {
      _bookmarkedPage = page.clamp(1, totalMushafPages);
      await prefs.setInt(_kBookmarkPage, _bookmarkedPage!);
    }
    notifyListeners();
  }

  Future<void> recordTasbeeh({int delta = 1}) async {
    _monthlyTasbeeh += delta;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kStatsMonthKey, _monthKey());
    await prefs.setInt(_kTasbeehMonth, _monthlyTasbeeh);
    notifyListeners();
  }

  Future<void> recordAdhkarSessionCompleted() async {
    _monthlyAdhkar++;
    _todayAdhkar++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kStatsMonthKey, _monthKey());
    await prefs.setInt(_kAdhkarCompletedMonth, _monthlyAdhkar);
    await prefs.setString(_kAdhkarTodayDate, _todayKey());
    await prefs.setInt(_kAdhkarTodayCount, _todayAdhkar);
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setBool(_kWirdActive, _wirdActive),
      prefs.setInt(_kWirdTargetDays, _targetDays),
      prefs.setInt(_kWirdStartPage, _todayStartPage),
      prefs.setInt(_kWirdCurrentPage, _currentPage),
      prefs.setString(_kWirdLastDate, _todayKey()),
      prefs.setString(_kStatsMonthKey, _monthKey()),
      prefs.setInt(_kKhatmahCountMonth, _monthlyKhatmahs),
      prefs.setInt(_kKhatmahTotal, _totalKhatmahs),
      prefs.setInt(_kTasbeehMonth, _monthlyTasbeeh),
      prefs.setInt(_kAdhkarCompletedMonth, _monthlyAdhkar),
    ]);
  }
}
