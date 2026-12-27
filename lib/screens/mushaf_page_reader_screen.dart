import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/app_theme.dart';
import '../services/adhan_notification_service.dart';
import '../services/settings_service.dart';
import '../services/wird_and_stats_service.dart';
import 'khatmah_dua_screen.dart';

/// المصحف الشريف بملء الشاشة (604 صفحة) — خط عثماني أصيل (AmiriQuran)
/// على خلفية ورق المصحف الكريمي الخالص بدون إطارات مزعجة، مع أنيميشن تقليب الصفحات
/// وتمييز صفحات الورد اليومي بلون ورقي دافئ، وإظهار/إخفاء الشريط بلمسة واحدة.
class MushafPageReaderScreen extends StatefulWidget {
  const MushafPageReaderScreen({
    super.key,
    required this.initialPage,
    required this.settingsController,
    required this.wirdController,
  });

  final int initialPage;
  final SettingsController settingsController;
  final WirdAndStatsController wirdController;

  @override
  State<MushafPageReaderScreen> createState() => _MushafPageReaderScreenState();
}

class _MushafPageReaderScreenState extends State<MushafPageReaderScreen> {
  static const _kMushafFontSize = 'mushaf_page_font_size';
  static const _kMushafNightMode = 'mushaf_night_mode';

