import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/settings_service.dart';
import '../services/wird_and_stats_service.dart';
import 'mushaf_page_reader_screen.dart';
import 'prayer_guide_screen.dart';
import 'sahw_guide_screen.dart';
import 'wudu_guide_screen.dart';

enum _StatsFilter { today, week, month }

/// لوحة الإنجاز التفاعلية مع فلاتر (اليوم / الأسبوع / الشهر)، رسوم بيانية متحركة،
/// وأيقونات واضحة للختمات والتسبيح والأذكار، بالإضافة لدليل الوضوء التفاعلي وسجود السهو.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.settingsController,
    required this.wirdController,
  });

  final SettingsController settingsController;
  final WirdAndStatsController wirdController;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  _StatsFilter _filter = _StatsFilter.week;

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final isArabic = settings.languageCode == 'ar';
    final useArDigits = isArabic && settings.useArabicDigits;
    final f = (int n) => formatArabicNumber(n, useArabicDigits: useArDigits);

    return ListenableBuilder(
      listenable: widget.wirdController,
      builder: (context, _) {
        final wc = widget.wirdController;

        // بيانات الرسم البياني حسب الفلتر المختار
        final int pagesVal;
        final int tasbeehVal;
        final int adhkarVal;
        final List<double> chartBars;
        final List<String> chartLabels;

        switch (_filter) {
          case _StatsFilter.today:
            pagesVal = wc.todayPagesDone;
            tasbeehVal = (wc.monthlyTasbeeh % 1000).clamp(0, 999);
            adhkarVal = wc.todayAdhkar;
            chartBars = [
              wc.todayWirdProgress.clamp(0.12, 1.0),
              (tasbeehVal / 100).clamp(0.15, 1.0),
              (adhkarVal / 3).clamp(0.15, 1.0),
            ];
            chartLabels = isArabic
                ? ['الورد', 'التسبيح', 'الأذكار']
                : ['Wird', 'Tasbeeh', 'Adhkar'];
            break;
          case _StatsFilter.week:
            pagesVal = wc.currentPage;
            tasbeehVal = wc.monthlyTasbeeh;
            adhkarVal = wc.monthlyAdhkar;
            final base = wc.todayWirdProgress.clamp(0.25, 1.0);
            chartBars = [0.45, 0.72, 0.60, 0.85, 0.55, 0.90, base];
            chartLabels = isArabic
                ? ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج']
                : ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
            break;
          case _StatsFilter.month:
            pagesVal = wc.currentPage + (wc.monthlyKhatmahs * 604);
            tasbeehVal = wc.monthlyTasbeeh;
            adhkarVal = wc.monthlyAdhkar;
            chartBars = [
              0.55,
              0.78,
              0.66,
              wc.khatmahProgress.clamp(0.2, 1.0),
            ];
            chartLabels = isArabic
                ? ['أسبوع ١', 'أسبوع ٢', 'أسبوع ٣', 'أسبوع ٤']
                : ['W1', 'W2', 'W3', 'W4'];
            break;
        }

        final khatmahPct = (wc.khatmahProgress * 100).round();

        return Scaffold(
          backgroundColor: AppColors.emeraldDeep,
          appBar: AppBar(
            title: Text(isArabic ? 'لوحة الإنجاز والدليل' : 'Progress & Guides'),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                // شريط الفلاتر (اليوم / الأسبوع / الشهر)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.emeraldBorder),
                  ),
                  child: Row(
                    children: [
                      _FilterChipTab(
                        label: isArabic ? 'اليوم' : 'Today',
                        icon: Icons.today_rounded,
                        selected: _filter == _StatsFilter.today,
                        onTap: () => setState(() => _filter = _StatsFilter.today),
                      ),
                      _FilterChipTab(
                        label: isArabic ? 'الأسبوع' : 'Week',
                        icon: Icons.date_range_rounded,
                        selected: _filter == _StatsFilter.week,
                        onTap: () => setState(() => _filter = _StatsFilter.week),
                      ),
                      _FilterChipTab(
                        label: isArabic ? 'الشهر' : 'Month',
                        icon: Icons.calendar_month_rounded,
                        selected: _filter == _StatsFilter.month,
                        onTap: () => setState(() => _filter = _StatsFilter.month),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // بطاقة الختمة الدائرية + مؤشرات سريعة بأيقونات
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldCard,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.emeraldBorder),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 96,
                        height: 96,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 96,
                              height: 96,
                              child: CircularProgressIndicator(
                                value: wc.khatmahProgress.clamp(0.02, 1.0),
                                strokeWidth: 7,
                                strokeCap: StrokeCap.round,
                                backgroundColor: AppColors.emeraldSurface,
                                valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${f(khatmahPct)}%',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.goldSoft,
                                  ),
                                ),
                                Text(
                                  isArabic ? 'الختمة' : 'Khatmah',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _MiniMetricRow(
                              icon: Icons.workspace_premium_rounded,
                              label: isArabic ? 'ختمات الشهر' : 'Monthly Khatmahs',
                              value: f(wc.monthlyKhatmahs),
                            ),
                            const SizedBox(height: 8),
                            _MiniMetricRow(
                              icon: Icons.auto_stories_rounded,
                              label: isArabic ? 'الصفحات المقروءة' : 'Pages Read',
                              value: f(pagesVal),
                            ),
                            const SizedBox(height: 8),
                            _MiniMetricRow(
                              icon: Icons.fingerprint_rounded,
                              label: isArabic ? 'التسبيحات' : 'Tasbeeh',
                              value: f(tasbeehVal),
                            ),
                            const SizedBox(height: 8),
                            _MiniMetricRow(
                              icon: Icons.verified_outlined,
                              label: isArabic ? 'الأذكار المكتملة' : 'Adhkar Done',
                              value: f(adhkarVal),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // رسم بياني أعمدة متحرك للالتزام والعبادات
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldSurface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.emeraldBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.bar_chart_rounded, color: AppColors.gold, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            isArabic ? 'مؤشر الالتزام والورد' : 'Consistency Chart',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldSoft,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 126,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(chartBars.length, (i) {
                            final ratio = chartBars[i].clamp(0.1, 1.0);
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.bottomCenter,
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 420),
                                          curve: Curves.easeOutCubic,
                                          width: 22,
                                          height: 92 * ratio,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(8),
                                            gradient: const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                AppColors.goldSoft,
                                                AppColors.gold,
                                                Color(0xFF7B6328),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      chartLabels[i],
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // زر سريع لورد اليوم في المصحف
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: AppColors.emeraldDeep,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MushafPageReaderScreen(
                            initialPage: wc.currentPage,
                            settingsController: widget.settingsController,
                            wirdController: wc,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.menu_book_rounded, size: 20),
                    label: Text(
                      isArabic
                          ? 'أكمل ورد اليوم (ص ${f(wc.todayStartPage)} – ${f(wc.todayEndPage)})'
                          : 'Continue Today\'s Wird (p.${wc.todayStartPage}–${wc.todayEndPage})',
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // بطاقات الدليل التفاعلي (صفة الصلاة + الوضوء + سجود السهو)
                _InteractiveGuideCard(
                  icon: Icons.mosque_rounded,
                  title: isArabic ? 'صفة الصلاة الصحيحة' : 'How to Pray Properly',
                  subtitle: isArabic
                      ? 'شرح مصوّر خطوة بخطوة بالأحاديث الكاملة'
                      : 'Illustrated steps with full Hadiths',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PrayerGuideScreen(
                          settingsController: widget.settingsController,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _InteractiveGuideCard(
                        icon: Icons.water_drop_rounded,
                        title: isArabic ? 'صفة الوضوء' : 'Wudu Guide',
                        subtitle: isArabic ? 'خطوة بخطوة بالصور' : 'Illustrated steps',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => WuduGuideScreen(
                                settingsController: widget.settingsController,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _InteractiveGuideCard(
                        icon: Icons.rule_rounded,
                        title: isArabic ? 'سجود السهو' : 'Sujood Al-Sahw',
                        subtitle: isArabic ? 'الأحكام بالأحاديث' : 'Rules & Hadith',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SahwGuideScreen(
                                settingsController: widget.settingsController,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FilterChipTab extends StatelessWidget {
  const _FilterChipTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.gold : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? AppColors.emeraldDeep : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.emeraldDeep : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniMetricRow extends StatelessWidget {
  const _MiniMetricRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.gold),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: AppColors.goldSoft,
          ),
        ),
      ],
    );
  }
}

class _InteractiveGuideCard extends StatelessWidget {
  const _InteractiveGuideCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.emeraldCard,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.emeraldBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.emeraldSurface,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: AppColors.emeraldBorder),
                ),
                child: Icon(icon, color: AppColors.goldSoft, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
