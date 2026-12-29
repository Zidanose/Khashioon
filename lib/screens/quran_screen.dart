import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    var days = widget.wirdController.targetDays.clamp(1, 365);
    var reminderHour = widget.wirdController.reminderHour;
    var reminderMinute = widget.wirdController.reminderMinute;
    final daysController = TextEditingController(text: days.toString());

    String formatTime(int h, int m) {
      final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);
      final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
      final minStr = m.toString().padLeft(2, '0');
      final minFormatted = useArDigits
          ? minStr.split('').map((c) => f(int.parse(c))).join()
          : minStr;
      final period = isArabic
          ? (h < 12 ? 'صباحاً' : 'مساءً')
          : (h < 12 ? 'AM' : 'PM');
      return '${f(h12)}:$minFormatted $period';
    }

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
            final safeDays = days.clamp(1, 365);
            final perDay = (604 / safeDays).ceil();
            final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);

            void setDays(int next) {
              final clamped = next.clamp(1, 365);
              setSheet(() {
                days = clamped;
                daysController.text = clamped.toString();
                daysController.selection = TextSelection.collapsed(
                  offset: daysController.text.length,
                );
              });
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  14,
                  20,
                  22 + MediaQuery.of(ctx).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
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
                      const SizedBox(height: 10),
                      Text(
                        isArabic ? 'مدة الختمة (بالأيام):' : 'Khatmah duration (days):',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          IconButton.outlined(
                            style: IconButton.styleFrom(
                              side: const BorderSide(color: AppColors.emeraldBorder),
                              foregroundColor: AppColors.goldSoft,
                            ),
                            onPressed: safeDays > 1 ? () => setDays(safeDays - 1) : null,
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: daysController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
                              style: const TextStyle(
                                color: AppColors.goldSoft,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppColors.emeraldCard,
                                suffixText: isArabic ? 'يوم' : 'days',
                                suffixStyle: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13.5,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: AppColors.emeraldBorder),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: AppColors.emeraldBorder),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: AppColors.gold),
                                ),
                              ),
                              onChanged: (val) {
                                final parsed = int.tryParse(val);
                                if (parsed != null && parsed >= 1) {
                                  setSheet(() => days = parsed.clamp(1, 365));
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton.outlined(
                            style: IconButton.styleFrom(
                              side: const BorderSide(color: AppColors.emeraldBorder),
                              foregroundColor: AppColors.goldSoft,
                            ),
                            onPressed: safeDays < 365 ? () => setDays(safeDays + 1) : null,
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isArabic
                            ? 'الورد اليومي: ${f(perDay)} صفحة يومياً'
                            : 'Daily Wird: $perDay pages/day',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldSoft,
                        ),
                      ),
                      const SizedBox(height: 16),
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
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: TimeOfDay(
                              hour: reminderHour,
                              minute: reminderMinute,
                            ),
                            builder: (timeCtx, child) {
                              return Theme(
                                data: Theme.of(timeCtx).copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: AppColors.gold,
                                    onPrimary: AppColors.emeraldDeep,
                                    surface: AppColors.emeraldSurface,
                                    onSurface: AppColors.textPrimary,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setSheet(() {
                              reminderHour = picked.hour;
                              reminderMinute = picked.minute;
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.goldDim),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                color: AppColors.gold,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  formatTime(reminderHour, reminderMinute),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                isArabic ? 'تحديد الوقت' : 'Pick Time',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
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
                            final typed = int.tryParse(daysController.text.trim());
                            final finalDays = (typed ?? days).clamp(1, 365);
                            await AdhanNotificationService.requestPermissions();
                            await widget.wirdController.configureWird(
                              active: active,
                              targetDays: finalDays,
                              reminderHour: reminderHour,
                              reminderMinute: reminderMinute,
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
              ),
            );
          },
        );
      },
    ).whenComplete(daysController.dispose);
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
                                            ? (wc.bookmarkedSurah != null && wc.bookmarkedAyah != null
                                                ? 'الوقف: ${quran.getSurahNameArabic(wc.bookmarkedSurah!)} (${f(wc.bookmarkedAyah!)})'
                                                : 'علامة الوقف (ص ${f(wc.bookmarkedPage!)})')
                                            : (wc.bookmarkedSurah != null && wc.bookmarkedAyah != null
                                                ? 'Stop: ${quran.getSurahName(wc.bookmarkedSurah!)}:${wc.bookmarkedAyah}'
                                                : 'Bookmark (p.${wc.bookmarkedPage!})'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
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
