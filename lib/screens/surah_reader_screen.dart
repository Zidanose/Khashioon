import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../services/settings_service.dart';

class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.surahNumber,
    required this.settingsController,
    this.initialVerse,
  });

  final int surahNumber;
  final SettingsController settingsController;
  final int? initialVerse;

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  static const _kFontSize = 'quran_font_size';
  static const _kBookmarkSurah = 'quran_bookmark_surah';
  static const _kBookmarkVerse = 'quran_bookmark_verse';

  late int _surah;
  double _fontSize = 24;
  int? _bookmarkedVerse;
  bool _verseByVerse = false;

  @override
  void initState() {
    super.initState();
    _surah = widget.surahNumber;
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final savedSize = prefs.getDouble(_kFontSize) ?? 24.0;
    final savedSurah = prefs.getInt(_kBookmarkSurah);
    final savedVerse = prefs.getInt(_kBookmarkVerse);
    // حفظ آخر سورة مقروءة تلقائياً
    await prefs.setInt(_kBookmarkSurah, _surah);
    if (!mounted) return;
    setState(() {
      _fontSize = savedSize.clamp(18.0, 34.0);
      _bookmarkedVerse = (savedSurah == _surah) ? savedVerse : widget.initialVerse;
    });
  }

  Future<void> _changeFontSize(double delta) async {
    final next = (_fontSize + delta).clamp(18.0, 34.0);
    setState(() => _fontSize = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kFontSize, next);
  }

  Future<void> _saveBookmark(int verseNumber, AppStrings strings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kBookmarkSurah, _surah);
    await prefs.setInt(_kBookmarkVerse, verseNumber);
    if (widget.settingsController.settings.hapticFeedback) {
      HapticFeedback.lightImpact();
    }
    if (!mounted) return;
    setState(() => _bookmarkedVerse = verseNumber);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.emeraldCard,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        content: Text(
          strings.bookmarkSavedMessage(
            verseNumber,
            useArabicDigits: widget.settingsController.settings.useArabicDigits,
          ),
          style: const TextStyle(color: AppColors.goldSoft),
        ),
      ),
    );
  }

  void _goToSurah(int nextSurah) {
    if (nextSurah < 1 || nextSurah > quran.totalSurahCount) return;
    setState(() {
      _surah = nextSurah;
      _bookmarkedVerse = null;
    });
    _loadPrefs();
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final strings = AppStrings(settings.languageCode);
    final isArabic = strings.isArabic;
    final verseCount = quran.getVerseCount(_surah);
    final showBasmala = _surah != 1 && _surah != 9;

    return Scaffold(
      backgroundColor: AppColors.emeraldDeep,
      appBar: AppBar(
        title: Text(
          isArabic
              ? 'سورة ${quran.getSurahNameArabic(_surah)}'
              : quran.getSurahName(_surah),
        ),
        actions: [
          IconButton(
            tooltip: strings.toggleQuranViewTooltip,
            onPressed: () => setState(() => _verseByVerse = !_verseByVerse),
            icon: Icon(
              _verseByVerse ? Icons.article_outlined : Icons.view_agenda_outlined,
              color: AppColors.gold,
              size: 21,
            ),
          ),
          IconButton(
            onPressed: () => _changeFontSize(-2),
            icon: const Icon(Icons.text_decrease_rounded, color: AppColors.textSecondary, size: 20),
          ),
          IconButton(
            onPressed: () => _changeFontSize(2),
            icon: const Icon(Icons.text_increase_rounded, color: AppColors.gold, size: 20),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _verseByVerse
                  ? ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                      itemCount: verseCount + (showBasmala ? 1 : 0),
                      separatorBuilder: (_, __) => const Divider(
                        color: AppColors.emeraldSurface,
                        height: 22,
                      ),
                      itemBuilder: (_, index) {
                        if (showBasmala && index == 0) {
                          return _BasmalaHeader(fontSize: _fontSize);
                        }
                        final vNum = showBasmala ? index : index + 1;
                        final isBookmarked = _bookmarkedVerse == vNum;
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _saveBookmark(vNum, strings),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: isBookmarked
                                ? BoxDecoration(
                                    color: AppColors.emeraldSurface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.emeraldBorder),
                                  )
                                : null,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  quran.getVerse(_surah, vNum, verseEndSymbol: true),
                                  textAlign: TextAlign.right,
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    fontSize: _fontSize,
                                    height: 2.0,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (!isArabic) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    quran.getVerseTranslation(_surah, vNum),
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      height: 1.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 14, 22, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showBasmala) ...[
                            _BasmalaHeader(fontSize: _fontSize),
                            const SizedBox(height: 18),
                          ],
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Wrap(
                              alignment: WrapAlignment.start,
                              runSpacing: 6,
                              children: [
                                SelectableText.rich(
                                  TextSpan(
                                    children: List.generate(verseCount, (i) {
                                      final vNum = i + 1;
                                      final isBookmarked = _bookmarkedVerse == vNum;
                                      return TextSpan(
                                        text: '${quran.getVerse(_surah, vNum, verseEndSymbol: true)} ',
                                        style: TextStyle(
                                          fontSize: _fontSize,
                                          height: 2.15,
                                          color: isBookmarked
                                              ? AppColors.goldSoft
                                              : AppColors.textPrimary,
                                          backgroundColor: isBookmarked
                                              ? AppColors.emeraldCard
                                              : null,
                                        ),
                                      );
                                    }),
                                  ),
                                  textAlign: TextAlign.justify,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),

            // شريط التنقل بين السور
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: AppColors.emeraldSurface,
                border: Border(top: BorderSide(color: AppColors.emeraldBorder)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _surah > 1 ? () => _goToSurah(_surah - 1) : null,
                    icon: const Icon(Icons.chevron_left_rounded, size: 20),
                    label: Text(strings.prevSurahLabel),
                    style: TextButton.styleFrom(foregroundColor: AppColors.gold),
                  ),
                  Text(
                    '${formatArabicNumber(_surah, useArabicDigits: isArabic && settings.useArabicDigits)} / ${formatArabicNumber(114, useArabicDigits: isArabic && settings.useArabicDigits)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _surah < quran.totalSurahCount
                        ? () => _goToSurah(_surah + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded, size: 20),
                    label: Text(strings.nextSurahLabel),
                    style: TextButton.styleFrom(foregroundColor: AppColors.gold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BasmalaHeader extends StatelessWidget {
  const _BasmalaHeader({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.emeraldSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.emeraldBorder),
      ),
      child: Text(
        quran.basmala,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontSize: (fontSize * 0.92).clamp(18, 28),
          fontWeight: FontWeight.w600,
          color: AppColors.goldSoft,
        ),
      ),
    );
  }
}
