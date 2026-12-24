import 'package:flutter/material.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';

/// شاشة الخصوصية داخل التطبيق — باللغتين العربية والإنجليزية.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({
    super.key,
    this.languageCode = 'ar',
  });

  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(languageCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.privacy),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _PrivacyItem(
            icon: Icons.wifi_off_rounded,
            title: strings.privacyOfflineTitle,
            description: strings.privacyOfflineDesc,
          ),
          const SizedBox(height: 14),
          _PrivacyItem(
            icon: Icons.sensors_rounded,
            title: strings.privacySensorTitle,
            description: strings.privacySensorDesc,
          ),
          const SizedBox(height: 14),
          _PrivacyItem(
            icon: Icons.shield_outlined,
            title: strings.privacyNoDataTitle,
            description: strings.privacyNoDataDesc,
          ),
        ],
      ),
    );
  }
}

class _PrivacyItem extends StatelessWidget {
  const _PrivacyItem({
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
          Icon(icon, color: AppColors.gold, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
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