  late final PageController _pageController;
  double _pageOffset = 0;
  int _currentPage = 1;
  double _fontSize = 23.5;
  bool _nightPaper = false;
  bool _showChrome = false; // ملء الشاشة تماماً مثل المصحف الورقي؛ لمسة واحدة لإظهار الأدوات

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, 604);
    _pageOffset = (_currentPage - 1).toDouble();
    _pageController = PageController(initialPage: _currentPage - 1)
      ..addListener(() {
        if (mounted && _pageController.hasClients) {
          setState(() => _pageOffset = _pageController.page ?? _pageOffset);
        }
      });
    _loadPrefs();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _fontSize = (prefs.getDouble(_kMushafFontSize) ?? 23.5).clamp(18.0, 32.0);
      _nightPaper = prefs.getBool(_kMushafNightMode) ?? false;
    });
  }

  Future<void> _changeFont(double delta) async {
    final next = (_fontSize + delta).clamp(18.0, 32.0);
    setState(() => _fontSize = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kMushafFontSize, next);
  }

  Future<void> _togglePaperMode() async {
    setState(() => _nightPaper = !_nightPaper);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kMushafNightMode, _nightPaper);
  }

  Future<void> _onPageChanged(int index) async {
    final pageNum = index + 1;
    setState(() => _currentPage = pageNum);
    if (widget.settingsController.settings.hapticFeedback) {
      HapticFeedback.selectionClick();
    }
    if (pageNum > 604) return;
    await widget.wirdController.recordPageVisited(pageNum);
  }

  Future<void> _promptPageCompletion(int pageNum) async {
    if (pageNum > 604) return;
    final settings = widget.settingsController.settings;
    final isArabic = settings.languageCode == 'ar';
    final useArDigits = isArabic && settings.useArabicDigits;
    final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);
    final alreadyDone = widget.wirdController.isPageCompleted(pageNum);

    if (settings.hapticFeedback) {
      HapticFeedback.mediumImpact();
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.emeraldSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: AppColors.goldDim),
          ),
          title: Text(
            alreadyDone
                ? (isArabic ? 'صفحة ${f(pageNum)} مكتملة بالفعل' : 'Page $pageNum Already Completed')
                : (isArabic ? 'هل أتممت قراءة صفحة ${f(pageNum)}؟' : 'Finished reading page $pageNum?'),
            style: const TextStyle(color: AppColors.goldSoft, fontWeight: FontWeight.w700),
          ),
          content: Text(
            alreadyDone
                ? (isArabic
                    ? 'هل تريد إلغاء علامة الإتمام عن هذه الصفحة؟'
                    : 'Do you want to unmark this page as completed?')
                : (isArabic
                    ? 'عند اختيار «نعم» ستتحول الصفحة للون الأخضر وتُخصم تلقائياً من وردك اليومي.'
                    : 'Selecting Yes turns the page green and deducts it from your daily Wird.'),
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                isArabic ? 'لا' : 'No',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.emeraldDeep,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                alreadyDone
                    ? (isArabic ? 'إلغاء الإتمام' : 'Unmark')
                    : (isArabic ? 'نعم، أتممتها ✓' : 'Yes, Completed ✓'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    if (alreadyDone) {
      await widget.wirdController.unmarkPageCompleted(pageNum);
      await AdhanNotificationService.scheduleDailyWirdReminder(
        wirdController: widget.wirdController,
        isArabic: isArabic,
      );
      return;
    }

    final res = await widget.wirdController.markPageCompleted(pageNum);
    await AdhanNotificationService.scheduleDailyWirdReminder(
      wirdController: widget.wirdController,
      isArabic: isArabic,
    );

    if (!mounted) return;
    final rem = widget.wirdController.todayRemainingPages;
    final msg = res.completedKhatmah
        ? (isArabic
            ? 'مبارك! أتممت ختمة كاملة للقرآن الكريم، تقبّل الله منك.'
            : 'Mubarak! You completed a full Khatmah!')
        : res.completedWirdToday
            ? (isArabic
                ? 'ما شاء الله! أتممت ورد اليوم بالكامل ✓'
                : 'MashaAllah! Today\'s Wird is complete ✓')
            : (isArabic
                ? 'تم إتمام صفحة ${f(pageNum)} ✓ • متبقي ${f(rem)} صفحة من ورد اليوم'
                : 'Page $pageNum completed ✓ • $rem pages left today');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.emeraldCard,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        content: Text(msg, style: const TextStyle(color: AppColors.goldSoft)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final isArabic = settings.languageCode == 'ar';
    final useArDigits = isArabic && settings.useArabicDigits;

    return ListenableBuilder(
      listenable: widget.wirdController,
      builder: (context, _) {
        final isDuaPage = _currentPage > 604;
        final safePage = _currentPage.clamp(1, 604);
        final inWird = !isDuaPage && widget.wirdController.isPageInTodayWird(safePage);
        final isBookmarked = !isDuaPage && widget.wirdController.bookmarkedPage == safePage;
        final pageData = quran.getPageData(safePage);
        final firstSurah = pageData.isNotEmpty ? (pageData.first['surah'] as int) : 1;
        final firstVerse = pageData.isNotEmpty ? (pageData.first['start'] as int) : 1;
        final juz = quran.getJuzNumber(firstSurah, firstVerse);

        final isCompletedPage = !isDuaPage && widget.wirdController.isPageCompleted(safePage);
        final Color outerBg = _nightPaper
            ? AppColors.emeraldDeep
            : isCompletedPage
                ? const Color(0xFFE3F3E8)
                : (inWird ? const Color(0xFFFDF1D0) : const Color(0xFFFAF6EB));

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: _nightPaper ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: outerBg,
            body: Stack(
              children: [
                // المصحف بملء الشاشة — لمسة لإظهار الشريط، وضغط مطوّل لتأكيد إتمام الصفحة
                GestureDetector(
                  onTap: () => setState(() => _showChrome = !_showChrome),
                  onLongPress: isDuaPage ? null : () => _promptPageCompletion(safePage),
                  behavior: HitTestBehavior.translucent,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Builder(
                      builder: (context) {
                        Widget buildPage(int pageNum) {
                          if (pageNum > 604) {
                            return _MushafDuaLastPage(
                              key: const ValueKey<int>(605),
                              nightPaper: _nightPaper,
                              isArabic: isArabic,
                            );
                          }
                          return _FullScreenMushafPage(
                            key: ValueKey<int>(pageNum),
                            pageNumber: pageNum,
                            fontSize: _fontSize,
                            nightPaper: _nightPaper,
                            isInTodayWird: widget.wirdController.isPageInTodayWird(pageNum),
                            isCompleted: widget.wirdController.isPageCompleted(pageNum),
                            isBookmarked: widget.wirdController.bookmarkedPage == pageNum,
                            onToggleBookmark: () async {
                              await widget.wirdController.toggleBookmarkPage(pageNum);
                              if (widget.settingsController.settings.hapticFeedback) {
                                HapticFeedback.lightImpact();
                              }
                            },
                            useArabicDigits: useArDigits,
                            isArabic: isArabic,
                          );
                        }

                        final clampedOffset = _pageOffset.clamp(0.0, 604.0);
                        final baseIndex = clampedOffset.floor();
                        final nextIndex = (baseIndex + 1).clamp(0, 604);
                        final progress = clampedOffset - baseIndex;
                        final isTurning =
                            progress > 0.002 && progress < 0.998 && baseIndex != nextIndex;

                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            // محرّك التمرير الفيزيائي الأصلي لتقليب الصفحات بحركة الإصبع
                            PageView.builder(
                              controller: _pageController,
                              itemCount: 605,
                              onPageChanged: _onPageChanged,
                              itemBuilder: (context, index) => buildPage(index + 1),
                            ),

                            // تأثير تقليب ورقة المصحف الحقيقية (الصفحة التالية ثابتة بالأسفل والصفحة الحالية تُقلب فوقها بثنية ورقية وظل واقعي)
                            if (isTurning)
                              IgnorePointer(
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final w = constraints.maxWidth;
                                    final curlX = (progress * w).clamp(0.0, w);

                                    return Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        // الصفحة التالية بالأسفل مسطحة وثابتة بدون أي تشويه ثلاثي الأبعاد
                                        buildPage(nextIndex + 1),

                                        // تظليل ناعم جداً يتلاشى كلما انكشفت الصفحة التالية
                                        ColoredBox(
                                          color: Colors.black.withValues(
                                            alpha: (1.0 - progress) * 0.11,
                                          ),
                                        ),

                                        // الصفحة الحالية بالأعلى تُرفع وتُقلب تدريجياً من اليسار لليمين
                                        ClipRect(
                                          clipper: _PaperPeelClipper(curlX: curlX),
                                          child: buildPage(baseIndex + 1),
                                        ),

                                        // ثنية الورقة المقلوبة والظل الواقعي الساقط على الصفحة السفلية
                                        CustomPaint(
                                          painter: _PaperCurlPainter(
                                            progress: progress,
                                            curlX: curlX,
                                            nightPaper: _nightPaper,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                // شريط أدوات علوي عائم يظهر عند اللمس فقط
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 220),
                  top: _showChrome ? 0 : -130,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 6,
                      bottom: 10,
                      left: 12,
                      right: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.emeraldSurface.withValues(alpha: 0.96),
                      border: const Border(
                        bottom: BorderSide(color: AppColors.emeraldBorder),
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.goldSoft),
                        ),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isDuaPage
                                    ? (isArabic ? 'دعاء ختم القرآن الكريم' : 'Dua Khatm Al-Quran')
                                    : 'سورة ${quran.getSurahNameArabic(firstSurah)} • الجزء ${formatArabicNumber(juz, useArabicDigits: useArDigits)}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldSoft,
                                ),
                              ),
                              if (!isDuaPage)
                                Text(
                                  isArabic
                                      ? 'صفحة ${formatArabicNumber(safePage, useArabicDigits: useArDigits)} من ${formatArabicNumber(604, useArabicDigits: useArDigits)}${inWird ? ' • ضمن ورد اليوم' : ''}'
                                      : 'Page $safePage / 604${inWird ? ' • Today\'s Wird' : ''}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (!isDuaPage)
                          IconButton(
                            tooltip: isArabic ? 'وضع/إزالة علامة الوقف' : 'Toggle Silk Bookmark',
                            onPressed: () async {
                              await widget.wirdController.toggleBookmarkPage(safePage);
                              if (widget.settingsController.settings.hapticFeedback) {
                                HapticFeedback.lightImpact();
                              }
                            },
                            icon: Icon(
                              isBookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              color: isBookmarked ? const Color(0xFFD93848) : AppColors.gold,
                              size: 23,
                            ),
                          ),
                        IconButton(
                          tooltip: isArabic ? 'دعاء ختم القرآن' : 'Khatmah Dua',
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => KhatmahDuaScreen(
                                  settingsController: widget.settingsController,
                                  nightPaper: _nightPaper,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.auto_awesome_outlined, color: AppColors.gold, size: 20),
                        ),
                        IconButton(
                          onPressed: _togglePaperMode,
                          icon: Icon(
                            _nightPaper ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
                            color: AppColors.gold,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FullScreenMushafPage extends StatelessWidget {
  const _FullScreenMushafPage({
    super.key,
    required this.pageNumber,
    required this.fontSize,
    required this.nightPaper,
    required this.isInTodayWird,
    required this.isCompleted,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.useArabicDigits,
    required this.isArabic,
  });

  final int pageNumber;
  final double fontSize;
  final bool nightPaper;
  final bool isInTodayWird;
  final bool isCompleted;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final bool useArabicDigits;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final pageData = quran.getPageData(pageNumber);
    final padded = pageNumber.toString().padLeft(3, '0');
    final mushafImageUrl = 'https://files.quran.app/hafs/madani/width_1024/page$padded.png';

    // 3 ألوان ذكية لورق المصحف: أخضر هادئ للمكتمل • ذهبي دافئ لورد اليوم • كريمي أصلي للباقي
    final Color paperBg = nightPaper
        ? (isCompleted
            ? const Color(0xFF0E3324)
            : isInTodayWird
                ? const Color(0xFF1A2A1C)
                : AppColors.emeraldDeep)
        : (isCompleted
            ? const Color(0xFFE3F3E8)
            : isInTodayWird
                ? const Color(0xFFFDF1D0)
                : const Color(0xFFFAF6EB));

    final Color inkColor = nightPaper ? AppColors.textPrimary : const Color(0xFF111111);
    final Color mutedInk = nightPaper ? AppColors.goldDim : const Color(0xFF6B5E44);

    // مصفوفة عكس الألوان للوضع الليلي حتى يصبح خط المصحف أبيض ناصعاً على الخلفية الزمردية
    const invertMatrix = ColorFilter.matrix(<double>[
      -1, 0, 0, 0, 245,
      0, -1, 0, 0, 247,
      0, 0, -1, 0, 245,
      0, 0, 0, 1, 0,
    ]);

    Widget offlineFallback() {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: pageData.map((section) {
            final surahNum = section['surah'] as int;
            final start = section['start'] as int;
            final end = section['end'] as int;
            final isSurahStart = start == 1;
            final showBasmala = isSurahStart && surahNum != 1 && surahNum != 9;

            final buffer = StringBuffer();
            for (var v = start; v <= end; v++) {
              buffer.write(quran.getVerse(surahNum, v, verseEndSymbol: true));
              buffer.write(' ');
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isSurahStart)
                  Container(
                    margin: const EdgeInsets.only(top: 4, bottom: 8),
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    decoration: BoxDecoration(
                      color: nightPaper
                          ? AppColors.emeraldCard
                          : const Color(0xFFEFE6CE),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isInTodayWird ? AppColors.gold : const Color(0xFFC8B894),
                      ),
                    ),
                    child: Text(
                      'سُورَةُ ${quran.getSurahNameArabic(surahNum)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'UthmanicHafs',
                        fontSize: 19,
                        color: inkColor,
                      ),
                    ),
                  ),
                if (showBasmala)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      quran.basmala,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'UthmanicHafs',
                        fontSize: fontSize * 0.9,
                        color: inkColor,
                      ),
                    ),
                  ),
                Text(
                  buffer.toString().trim(),
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: 'UthmanicHafs',
                    fontSize: fontSize,
                    height: 2.05,
                    color: inkColor,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      );
    }

    Widget mushafImg = Image.network(
      mushafImageUrl,
      fit: BoxFit.fill,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (ctx, child, progress) {
        if (progress == null) return child;
        return offlineFallback();
      },
      errorBuilder: (_, __, ___) => offlineFallback(),
    );

    if (nightPaper) {
      mushafImg = ColorFiltered(colorFilter: invertMatrix, child: mushafImg);
    }

    final firstSurah = pageData.isNotEmpty ? (pageData.first['surah'] as int) : 1;
    final firstVerse = pageData.isNotEmpty ? (pageData.first['start'] as int) : 1;
    final juz = quran.getJuzNumber(firstSurah, firstVerse);
    final surahNameAr = 'سورة ${quran.getSurahNameArabic(firstSurah)}';
    final juzLabelAr = 'الجزء ${formatArabicNumber(juz, useArabicDigits: useArabicDigits)}';

    return Container(
      color: paperBg,
      child: Stack(
        children: [
          SafeArea(
            bottom: true,
            child: Column(
              children: [
                // شريط علوي مضغوط جداً لاسم السورة والجزء
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        surahNameAr,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: mutedInk,
                        ),
                      ),
                      if (isCompleted)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 1),
                          decoration: BoxDecoration(
                            color: nightPaper
                                ? const Color(0xFF174A36)
                                : const Color(0xFFC5E8D0),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF2B8A5E), width: 0.9),
                          ),
                          child: Text(
                            isArabic ? 'تمت القراءة ✓' : 'Completed ✓',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: nightPaper ? const Color(0xFF8EF0BD) : const Color(0xFF145335),
                            ),
                          ),
                        )
                      else if (isInTodayWird)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 1),
                          decoration: BoxDecoration(
                            color: nightPaper
                                ? AppColors.emeraldCard
                                : const Color(0xFFF3DFA6),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.gold, width: 0.9),
                          ),
                          child: Text(
                            isArabic ? 'ورد اليوم' : 'Today\'s Wird',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: nightPaper ? AppColors.goldSoft : const Color(0xFF5D460B),
                            ),
                          ),
                        ),
                      Text(
                        juzLabelAr,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),

                // متن المصحف مالي الصفحة بالكامل من الحافة للحافة
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 0),
                    child: mushafImg,
                  ),
                ),

                // رقم الصفحة أسفل الورقة
                Padding(
                  padding: const EdgeInsets.only(bottom: 3, top: 0),
                  child: Text(
                    '﴿ ${formatArabicNumber(pageNumber, useArabicDigits: useArabicDigits)} ﴾',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isInTodayWird
                          ? (nightPaper ? AppColors.goldSoft : const Color(0xFF7D5D0E))
                          : mutedInk,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // شريط العلامة الحريرية الحمراء المعلّقة في أعلى المصحف (مثل علامة الوقف في المصحف الورقي)
          Positioned(
            top: 0,
            left: 22,
            child: GestureDetector(
              onTap: onToggleBookmark,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 28,
                height: isBookmarked ? 78 : 34,
                child: CustomPaint(
                  painter: _SilkRibbonPainter(active: isBookmarked),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SilkRibbonPainter extends CustomPainter {
  const _SilkRibbonPainter({required this.active});

  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height - 12)
      ..lineTo(0, size.height)
      ..close();

    final fill = Paint()
      ..color = active
          ? const Color(0xFFB11E2D)
          : const Color(0x33B11E2D);
    canvas.drawPath(path, fill);

    if (active) {
      final goldTrim = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xFFEBD27E);
      canvas.drawLine(
        Offset(4, 0),
        Offset(4, size.height - 8),
        goldTrim,
      );
      canvas.drawLine(
        Offset(size.width - 4, 0),
        Offset(size.width - 4, size.height - 8),
        goldTrim,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SilkRibbonPainter oldDelegate) =>
      oldDelegate.active != active;
}

class _MushafDuaLastPage extends StatelessWidget {
  const _MushafDuaLastPage({
    super.key,
    required this.nightPaper,
    required this.isArabic,
  });

  final bool nightPaper;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final bg = nightPaper ? AppColors.emeraldDeep : const Color(0xFFFAF6EB);
    final ink = nightPaper ? AppColors.textPrimary : const Color(0xFF1A1711);

    return Container(
      color: bg,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: nightPaper ? AppColors.emeraldCard : const Color(0xFF0D261E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.gold, width: 1.2),
                ),
                child: const Text(
                  'دُعَاءُ خَتْمِ الْقُرْآنِ الْكَرِيمِ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'UthmanicHafs',
                    fontSize: 22,
                    color: AppColors.goldSoft,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                kDuaKhatmQuranAr.trim(),
                textAlign: TextAlign.justify,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'UthmanicHafs',
                  fontSize: 22,
                  height: 2.05,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// قصّ الصفحة العلوية بامتداد خط تقليب الورقة حتى تنكشف الصفحة السفلية مسطّحة تماماً.
class _PaperPeelClipper extends CustomClipper<Rect> {
  const _PaperPeelClipper({required this.curlX});

  final double curlX;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(curlX, 0, size.width, size.height);

  @override
  bool shouldReclip(covariant _PaperPeelClipper oldClipper) =>
      oldClipper.curlX != curlX;
}

/// يرسم ثنية الورقة المقلوبة (ظهر الورقة المقوّس + الإضاءة الناعمة + الظل الساقط على الصفحة التالية).
class _PaperCurlPainter extends CustomPainter {
  const _PaperCurlPainter({
    required this.progress,
    required this.curlX,
    required this.nightPaper,
  });

  final double progress;
  final double curlX;
  final bool nightPaper;

  @override
  void paint(Canvas canvas, Size size) {
    final curveFactor = math.sin(progress * math.pi).clamp(0.0, 1.0);
    if (curveFactor <= 0.005) return;

    // عرض الظل الساقط على الصفحة السفلية (يسار خط التقليب)
    final castShadowWidth = (curveFactor * 42.0).clamp(8.0, 42.0);
    final shadowLeft = (curlX - castShadowWidth).clamp(0.0, size.width);
    if (curlX > shadowLeft) {
      final castRect = Rect.fromLTRB(shadowLeft, 0, curlX, size.height);
      final castPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: (nightPaper ? 0.42 : 0.24) * curveFactor),
          ],
          stops: const [0.0, 1.0],
        ).createShader(castRect);
      canvas.drawRect(castRect, castPaint);
    }

    // عرض شريط ظهر الورقة المثنيّة (يمين خط التقليب)
    final curlWidth = (curveFactor * size.width * 0.14).clamp(10.0, 62.0);
    final curlRight = (curlX + curlWidth).clamp(0.0, size.width);
    if (curlRight > curlX) {
      final curlRect = Rect.fromLTRB(curlX, 0, curlRight, size.height);
      final backBase = nightPaper
          ? const Color(0xFF132D23)
          : const Color(0xFFF2E9D4);
      final backHighlight = nightPaper
          ? const Color(0xFF1E4436)
          : const Color(0xFFFFFDF7);
      final backCrease = nightPaper
          ? const Color(0xFF0A1D16)
          : const Color(0xFFDCD0B4);

      final curlPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            backCrease,
            backBase,
            backHighlight,
            backBase,
            backCrease,
          ],
          stops: const [0.0, 0.22, 0.52, 0.82, 1.0],
        ).createShader(curlRect);
      canvas.drawRect(curlRect, curlPaint);

      // ظل ناعم من حافة الثنية على بقية الصفحة العلوية
      final rightShadowEnd = (curlRight + 16.0 * curveFactor).clamp(0.0, size.width);
      if (rightShadowEnd > curlRight) {
        final rightShadowRect = Rect.fromLTRB(curlRight, 0, rightShadowEnd, size.height);
        final rightShadowPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.black.withValues(alpha: (nightPaper ? 0.28 : 0.14) * curveFactor),
              Colors.transparent,
            ],
          ).createShader(rightShadowRect);
        canvas.drawRect(rightShadowRect, rightShadowPaint);
      }
    }

    // خط حافة الورقة الرفيع لإبراز سماكة الورق
    final edgePaint = Paint()
      ..color = (nightPaper ? Colors.white : const Color(0xFF8C7A56))
          .withValues(alpha: 0.22 * curveFactor)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(curlX, 0), Offset(curlX, size.height), edgePaint);
  }

  @override
  bool shouldRepaint(covariant _PaperCurlPainter oldDelegate) =>
      oldDelegate.curlX != curlX ||
      oldDelegate.progress != progress ||
      oldDelegate.nightPaper != nightPaper;
}
