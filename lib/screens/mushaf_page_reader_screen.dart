import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/app_theme.dart';
import '../services/settings_service.dart';
import '../services/wird_and_stats_service.dart';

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
    final khatmahDone = await widget.wirdController.recordPageVisited(pageNum);
    if (khatmahDone && mounted) {
      final isAr = widget.settingsController.settings.languageCode == 'ar';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.emeraldCard,
          content: Text(
            isAr
                ? 'مبارك! أتممت ختمة كاملة للقرآن الكريم، تقبّل الله منك.'
                : 'Mubarak! You completed a full Khatmah of the Holy Quran.',
            style: const TextStyle(color: AppColors.goldSoft),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final isArabic = settings.languageCode == 'ar';
    final useArDigits = isArabic && settings.useArabicDigits;

    return ListenableBuilder(
      listenable: widget.wirdController,
      builder: (context, _) {
        final inWird = widget.wirdController.isPageInTodayWird(_currentPage);
        final pageData = quran.getPageData(_currentPage);
        final firstSurah = pageData.isNotEmpty ? (pageData.first['surah'] as int) : 1;
        final firstVerse = pageData.isNotEmpty ? (pageData.first['start'] as int) : 1;
        final juz = quran.getJuzNumber(firstSurah, firstVerse);

        final Color outerBg = _nightPaper
            ? AppColors.emeraldDeep
            : (inWird ? const Color(0xFFFDF1D0) : const Color(0xFFFAF6EB));

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: _nightPaper ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: outerBg,
            body: Stack(
              children: [
                // المصحف بملء الشاشة — تقليب ثلاثي الأبعاد من اليمين إلى اليسار
                GestureDetector(
                  onTap: () => setState(() => _showChrome = !_showChrome),
                  behavior: HitTestBehavior.translucent,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: 604,
                      onPageChanged: _onPageChanged,
                      itemBuilder: (context, index) {
                        final pageNum = index + 1;
                        final delta = index - _pageOffset;
                        final angle = delta.clamp(-1.0, 1.0) * (math.pi / 3.4);
                        final scale = (1 - delta.abs() * 0.04).clamp(0.94, 1.0);
                        final shadowAlpha = (delta.abs() * 0.28).clamp(0.0, 0.28);

                        return Transform(
                          alignment: delta >= 0 ? Alignment.centerRight : Alignment.centerLeft,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0016)
                            ..rotateY(angle)
                            ..scale(scale, scale),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _FullScreenMushafPage(
                                pageNumber: pageNum,
                                fontSize: _fontSize,
                                nightPaper: _nightPaper,
                                isInTodayWird: widget.wirdController.isPageInTodayWird(pageNum),
                                useArabicDigits: useArDigits,
                                isArabic: isArabic,
                              ),
                              if (shadowAlpha > 0.01)
                                IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: delta >= 0
                                            ? Alignment.centerRight
                                            : Alignment.centerLeft,
                                        end: delta >= 0
                                            ? Alignment.centerLeft
                                            : Alignment.centerRight,
                                        colors: [
                                          Colors.black.withValues(alpha: shadowAlpha),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // شريط أدوات علوي عائم يظهر عند اللمس فقط
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 220),
                  top: _showChrome ? 0 : -120,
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
                                'سورة ${quran.getSurahNameArabic(firstSurah)} • الجزء ${formatArabicNumber(juz, useArabicDigits: useArDigits)}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldSoft,
                                ),
                              ),
                              Text(
                                isArabic
                                    ? 'صفحة ${formatArabicNumber(_currentPage, useArabicDigits: useArDigits)} من ${formatArabicNumber(604, useArabicDigits: useArDigits)}${inWird ? ' • ضمن ورد اليوم' : ''}'
                                    : 'Page $_currentPage / 604${inWird ? ' • Today\'s Wird' : ''}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _togglePaperMode,
                          icon: Icon(
                            _nightPaper ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
                            color: AppColors.gold,
                            size: 20,
                          ),
                        ),
                        IconButton(
                          onPressed: () => _changeFont(-1.5),
                          icon: const Icon(Icons.text_decrease_rounded, color: AppColors.textSecondary, size: 20),
                        ),
                        IconButton(
                          onPressed: () => _changeFont(1.5),
                          icon: const Icon(Icons.text_increase_rounded, color: AppColors.gold, size: 20),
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
    required this.pageNumber,
    required this.fontSize,
    required this.nightPaper,
    required this.isInTodayWird,
    required this.useArabicDigits,
    required this.isArabic,
  });

  final int pageNumber;
  final double fontSize;
  final bool nightPaper;
  final bool isInTodayWird;
  final bool useArabicDigits;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final pageData = quran.getPageData(pageNumber);
    final padded = pageNumber.toString().padLeft(3, '0');
    final mushafImageUrl = 'https://files.quran.app/hafs/madani/width_1024/page$padded.png';

    // ورق المصحف الكريمي الحقيقي (صفحة الورد بلون دافئ مميز قليلاً)
    final Color paperBg = nightPaper
        ? (isInTodayWird ? const Color(0xFF0E2C22) : AppColors.emeraldDeep)
        : (isInTodayWird ? const Color(0xFFFDF1D0) : const Color(0xFFFAF6EB));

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
      fit: BoxFit.contain,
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
      child: SafeArea(
        bottom: true,
        child: Column(
          children: [
            // شريط علوي هادئ يظهر اسم السورة والجزء (وشارة ورد اليوم) مثل المصحف المطبوع
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    surahNameAr,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: mutedInk,
                    ),
                  ),
                  if (isInTodayWird)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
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
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: nightPaper ? AppColors.goldSoft : const Color(0xFF5D460B),
                        ),
                      ),
                    ),
                  Text(
                    juzLabelAr,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: mutedInk,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: mushafImg,
              ),
            ),

            // رقم الصفحة واضح في المنتصف أسفل الصفحة
            Padding(
              padding: const EdgeInsets.only(bottom: 6, top: 2),
              child: Text(
                '﴿ ${formatArabicNumber(pageNumber, useArabicDigits: useArabicDigits)} ﴾',
                style: TextStyle(
                  fontSize: 14,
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
    );
  }
}
