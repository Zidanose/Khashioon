import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/app_theme.dart';
import '../services/adhan_notification_service.dart';
import '../services/settings_service.dart';
import '../services/tafsir_service.dart';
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
  final AudioPlayer _ayahPlayer = AudioPlayer();
  double _pageOffset = 0;
  int _currentPage = 1;
  double _fontSize = 23.5;
  bool _nightPaper = false;
  bool _showChrome = false; // ملء الشاشة تماماً مثل المصحف الورقي؛ لمسة واحدة لإظهار الأدوات
  Offset? _lastDoubleTapPosition;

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
    _ayahPlayer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  List<({int surah, int ayah, String text})> _versesOnPage(int pageNum) {
    final result = <({int surah, int ayah, String text})>[];
    if (pageNum < 1 || pageNum > 604) return result;
    for (final section in quran.getPageData(pageNum)) {
      final surah = section['surah'] as int;
      final start = section['start'] as int;
      final end = section['end'] as int;
      for (var v = start; v <= end; v++) {
        result.add((
          surah: surah,
          ayah: v,
          text: quran.getVerse(surah, v, verseEndSymbol: true),
        ));
      }
    }
    return result;
  }

  Future<void> _openAyahActionPopup({
    required int pageNum,
    int initialIndex = 0,
  }) async {
    final verses = _versesOnPage(pageNum);
    if (verses.isEmpty || !mounted) return;

    final settings = widget.settingsController.settings;
    final isArabic = settings.languageCode == 'ar';
    final useArDigits = isArabic && settings.useArabicDigits;
    final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);

    var selectedIdx = initialIndex.clamp(0, verses.length - 1);
    var isPlaying = false;
    var showTafsir = false;
    var loadingTafsir = false;
    String? tafsirText;
    String? tafsirError;
    String? audioError;

    final completeSub = _ayahPlayer.onPlayerComplete.listen((_) {
      isPlaying = false;
    });

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.emeraldSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final cur = verses[selectedIdx];
            final surahName = quran.getSurahNameArabic(cur.surah);

            Future<void> switchVerse(int nextIdx) async {
              final clamped = nextIdx.clamp(0, verses.length - 1);
              if (clamped == selectedIdx) return;
              await _ayahPlayer.stop();
              setSheet(() {
                selectedIdx = clamped;
                isPlaying = false;
                showTafsir = false;
                loadingTafsir = false;
                tafsirText = null;
                tafsirError = null;
                audioError = null;
              });
            }

            Future<void> toggleReadAyah() async {
              if (isPlaying) {
                await _ayahPlayer.stop();
                setSheet(() => isPlaying = false);
                return;
              }
              setSheet(() {
                audioError = null;
                isPlaying = true;
              });
              try {
                await _ayahPlayer.stop();
                await _ayahPlayer.play(
                  UrlSource(TafsirService.ayahAudioUrl(cur.surah, cur.ayah)),
                );
                _ayahPlayer.onPlayerComplete.first.then((_) {
                  if (ctx.mounted) {
                    setSheet(() => isPlaying = false);
                  }
                });
              } catch (_) {
                if (ctx.mounted) {
                  setSheet(() {
                    isPlaying = false;
                    audioError = isArabic
                        ? 'تعذر تشغيل التلاوة — تأكد من الاتصال بالإنترنت'
                        : 'Could not play audio — check internet connection';
                  });
                }
              }
            }

            Future<void> openIbnKathir() async {
              setSheet(() {
                showTafsir = true;
                loadingTafsir = true;
                tafsirError = null;
              });
              try {
                final text = await TafsirService.fetchIbnKathir(cur.surah, cur.ayah);
                if (ctx.mounted) {
                  setSheet(() {
                    tafsirText = text;
                    loadingTafsir = false;
                  });
                }
              } catch (_) {
                if (ctx.mounted) {
                  setSheet(() {
                    loadingTafsir = false;
                    tafsirError = isArabic
                        ? 'تعذر تحميل تفسير ابن كثير — تأكد من الاتصال بالإنترنت'
                        : 'Could not load Tafsir Ibn Kathir — check internet connection';
                  });
                }
              }
            }

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.78,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.emeraldBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // شريط التنقل بين آيات الصفحة
                      Row(
                        children: [
                          IconButton(
                            onPressed: selectedIdx > 0
                                ? () => switchVerse(selectedIdx - 1)
                                : null,
                            icon: const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.gold,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              isArabic
                                  ? 'سورة $surahName • الآية ${f(cur.ayah)}'
                                  : '$surahName • Ayah ${cur.ayah}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.goldSoft,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: selectedIdx < verses.length - 1
                                ? () => switchVerse(selectedIdx + 1)
                                : null,
                            icon: const Icon(
                              Icons.chevron_left_rounded,
                              color: AppColors.gold,
                            ),
                          ),
                        ],
                      ),

                      // نص الآية بالخط العثماني
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.emeraldBorder),
                        ),
                        child: Text(
                          cur.text,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontFamily: 'UthmanicHafs',
                            fontSize: 21,
                            height: 1.9,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // الخياران الأساسيان: قراءة الآية | تفسير ابن كثير
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isPlaying
                                    ? const Color(0xFFB11E2D)
                                    : AppColors.gold,
                                foregroundColor: isPlaying
                                    ? Colors.white
                                    : AppColors.emeraldDeep,
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: toggleReadAyah,
                              icon: Icon(
                                isPlaying
                                    ? Icons.stop_rounded
                                    : Icons.volume_up_rounded,
                                size: 20,
                              ),
                              label: Text(
                                isPlaying
                                    ? (isArabic ? 'إيقاف القراءة' : 'Stop')
                                    : (isArabic ? 'قراءة الآية' : 'Recite Ayah'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.goldSoft,
                                side: const BorderSide(color: AppColors.emeraldBorder),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: openIbnKathir,
                              icon: const Icon(Icons.menu_book_rounded, size: 20),
                              label: Text(
                                isArabic ? 'تفسير ابن كثير' : 'Ibn Kathir Tafsir',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // وضع/إزالة علامة الوقف بدقة عند هذه الآية
                      Builder(
                        builder: (_) {
                          final isThisAyahBookmarked =
                              widget.wirdController.bookmarkedPage == pageNum &&
                              widget.wirdController.bookmarkedSurah == cur.surah &&
                              widget.wirdController.bookmarkedAyah == cur.ayah;
                          return SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: isThisAyahBookmarked
                                    ? Colors.white
                                    : const Color(0xFFFFB4BC),
                                backgroundColor: isThisAyahBookmarked
                                    ? const Color(0xFFB11E2D)
                                    : const Color(0x22B11E2D),
                                side: const BorderSide(color: Color(0xFFB11E2D)),
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () async {
                                if (isThisAyahBookmarked) {
                                  await widget.wirdController.clearBookmark();
                                } else {
                                  await widget.wirdController.setBookmarkAyah(
                                    page: pageNum,
                                    surah: cur.surah,
                                    ayah: cur.ayah,
                                  );
                                }
                                if (widget.settingsController.settings.hapticFeedback) {
                                  HapticFeedback.lightImpact();
                                }
                                setSheet(() {});
                              },
                              icon: Icon(
                                isThisAyahBookmarked
                                    ? Icons.bookmark_added_rounded
                                    : Icons.bookmark_add_outlined,
                                size: 19,
                              ),
                              label: Text(
                                isThisAyahBookmarked
                                    ? (isArabic
                                        ? 'علامة الوقف هنا ✓ (اضغط للإزالة)'
                                        : 'Bookmarked Here ✓ (Tap to Remove)')
                                    : (isArabic
                                        ? 'وضع علامة الوقف عند هذه الآية'
                                        : 'Set Bookmark at This Ayah'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      if (audioError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          audioError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFF8A80),
                            fontSize: 12.5,
                          ),
                        ),
                      ],

                      if (showTafsir) ...[
                        const SizedBox(height: 14),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldDeep,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.emeraldBorder),
                            ),
                            child: loadingTafsir
                                ? const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(20),
                                      child: CircularProgressIndicator(
                                        color: AppColors.gold,
                                      ),
                                    ),
                                  )
                                : tafsirError != null
                                    ? Text(
                                        tafsirError!,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Color(0xFFFF8A80),
                                          fontSize: 13.5,
                                        ),
                                      )
                                    : SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isArabic
                                                  ? 'تفسير الإمام ابن كثير:'
                                                  : 'Tafsir Ibn Kathir:',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.gold,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              tafsirText ?? '',
                                              textDirection: TextDirection.rtl,
                                              style: const TextStyle(
                                                fontSize: 14.5,
                                                height: 1.8,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    await completeSub.cancel();
    await _ayahPlayer.stop();
  }

  Future<void> _openPageVersesPicker(int pageNum) async {
    final verses = _versesOnPage(pageNum);
    if (verses.isEmpty || !mounted) return;

    final settings = widget.settingsController.settings;
    final isArabic = settings.languageCode == 'ar';
    final useArDigits = isArabic && settings.useArabicDigits;
    final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);

    final pickedIdx = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.emeraldSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.72,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.emeraldBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isArabic
                        ? 'اختر الآية للقراءة أو تفسير ابن كثير'
                        : 'Choose an Ayah to recite or read Tafsir Ibn Kathir',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.goldSoft,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: verses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final v = verses[i];
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.of(ctx).pop(i),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldCard,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.emeraldBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'سورة ${quran.getSurahNameArabic(v.surah)} • آية ${f(v.ayah)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.gold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  v.text,
                                  textDirection: TextDirection.rtl,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'UthmanicHafs',
                                    fontSize: 18,
                                    height: 1.7,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (pickedIdx != null && mounted) {
      await _openAyahActionPopup(pageNum: pageNum, initialIndex: pickedIdx);
    }
  }

  /// نافذة سريعة لتحديد آية الوقف بالظبط عند الضغط على الشريط الحريري أو زر العلامة.
  Future<void> _pickAyahBookmark(int pageNum) async {
    final verses = _versesOnPage(pageNum);
    if (verses.isEmpty || !mounted) return;

    final settings = widget.settingsController.settings;
    final isArabic = settings.languageCode == 'ar';
    final useArDigits = isArabic && settings.useArabicDigits;
    final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);
    final wc = widget.wirdController;
    final hasBookmarkOnThisPage = wc.bookmarkedPage == pageNum;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.emeraldSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.72,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.emeraldBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isArabic
                              ? 'اختر الآية التي توقفت عندها'
                              : 'Choose exact Ayah to bookmark',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.goldSoft,
                          ),
                        ),
                      ),
                      if (hasBookmarkOnThisPage)
                        TextButton(
                          onPressed: () async {
                            await wc.clearBookmark();
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          },
                          child: Text(
                            isArabic ? 'إزالة العلامة' : 'Remove',
                            style: const TextStyle(
                              color: Color(0xFFFF8A80),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      itemCount: verses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final v = verses[i];
                        final isSelected = wc.bookmarkedPage == pageNum &&
                            wc.bookmarkedSurah == v.surah &&
                            wc.bookmarkedAyah == v.ayah;
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            await wc.setBookmarkAyah(
                              page: pageNum,
                              surah: v.surah,
                              ayah: v.ayah,
                            );
                            if (settings.hapticFeedback) {
                              HapticFeedback.lightImpact();
                            }
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0x33B11E2D)
                                  : AppColors.emeraldCard,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFD93848)
                                    : AppColors.emeraldBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  color: isSelected
                                      ? const Color(0xFFD93848)
                                      : AppColors.gold,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        'سورة ${quran.getSurahNameArabic(v.surah)} • آية ${f(v.ayah)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.gold,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        v.text,
                                        textDirection: TextDirection.rtl,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'UthmanicHafs',
                                          fontSize: 17.5,
                                          height: 1.65,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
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

  static String _mushafPageUrl(int pageNumber) =>
      'https://cdn.jsdelivr.net/gh/QuranHub/quran-pages-images@main/kfgqpc/hafs-wasat/$pageNumber.jpg';

  void _precacheSurroundingPages(int centerPage) {
    if (!mounted) return;
    for (final delta in const [0, 1, -1, 2, -2, 3]) {
      final p = centerPage + delta;
      if (p >= 1 && p <= 604) {
        precacheImage(NetworkImage(_mushafPageUrl(p)), context);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheSurroundingPages(_currentPage);
  }

  Future<void> _onPageChanged(int index) async {
    final pageNum = index + 1;
    setState(() => _currentPage = pageNum);
    _precacheSurroundingPages(pageNum);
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
            side: const BorderSide(color: AppColors.emeraldBorder),
          ),
          title: Text(
            alreadyDone
                ? (isArabic ? 'إلغاء إتمام صفحة ${f(pageNum)}؟' : 'Unmark page $pageNum?')
                : (isArabic ? 'تم الانتهاء من القراءة حتى صفحة ${f(pageNum)}؟' : 'Finished reading up to page $pageNum?'),
            style: const TextStyle(color: AppColors.goldSoft, fontWeight: FontWeight.w700, fontSize: 17),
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
                isArabic ? 'نعم' : 'Yes',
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
                // المصحف بملء الشاشة — لمسة لإظهار الشريط، لمستان على أي آية للقراءة أو تفسير ابن كثير، وضغط مطوّل لتأكيد إتمام الصفحة
                GestureDetector(
                  onTap: () => setState(() => _showChrome = !_showChrome),
                  onDoubleTapDown: (details) =>
                      _lastDoubleTapPosition = details.localPosition,
                  onDoubleTap: isDuaPage
                      ? null
                      : () {
                          final verses = _versesOnPage(safePage);
                          if (verses.isEmpty) return;
                          final h = MediaQuery.of(context).size.height;
                          final dy = _lastDoubleTapPosition?.dy ?? (h * 0.5);
                          final ratio = ((dy - 64) / (h - 128)).clamp(0.0, 0.999);
                          final estimatedIdx =
                              (ratio * verses.length).floor().clamp(0, verses.length - 1);
                          _openAyahActionPopup(
                            pageNum: safePage,
                            initialIndex: estimatedIdx,
                          );
                        },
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
                            bookmarkedAyah: widget.wirdController.bookmarkedPage == pageNum
                                ? widget.wirdController.bookmarkedAyah
                                : null,
                            onToggleBookmark: () => _pickAyahBookmark(pageNum),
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
                            tooltip: isArabic ? 'قراءة وتفسير ابن كثير' : 'Recite & Tafsir Ibn Kathir',
                            onPressed: () => _openPageVersesPicker(safePage),
                            icon: const Icon(
                              Icons.record_voice_over_outlined,
                              color: AppColors.gold,
                              size: 21,
                            ),
                          ),
                        if (!isDuaPage)
                          IconButton(
                            tooltip: isArabic ? 'وضع علامة الوقف بالآية' : 'Bookmark Exact Ayah',
                            onPressed: () => _pickAyahBookmark(safePage),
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
    this.bookmarkedAyah,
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
  final int? bookmarkedAyah;
  final VoidCallback onToggleBookmark;
  final bool useArabicDigits;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final pageData = quran.getPageData(pageNumber);
    // صفحات ١–٢ بدون إطار زخرفي نهائياً، وصفحات ٣–٦٠٤ من مصحف مجمع الملك فهد بأرقام آيات ملوّنة ومقصوصة الحواف تماماً
    final mushafImageUrl = _MushafPageReaderScreenState._mushafPageUrl(pageNumber);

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
    final Color ayahNumColor =
        nightPaper ? AppColors.goldSoft : const Color(0xFF0E6B47);
    final Color mutedInk = nightPaper ? AppColors.goldSoft : const Color(0xFF4E432C);

    // مصفوفة ذكية للوضع الليلي تحوّل خلفية الورق البيضاء إلى نفس لون الخلفية الزمردية تماماً (بدون أي مربع أسود)
    // وتجعل خط المصحف أبيض ناصعاً وأرقام الآيات ملوّنة واضحة
    final double bgR = paperBg.r * 255.0;
    final double bgG = paperBg.g * 255.0;
    final double bgB = paperBg.b * 255.0;
    const double inkR = 240.0;
    const double inkG = 245.0;
    const double inkB = 242.0;
    final nightSeamlessMatrix = ColorFilter.matrix(<double>[
      (bgR - inkR) / 255.0, 0, 0, 0, inkR,
      0, (bgG - inkG) / 255.0, 0, 0, inkG,
      0, 0, (bgB - inkB) / 255.0, 0, inkB,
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

            final spans = <InlineSpan>[];
            for (var v = start; v <= end; v++) {
              spans.add(
                TextSpan(
                  text: '${quran.getVerse(surahNum, v, verseEndSymbol: false)} ',
                  style: TextStyle(color: inkColor),
                ),
              );
              spans.add(
                TextSpan(
                  text: '${quran.getVerseEndSymbol(v)} ',
                  style: TextStyle(
                    color: ayahNumColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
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
                Text.rich(
                  TextSpan(children: spans),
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

    Widget rawImg = Image.network(
      mushafImageUrl,
      fit: BoxFit.fill,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      loadingBuilder: (ctx, child, progress) {
        if (progress == null) return child;
        // لا نبدّل لخط مختلف أثناء التحميل أبداً؛ نعرض مؤشر تحميل هادئ بلون الورق فقط
        return Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: nightPaper ? AppColors.goldDim : const Color(0xFFB59B62),
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => offlineFallback(),
    );

    // في صفحات المتن (٣..٦٠٤): قصّ دقيق بالبكسل لإزالة الإطار الخارجي فقط مع إبقاء الـ ١٥ سطراً
    // وأرقام الآيات الملوّنة مالية الشاشة بالكامل بدون قص أي حرف أو تشكيل (قياسات دقيقة: 84.26% عرض × 89.29% ارتفاع)
    if (pageNumber > 2) {
      rawImg = ClipRect(
        child: Transform.scale(
          scaleX: 1.19,
          scaleY: 1.125,
          child: rawImg,
        ),
      );
    }

    // مزج سلس مع خلفية الصفحة في الوضعين: النهاري (Multiply) والليلي (تحويل مباشر لنفس لون paperBg بدون مربع أسود)
    final Widget mushafImg = nightPaper
        ? ColorFiltered(colorFilter: nightSeamlessMatrix, child: rawImg)
        : ColorFiltered(
            colorFilter: ColorFilter.mode(paperBg, BlendMode.multiply),
            child: rawImg,
          );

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
                // شريط علوي واضح: اسم السورة فوق على اليمين والجزء على الشمال
                Padding(
                  padding: const EdgeInsets.fromLTRB(54, 4, 16, 4),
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
                      if (isCompleted)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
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
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                          decoration: BoxDecoration(
                            color: nightPaper
                                ? AppColors.emeraldCard
                                : const Color(0xFFF3DFA6),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.emeraldBorder),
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
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),

                // متن المصحف متناسق ومالي الشاشة بالكامل
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: pageNumber <= 2 ? 6 : 2,
                      vertical: pageNumber <= 2 ? 4 : 0,
                    ),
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

          // شريط العلامة الحريرية الحمراء المعلّقة في أعلى المصحف (مع رقم الآية المحددة بدقة)
          Positioned(
            top: 0,
            left: 18,
            child: GestureDetector(
              onTap: onToggleBookmark,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 28,
                    height: isBookmarked ? 78 : 34,
                    child: CustomPaint(
                      painter: _SilkRibbonPainter(active: isBookmarked),
                    ),
                  ),
                  if (isBookmarked && bookmarkedAyah != null)
                    Container(
                      margin: const EdgeInsets.only(top: 6, right: 4, left: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xE6B11E2D),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFEBD27E), width: 0.9),
                      ),
                      child: Text(
                        isArabic
                            ? 'آية ${formatArabicNumber(bookmarkedAyah!, useArabicDigits: useArabicDigits)}'
                            : 'Ayah $bookmarkedAyah',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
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
                  border: Border.all(color: AppColors.emeraldBorder),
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
