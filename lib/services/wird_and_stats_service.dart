hvrimport 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// خدمة خطة الورد اليومي للقرآن + تتبع الصفحات المكتملة بالضغط المطوّل + إحصائيات الإنجاز.
class WirdAndStatsController extends ChangeNotifier {
  static const int totalMushafPages = 604;

  static const _kWirdActive = 'wird_active';
  static const _kWirdTargetDays = 'wird_target_days';
  static const _kWirdReminderHour = 'wird_reminder_hour';
  static const _kWirdReminderMinute = 'wird_reminder_minute';
  static const _kWirdStartPage = 'wird_today_start_page';
  static const _kWirdCurrentPage = 'wird_current_page';
  static const _kWirdLastDate = 'wird_last_date';
  static const _kCompletedPages = 'wird_completed_pages_list';
  static const _kKhatmahCountMonth = 'stats_khatmah_month';
  static const _kKhatmahTotal = 'stats_khatmah_total';
  static const _kStatsMonthKey = 'stats_month_key';
  static const _kTasbeehMonth = 'stats_tasbeeh_month';
  static const _kAdhkarCompletedMonth = 'stats_adhkar_month';
  static const _kAdhkarTodayCount = 'stats_adhkar_today';
  static const _kAdhkarTodayDate = 'stats_adhkar_today_date';
  static const _kBookmarkPage = 'mushaf_ribbon_bookmark_page';
  static const _kBookmarkSurah = 'mushaf_ribbon_bookmark_surah';
  static const _kBookmarkAyah = 'mushaf_ribbon_bookmark_ayah';

  bool _wirdActive = true;
  int _targetDays = 30;
  int _reminderHour = 21; // 9:00 PM افتراضياً لتذكير التأخير عن الورد
  int _reminderMinute = 0;
  int _todayStartPage = 1;
  int _currentPage = 1;
  int? _bookmarkedPage;
  int? _bookmarkedSurah;
  int? _bookmarkedAyah;
  final Set<int> _completedPages = <int>{};
  int _monthlyKhatmahs = 0;
  int _totalKhatmahs = 0;
  int _monthlyTasbeeh = 0;
  int _monthlyAdhkar = 0;
  int _todayAdhkar = 0;

  bool get wirdActive => _wirdActive;
  int get targetDays => _targetDays;
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;
  int get currentPage => _currentPage;
  int? get bookmarkedPage => _bookmarkedPage;
  int? get bookmarkedSurah => _bookmarkedSurah;
  int? get bookmarkedAyah => _bookmarkedAyah;
  int get monthlyKhatmahs => _monthlyKhatmahs;
  int get totalKhatmahs => _totalKhatmahs;
  int get monthlyTasbeeh => _monthlyTasbeeh;
  int get monthlyAdhkar => _monthlyAdhkar;
  int get todayAdhkar => _todayAdhkar;
  int get totalCompletedPagesCount => _completedPages.length;

  int get pagesPerDay =>
      (totalMushafPages / _targetDays).ceil().clamp(1, totalMushafPages);

  int get todayStartPage => _todayStartPage.clamp(1, totalMushafPages);

  int get todayEndPage =>
      (_todayStartPage + pagesPerDay - 1).clamp(1, totalMushafPages);

  bool isPageCompleted(int page) => _completedPages.contains(page);

  /// هل الصفحة تقع ضمن ورد اليوم ولم تُقرأ بعد؟
  bool isPageInTodayWird(int page) {
    if (!_wirdActive) return false;
    return page >= todayStartPage && page <= todayEndPage;
  }

  /// عدد الصفحات التي أتمّها المستخدم من ورد اليوم فعلياً (بالضغط المطوّل -> نعم).
  int get todayPagesDone {
    var done = 0;
    for (var p = todayStartPage; p <= todayEndPage; p++) {
      if (_completedPages.contains(p)) done++;
    }
    return done;
  }

  int get todayTotalPages =>
      (todayEndPage - todayStartPage + 1).clamp(1, totalMushafPages);

  int get todayRemainingPages =>
      (todayTotalPages - todayPagesDone).clamp(0, todayTotalPages);

  bool get isTodayWirdFinished => todayRemainingPages == 0;

  double get todayWirdProgress =>
      (todayPagesDone / todayTotalPages).clamp(0.0, 1.0);

  double get khatmahProgress =>
      (_completedPages.length / totalMushafPages).clamp(0.0, 1.0);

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
    _targetDays = (prefs.getInt(_kWirdTargetDays) ?? 30).clamp(1, 365);
    _reminderHour = (prefs.getInt(_kWirdReminderHour) ?? 21).clamp(0, 23);
    _reminderMinute = (prefs.getInt(_kWirdReminderMinute) ?? 0).clamp(0, 59);
    _currentPage = (prefs.getInt(_kWirdCurrentPage) ?? 1).clamp(1, totalMushafPages);
    _todayStartPage =
        (prefs.getInt(_kWirdStartPage) ?? _currentPage).clamp(1, totalMushafPages);
    _bookmarkedPage = prefs.getInt(_kBookmarkPage);
    _bookmarkedSurah = prefs.getInt(_kBookmarkSurah);
    _bookmarkedAyah = prefs.getInt(_kBookmarkAyah);
    _totalKhatmahs = prefs.getInt(_kKhatmahTotal) ?? 0;

