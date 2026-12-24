import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';

/// شاشة الإعداد السريع لأتمتة وضع الطيران / عدم الإزعاج على آيفون
/// عبر تطبيق Apple Shortcuts المدمج — متوافقة 100% مع شروط App Store.
class IosAutomationScreen extends StatelessWidget {
  const IosAutomationScreen({
    super.key,
    required this.languageCode,
  });

  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(languageCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.iosAutoScreenTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.emeraldSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.emeraldBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.airplanemode_active_rounded,
                  color: AppColors.gold,
                  size: 26,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    strings.iosAutoIntro,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.65,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _StepCard(
            icon: Icons.bolt_rounded,
            title: strings.iosStep1Title,
            description: strings.iosStep1Desc,
          ),
          const SizedBox(height: 12),
          _StepCard(
            icon: Icons.do_not_disturb_on_outlined,
            title: strings.iosStep2Title,
            description: strings.iosStep2Desc,
          ),
          const SizedBox(height: 12),
          _StepCard(
            icon: Icons.check_circle_outline_rounded,
            title: strings.iosStep3Title,
            description: strings.iosStep3Desc,
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.emeraldCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.emeraldBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.gold, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.65,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
