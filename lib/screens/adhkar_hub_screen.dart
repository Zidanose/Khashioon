import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/adhkar_data.dart';
import '../services/settings_service.dart';
import 'adhkar_reader_screen.dart';
import 'tasbeeh_screen.dart';

class AdhkarHubScreen extends StatelessWidget {
  const AdhkarHubScreen({
    super.key,
    required this.settingsController,
  });

  final SettingsController settingsController;

  void _openCategory(BuildContext context, AdhkarCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdhkarReaderScreen(
          category: category,
          settingsController: settingsController,
        ),
      ),
    );
  }

  void _openTasbeeh(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TasbeehScreen(settingsController: settingsController),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = settingsController.settings;
    final strings = AppStrings(settings.languageCode);

    return Scaffold(
      backgroundColor: AppColors.emeraldDeep,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Text(
              strings.tabAdhkar,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              strings.adhkarHubSubtitle,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            _AdhkarHubCard(
              icon: Icons.mosque_outlined,
              title: strings.adhkarAfterPrayer,
              subtitle: strings.adhkarAfterPrayerSub,
              onTap: () => _openCategory(context, AdhkarCategory.afterPrayer),
            ),
            const SizedBox(height: 12),
            _AdhkarHubCard(
              icon: Icons.wb_sunny_outlined,
              title: strings.adhkarMorning,
              subtitle: strings.adhkarMorningSub,
              onTap: () => _openCategory(context, AdhkarCategory.morning),
            ),
            const SizedBox(height: 12),
            _AdhkarHubCard(
              icon: Icons.nights_stay_outlined,
              title: strings.adhkarEvening,
              subtitle: strings.adhkarEveningSub,
              onTap: () => _openCategory(context, AdhkarCategory.evening),
            ),
            const SizedBox(height: 12),
            _AdhkarHubCard(
              icon: Icons.fingerprint_rounded,
              title: strings.tasbeehTitle,
              subtitle: strings.tasbeehSub,
              onTap: () => _openTasbeeh(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdhkarHubCard extends StatelessWidget {
  const _AdhkarHubCard({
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
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.emeraldBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.emeraldSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.emeraldBorder),
                ),
                child: Icon(icon, color: AppColors.gold, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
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
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
