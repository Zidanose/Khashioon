import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../services/adhan_notification_service.dart';
import '../services/settings_service.dart';
import '../services/wird_and_stats_service.dart';
import 'khatmah_dua_screen.dart';
import 'mushaf_page_reader_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({
    super.key,
    required this.settingsController,
    required this.wirdController,
  });

  final SettingsController settingsController;
  final WirdAndStatsController wirdController;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openMushafPage(int pageNumber) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MushafPageReaderScreen(
          initialPage: pageNumber,
          settingsController: widget.settingsController,
          wirdController: widget.wirdController,
        ),
      ),
    );
  }

  void _showWirdSetupSheet(bool isArabic, bool useArDigits) {
    var active = widget.wirdController.wirdActive;
    var days = widget.wirdController.targetDays;
    var reminderHour = widget.wirdController.reminderHour;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.emeraldSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final perDay = (604 / days).ceil();
            final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);
            final reminderOptions = <(int, String)>[
              (18, isArabic ? '٦ مساءً' : '6 PM'),
              (20, isArabic ? '٨ مساءً' : '8 PM'),
              (21, isArabic ? '٩ مساءً' : '9 PM'),
              (22, isArabic ? '١٠ مساءً' : '10 PM'),
            ];
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                    const SizedBox(height: 16),
                    Text(
                      isArabic ? 'خطة الختمة والورد اليومي' : 'Khatmah & Daily Wird Plan',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldSoft,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        isArabic
                            ? 'تفعيل الورد وتنبيه التأخير اليومي'
                            : 'Enable Wird & Late-Day Reminder',
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                      ),
                      value: active,
                      onChanged: (v) => setSheet(() => active = v),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isArabic
                          ? 'تختم المصحف في ${f(days)} يوماً ← تقرأ ${f(perDay)} صفحة يومياً'
                          : 'Finish Quran in $days days → $perDay pages/day',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldSoft,
                      ),
                    ),
                    Slider(
                      value: days.toDouble(),
                      min: 7,
                      max: 90,
                      divisions: 83,
                      onChanged: (v) => setSheet(() => days = v.round()),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [15, 30, 60].map((presetDays) {
                        final sel = days == presetDays;
                        return ChoiceChip(
                          label: Text(
                            isArabic ? '${f(presetDays)} يوم' : '$presetDays days',
                          ),
                          selected: sel,
                          showCheckmark: false,
                          selectedColor: AppColors.gold,
                          backgroundColor: AppColors.emeraldCard,
                          labelStyle: TextStyle(
                            color: sel ? AppColors.emeraldDeep : AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                          onSelected: (_) => setSheet(() => days = presetDays),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isArabic
                          ? 'وقت إشعار التذكير إذا تأخرت عن ورد اليوم:'
                          : 'Reminder time if today\'s Wird isn\'t finished:',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: reminderOptions.map((opt) {
                        final sel = reminderHour == opt.$1;
                        return ChoiceChip(
                          label: Text(opt.$2),
                          selected: sel,
                          showCheckmark: false,
                          selectedColor: AppColors.gold,
                          backgroundColor: AppColors.emeraldCard,
                          labelStyle: TextStyle(
                            color: sel ? AppColors.emeraldDeep : AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                          onSelected: (_) => setSheet(() => reminderHour = opt.$1),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.emeraldDeep,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () async {
                          await AdhanNotificationService.requestPermissions();
                          await widget.wirdController.configureWird(
                            active: active,
                            targetDays: days,
                            reminderHour: reminderHour,
                            reminderMinute: 0,
                          );
                          await AdhanNotificationService.scheduleDailyWirdReminder(
                            wirdController: widget.wirdController,
                            isArabic: isArabic,
                          );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                        child: Text(
                          isArabic ? 'حفظ خطة الورد والتنبيه' : 'Save Wird Plan & Reminder',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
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
    final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);

    final surahs = List<int>.generate(quran.totalSurahCount, (i) => i + 1)
        .where(_matchesQuery)
        .toList();

    return ListenableBuilder(
      listenable: widget.wirdController,
      builder: (context, _) {
        final wc = widget.wirdController;

        return Scaffold(
          backgroundColor: AppColors.emeraldDeep,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          strings.quranTitle,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showWirdSetupSheet(isArabic, useArDigits),
                        icon: const Icon(Icons.event_note_outlined, size: 18, color: AppColors.gold),
                        label: Text(
                          isArabic ? 'خطة الورد' : 'Wird Plan',
                          style: const TextStyle(color: AppColors.goldSoft, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),

                // بطاقة الورد اليومي وفتح المصحف الحقيقي (604 صفحات)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Material(
                    color: AppColors.emeraldCard,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _openMushafPage(wc.currentPage),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.gold),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.auto_stories_rounded, color: AppColors.goldSoft, size: 22),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    isArabic ? 'افتح المصحف • ورد اليوم' : 'Open Mushaf • Today\'s Wird',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.goldSoft,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded, color: AppColors.gold),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isArabic
                                  ? 'ورد اليوم: ص ${f(wc.todayStartPage)}–${f(wc.todayEndPage)} • متبقي ${f(wc.todayRemainingPages)} صفحة (اضغط مطوّلاً على الصفحة لإتمامها)'
                                  : 'Today: p.${wc.todayStartPage}–${wc.todayEndPage} • ${wc.todayRemainingPages} left (long-press page to complete)',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: wc.todayWirdProgress,
                                minHeight: 5,
                                backgroundColor: AppColors.emeraldSurface,
                                valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                if (wc.bookmarkedPage != null) ...[
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.goldSoft,
                                        side: const BorderSide(color: Color(0xFFB11E2D)),
                                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      onPressed: () => _openMushafPage(wc.bookmarkedPage!),
                                      icon: const Icon(Icons.bookmark_rounded, size: 16, color: Color(0xFFD93848)),
                                      label: Text(
                                        isArabic
                                            ? 'علامة الوقف (ص ${f(wc.bookmarkedPage!)})'
                                            : 'Bookmark (p.${wc.bookmarkedPage!})',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.goldSoft,
                                      side: const BorderSide(color: AppColors.goldDim),
                                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => KhatmahDuaScreen(
                                            settingsController: widget.settingsController,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.auto_awesome_outlined, size: 16, color: AppColors.gold),
                                    label: Text(
                                      isArabic ? 'دعاء ختم القرآن' : 'Khatmah Dua',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                              ],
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

                // قائمة السور الـ 114 — الضغط على أي سورة يفتحها مباشرة على صفحتها في المصحف الحقيقي
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
                    itemCount: surahs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final num = surahs[index];
                      final verses = quran.getVerseCount(num);
                      final startPage = quran.getPageNumber(num, 1);
                      final inWird = wc.isPageInTodayWird(startPage);
                      final place = quran.getPlaceOfRevelation(num);
                      final placeLabel = isArabic
                          ? (place == 'Makkah' ? 'مكية' : 'مدنية')
                          : (place == 'Makkah' ? 'Meccan' : 'Medinan');
                      final metaLabel = isArabic
                          ? '$placeLabel • ${f(verses)} آية • ص ${f(startPage)}'
                          : '$placeLabel • $verses ayahs • p.$startPage';

                      return Material(
                        color: inWird ? AppColors.emeraldCard : AppColors.emeraldSurface,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _openMushafPage(startPage),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: inWird ? AppColors.gold : AppColors.emeraldBorder,
                              ),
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
                                    border: Border.all(
                                      color: inWird ? AppColors.gold : AppColors.emeraldBorder,
                                    ),
                                  ),
                                  child: Text(
                                    f(num),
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
                                        metaLabel,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (inWird)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.emeraldSurface,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: AppColors.gold),
                                    ),
                                    child: Text(
                                      isArabic ? 'الورد' : 'Wird',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.goldSoft,
                                      ),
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
      },
    );
  }
}
