import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/adhkar_data.dart';
import '../models/prayer_preset.dart';
import '../services/settings_service.dart';
import '../services/wird_and_stats_service.dart';
import 'adhkar_reader_screen.dart';
import 'dashboard_screen.dart';
import 'prayer_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.settingsController,
    this.wirdController,
  });

  final SettingsController settingsController;
  final WirdAndStatsController? wirdController;

  Future<void> _onSelectPrayer(
    BuildContext context,
    PrayerPreset preset,
    AppStrings strings,
  ) async {
    final settings = settingsController.settings;

    // في الوضع الحر (نافلة) نبدأ مباشرة أو نعرض تذكير عدم الإزعاج إن كان مفعّلاً
    if (preset.isFreeMode) {
      if (settings.showDndReminder) {
        final proceed = await _showSimpleDndSheet(context, preset, strings);
        if (proceed != true || !context.mounted) return;
      }
      if (!context.mounted) return;
      await _openPrayer(context, preset.options.first);
      return;
    }

    // للصلوات الخمس: نافذة واحدة لاختيار الفرض أو السنة القبلية أو البعدية
    final chosen = await _showPrayerOptionsSheet(context, preset, strings);
    if (chosen == null || !context.mounted) return;
    await _openPrayer(context, chosen);
  }

  Future<void> _openPrayer(BuildContext context, PrayerOption option) async {
    final openAdhkar = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PrayerScreen(
          option: option,
          settings: settingsController.settings,
        ),
      ),
    );
    if (openAdhkar == true && context.mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => AdhkarReaderScreen(
            category: AdhkarCategory.afterPrayer,
            settingsController: settingsController,
          ),
        ),
      );
    }
  }

  Future<PrayerOption?> _showPrayerOptionsSheet(
    BuildContext context,
    PrayerPreset preset,
    AppStrings strings,
  ) {
    final settings = settingsController.settings;
    return showDialog<PrayerOption>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.emeraldSurface,
          insetPadding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(
              color: AppColors.emeraldBorder,
              width: 1.2,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(preset.icon, color: AppColors.gold, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        strings.choosePrayerKindPrompt(preset.id),
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.25,
                  ),
                  itemCount: preset.options.length,
                  itemBuilder: (context, index) {
                    final opt = preset.options[index];
                    final isFard = opt.kind == PrayerKind.fard;
                    return Material(
                      color: isFard ? AppColors.gold : AppColors.emeraldCard,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => Navigator.of(dialogContext).pop(opt),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: isFard
                                ? null
                                : Border.all(color: AppColors.emeraldBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Icon(
                                isFard
                                    ? Icons.star_rounded
                                    : Icons.auto_awesome_outlined,
                                size: 22,
                                color: isFard
                                    ? AppColors.emeraldDeep
                                    : AppColors.gold,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    strings.optionKindLabel(opt.kind),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: isFard
                                          ? AppColors.emeraldDeep
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    strings.rakaatCountLabel(
                                      opt.targetRakaat,
                                      useArabicDigits: settings.useArabicDigits,
                                    ),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isFard
                                          ? AppColors.emeraldDeep
                                              .withValues(alpha: 0.8)
                                          : AppColors.goldSoft,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (settings.showDndReminder) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.do_not_disturb_on_outlined,
                        size: 15,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          strings.dndCompactHint(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<bool?> _showSimpleDndSheet(
    BuildContext context,
    PrayerPreset preset,
    AppStrings strings,
  ) {
    final prayerTitle = strings.prayerName(preset.id);
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.emeraldSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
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
                const SizedBox(height: 18),
                const Icon(
                  Icons.do_not_disturb_on_outlined,
                  color: AppColors.gold,
                  size: 38,
                ),
                const SizedBox(height: 12),
                Text(
                  strings.dndTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.dndBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: AppColors.emeraldDeep,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () => Navigator.of(sheetContext).pop(true),
                    child: Text(
                      strings.startPrayerButton(prayerTitle),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    settingsController.update(
                      settingsController.settings.copyWith(
                        showDndReminder: false,
                      ),
                    );
                    Navigator.of(sheetContext).pop(true);
                  },
                  child: Text(
                    strings.dndDontShowAgain,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsController,
      builder: (context, _) {
        final strings = AppStrings(settingsController.settings.languageCode);

        return Scaffold(
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.asset(
                                'assets/images/logo.jpg',
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.appName,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.goldSoft,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  strings.appSubtitle,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            if (wirdController != null)
                              IconButton(
                                tooltip: strings.isArabic
                                    ? 'إنجازي والدليل الشرعي'
                                    : 'My Progress & Guides',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => DashboardScreen(
                                        settingsController: settingsController,
                                        wirdController: wirdController!,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.insights_rounded,
                                  color: AppColors.goldSoft,
                                ),
                              ),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.goldSoft,
                                side: const BorderSide(
                                  color: AppColors.emeraldBorder,
                                ),
                                minimumSize: const Size(48, 38),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: settingsController.toggleLanguage,
                              child: Text(
                                strings.languageToggleLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: strings.settings,
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => SettingsScreen(
                                      settingsController: settingsController,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.tune_rounded,
                                color: AppColors.goldSoft,
                                size: 26,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                    child: Text(
                      strings.homePrompt,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 1.18,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final preset = PrayerPreset.all[index];
                        return _PrayerCard(
                          preset: preset,
                          name: strings.prayerName(preset.id),
                          subtitle: strings.prayerSubtitle(preset.id),
                          onTap: () =>
                              _onSelectPrayer(context, preset, strings),
                        );
                      },
                      childCount: PrayerPreset.all.length,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.emeraldBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.verified_user_outlined,
                            color: AppColors.gold,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              strings.offlineBanner,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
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

class _PrayerCard extends StatelessWidget {
  const _PrayerCard({
    required this.preset,
    required this.name,
    required this.subtitle,
    required this.onTap,
  });

  final PrayerPreset preset;
  final String name;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.emeraldCard,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        splashColor: AppColors.gold.withValues(alpha: 0.14),
        highlightColor: AppColors.gold.withValues(alpha: 0.08),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.emeraldBorder, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                preset.icon,
                color: AppColors.gold,
                size: 28,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