    final rawCompleted = prefs.getStringList(_kCompletedPages) ?? const [];
    _completedPages
      ..clear()
      ..addAll(rawCompleted.map(int.tryParse).whereType<int>());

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

    // في يوم جديد: يبدأ ورد اليوم من أول صفحة غير مكتملة بعد آخر ورد
    final savedWirdDate = prefs.getString(_kWirdLastDate);
    if (savedWirdDate != null && savedWirdDate != _todayKey()) {
      var nextStart = 1;
      for (var p = 1; p <= totalMushafPages; p++) {
        if (!_completedPages.contains(p)) {
          nextStart = p;
          break;
        }
      }
      _todayStartPage = nextStart;
      await prefs.setInt(_kWirdStartPage, _todayStartPage);
    }
    await prefs.setString(_kWirdLastDate, _todayKey());
    notifyListeners();
  }

  Future<void> configureWird({
    required bool active,
    required int targetDays,
    int? reminderHour,
    int? reminderMinute,
    int? startFromPage,
  }) async {
    _wirdActive = active;
    _targetDays = targetDays.clamp(1, 365);
    if (reminderHour != null) _reminderHour = reminderHour.clamp(0, 23);
    if (reminderMinute != null) _reminderMinute = reminderMinute.clamp(0, 59);
    if (startFromPage != null) {
      _currentPage = startFromPage.clamp(1, totalMushafPages);
      _todayStartPage = _currentPage;
    }
    await _save();
    notifyListeners();
  }

  /// تأكيد إتمام القراءة حتى هذه الصفحة (عند الضغط المطوّل -> نعم):
  /// يعلّم هذه الصفحة وكل الصفحات السابقة لها باللون الأخضر ويخصمها جميعاً من الورد اليومي،
  /// وعند إتمام 604 صفحات تُحتسب ختمة جديدة تلقائياً.
  Future<({bool completedWirdToday, bool completedKhatmah})> markPageCompleted(
    int page,
  ) async {
    final clamped = page.clamp(1, totalMushafPages);
    for (var p = 1; p <= clamped; p++) {
      _completedPages.add(p);
    }
    _currentPage = clamped;

    var completedKhatmah = false;
    if (_completedPages.length >= totalMushafPages) {
      _monthlyKhatmahs++;
      _totalKhatmahs++;
      _completedPages.clear();
      _currentPage = 1;
      _todayStartPage = 1;
      completedKhatmah = true;
    }

    await _save();
    notifyListeners();
    return (
      completedWirdToday: isTodayWirdFinished,
      completedKhatmah: completedKhatmah,
    );
  }

  Future<void> unmarkPageCompleted(int page) async {
    _completedPages.remove(page);
    await _save();
    notifyListeners();
  }

  Future<bool> recordPageVisited(int page) async {
    final clamped = page.clamp(1, totalMushafPages);
    if (_currentPage != clamped) {
      _currentPage = clamped;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kWirdCurrentPage, _currentPage);
      notifyListeners();
    }
    return false;
  }

  Future<void> toggleBookmarkPage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    if (_bookmarkedPage == page) {
      _bookmarkedPage = null;
      _bookmarkedSurah = null;
      _bookmarkedAyah = null;
      await prefs.remove(_kBookmarkPage);
      await prefs.remove(_kBookmarkSurah);
      await prefs.remove(_kBookmarkAyah);
    } else {
      _bookmarkedPage = page.clamp(1, totalMushafPages);
      _bookmarkedSurah = null;
      _bookmarkedAyah = null;
      await prefs.setInt(_kBookmarkPage, _bookmarkedPage!);
      await prefs.remove(_kBookmarkSurah);
      await prefs.remove(_kBookmarkAyah);
    }
    notifyListeners();
  }

  /// حفظ علامة الوقف بدقة عند آية محددة (الصفحة + السورة + رقم الآية).
  Future<void> setBookmarkAyah({
    required int page,
    required int surah,
    required int ayah,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    _bookmarkedPage = page.clamp(1, totalMushafPages);
    _bookmarkedSurah = surah;
    _bookmarkedAyah = ayah;
    await prefs.setInt(_kBookmarkPage, _bookmarkedPage!);
    await prefs.setInt(_kBookmarkSurah, surah);
    await prefs.setInt(_kBookmarkAyah, ayah);
    notifyListeners();
  }

  Future<void> clearBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    _bookmarkedPage = null;
    _bookmarkedSurah = null;
    _bookmarkedAyah = null;
    await prefs.remove(_kBookmarkPage);
    await prefs.remove(_kBookmarkSurah);
    await prefs.remove(_kBookmarkAyah);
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
      prefs.setInt(_kWirdReminderHour, _reminderHour),
      prefs.setInt(_kWirdReminderMinute, _reminderMinute),
      prefs.setInt(_kWirdStartPage, _todayStartPage),
      prefs.setInt(_kWirdCurrentPage, _currentPage),
      prefs.setString(_kWirdLastDate, _todayKey()),
      prefs.setStringList(
        _kCompletedPages,
        _completedPages.map((e) => e.toString()).toList(),
      ),
      prefs.setString(_kStatsMonthKey, _monthKey()),
      prefs.setInt(_kKhatmahCountMonth, _monthlyKhatmahs),
      prefs.setInt(_kKhatmahTotal, _totalKhatmahs),
      prefs.setInt(_kTasbeehMonth, _monthlyTasbeeh),
      prefs.setInt(_kAdhkarCompletedMonth, _monthlyAdhkar),
    ]);
  }
}
