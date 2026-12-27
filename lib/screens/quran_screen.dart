import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../services/settings_service.dart';
import 'surah_reader_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({
    super.key,
    required this.settingsController,
  });

  final SettingsController settingsController;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  static const _kBookmarkSurah = 'quran_bookmark_surah';
  static const _kBookmarkVerse = 'quran_bookmark_verse';

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int? _bookmarkSurah;
  int? _bookmarkVerse;

  @override
  void initState() {
    super.initState();
    _loadBookmark();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _bookmarkSurah = prefs.getInt(_kBookmarkSurah);
      _bookmarkVerse = prefs.getInt(_kBookmarkVerse);
    });
  }

  Future<void> _openSurah(int surahNumber, {int? initialVerse}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderScreen(
          surahNumber: surahNumber,
          initialVerse: initialVerse,
          settingsController: widget.settingsController,
        ),
      ),
    );
    await _loadBookmark();
  }

  bool _matchesQuery(int surahNum) {
    if (_query.isEmpty) return true;
    final q = _query.trim().toLowerCase();
    final ar = quran.getSurahNameArabic(surahNum).toLowerCase();
    final en = quran.getSurahName(surahNum).toLowerCase();
    final enTrans = quran.getSurahNameEnglish(surahNum).toLowerCase();
    return ar.contains(q) ||
        en.contains(q) ||
        enTrans.contains(q) ||
        surahNum.toString() == q;
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final strings = AppStrings(settings.languageCode);
    final isArabic = strings.isArabic;
    final useArDigits = isArabic && settings.useArabicDigits;

    final surahs = List<int>.generate(quran.totalSurahCount, (i) => i + 1)
        .where(_matchesQuery)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.emeraldDeep,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Text(
                strings.quranTitle,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            // بطاقة متابعة القراءة (العلامة المحفوظة)
            if (_bookmarkSurah != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Material(
                  color: AppColors.emeraldCard,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _openSurah(
                      _bookmarkSurah!,
                      initialVerse: _bookmarkVerse,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.goldDim),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.bookmark_rounded,
                            color: AppColors.goldSoft,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.continueReadingLabel,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.goldDim,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isArabic
                                      ? 'سورة ${quran.getSurahNameArabic(_bookmarkSurah!)}'
                                          '${_bookmarkVerse != null ? ' • آية ${formatArabicNumber(_bookmarkVerse!, useArabicDigits: useArDigits)}' : ''}'
                                      : 'Surah ${quran.getSurahName(_bookmarkSurah!)}'
                                          '${_bookmarkVerse != null ? ' • Ayah $_bookmarkVerse' : ''}',
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.goldSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.gold,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // حقل البحث عن سورة
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                decoration: InputDecoration(
                  hintText: strings.searchSurahHint,
                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.emeraldSurface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.emeraldBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.emeraldBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.goldDim),
                  ),
                ),
              ),
            ),

            // قائمة السور الـ 114
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
                itemCount: surahs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, index) {
                  final num = surahs[index];
                  final verses = quran.getVerseCount(num);
                  final place = quran.getPlaceOfRevelation(num);
                  final placeLabel = isArabic
                      ? (place == 'Makkah' ? 'مكية' : 'مدنية')
                      : (place == 'Makkah' ? 'Meccan' : 'Medinan');
                  final verseLabel = isArabic
                      ? '${formatArabicNumber(verses, useArabicDigits: useArDigits)} آية'
                      : '$verses ayahs';

                  return Material(
                    color: AppColors.emeraldSurface,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _openSurah(num),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.emeraldBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.emeraldCard,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.emeraldBorder),
                              ),
                              child: Text(
                                formatArabicNumber(num, useArabicDigits: useArDigits),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.gold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isArabic
                                        ? 'سورة ${quran.getSurahNameArabic(num)}'
                                        : quran.getSurahName(num),
                                    style: const TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$placeLabel • $verseLabel',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!isArabic)
                              Text(
                                quran.getSurahNameArabic(num),
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: AppColors.goldDim,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
