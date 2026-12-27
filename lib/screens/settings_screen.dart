import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../services/adhkar_bubble_service.dart';
import '../services/dnd_service.dart';
import '../services/hybrid_proximity_adapter.dart';
import '../services/proximity_adapter.dart';
import '../services/settings_service.dart';
import 'ios_automation_screen.dart';
import 'privacy_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settingsController,
    this.proximityAdapter,
  });

  final SettingsController settingsController;
  final ProximityAdapter? proximityAdapter;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  StreamSubscription<bool>? _sensorSub;
  HybridProximityAdapter? _ownedHybridAdapter;
  bool _isNearNow = false;
  bool _hasDndPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshDndPermission();
    _bindLiveSensorTest();
  }

  void _bindLiveSensorTest() {
    _sensorSub?.cancel();
    _ownedHybridAdapter?.dispose();
    _ownedHybridAdapter = null;

    final s = widget.settingsController.settings;
    ProximityAdapter adapter;
    if (widget.proximityAdapter != null) {
      adapter = widget.proximityAdapter!;
    } else {
      _ownedHybridAdapter = HybridProximityAdapter(
        sensitivity: s.distanceSensitivity,
      );
      adapter = _ownedHybridAdapter!;
    }

    _sensorSub = adapter.isNearStream.listen((near) {
      if (mounted) {
        setState(() => _isNearNow = near);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshDndPermission();
    }
  }

  Future<void> _refreshDndPermission() async {
    final granted = await DndService.hasPolicyAccess();
    if (mounted) {
      setState(() => _hasDndPermission = granted);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sensorSub?.cancel();
    _ownedHybridAdapter?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settingsController,
      builder: (context, _) {
        final s = widget.settingsController.settings;
        final strings = AppStrings(s.languageCode);

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.settings),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              // بطاقة اختبار مستشعر القرب (مستشعر المكالمات) مباشرة
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.emeraldCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isNearNow
                        ? AppColors.gold
                        : AppColors.emeraldBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isNearNow
                          ? Icons.sensors_rounded
                          : Icons.sensors_off_rounded,
                      color: _isNearNow
                          ? AppColors.gold
                          : AppColors.textSecondary,
                      size: 28,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.sensorTestTitle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isNearNow
                                ? strings.sensorTestNear
                                : strings.sensorTestFar,
                            style: TextStyle(
                              fontSize: 13,
                              color: _isNearNow
                                  ? AppColors.goldSoft
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // اختيار اللغة (العربية / English)
              _SectionCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.language,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'ar', label: Text('العربية')),
                        ButtonSegment(value: 'en', label: Text('English')),
                      ],
                      selected: {s.languageCode},
                      onSelectionChanged: (selection) {
                        widget.settingsController.update(
                          s.copyWith(languageCode: selection.first),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // الفاصل الزمني بين السجدتين
              _SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.debounceTitle,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          strings.secondsLabel(
                            s.debounceSeconds,
                            useArabicDigits: s.useArabicDigits,
                          ),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.goldSoft,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.debounceSub,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Slider(
                      value: s.debounceSeconds.toDouble(),
                      min: 2,
                      max: 6,
                      divisions: 4,
                      onChanged: (val) {
                        widget.settingsController.update(
                          s.copyWith(debounceSeconds: val.round()),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // خيارات الراحة والخشوع
              _SectionCard(
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.dimScreenTitle),
                      subtitle: Text(strings.dimScreenSub),
                      value: s.dimScreen,
                      onChanged: (v) => widget.settingsController
                          .update(s.copyWith(dimScreen: v)),
                    ),
                    const Divider(color: AppColors.emeraldBorder, height: 1),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.dndToggleTitle),
                      subtitle: Text(strings.dndToggleSub),
                      value: s.showDndReminder,
                      onChanged: (v) => widget.settingsController
                          .update(s.copyWith(showDndReminder: v)),
                    ),
                    const Divider(color: AppColors.emeraldBorder, height: 1),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.hapticTitle),
                      subtitle: Text(strings.hapticSub),
                      value: s.hapticFeedback,
                      onChanged: (v) => widget.settingsController
                          .update(s.copyWith(hapticFeedback: v)),
                    ),
                    if (strings.isArabic) ...[
                      const Divider(color: AppColors.emeraldBorder, height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(strings.arabicDigitsTitle),
                        value: s.useArabicDigits,
                        onChanged: (v) => widget.settingsController
                            .update(s.copyWith(useArabicDigits: v)),
                      ),
                    ],
                    const Divider(color: AppColors.emeraldBorder, height: 1),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.simulationTitle),
                      subtitle: Text(strings.simulationSub),
                      value: s.simulationMode,
                      onChanged: (v) => widget.settingsController
                          .update(s.copyWith(simulationMode: v)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // التذكير الصوتي في الخلفية («صلِّ على النبي» و«وحّد الله»)
              _SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        strings.isArabic
                            ? 'التذكير الصوتي: صلِّ على النبي ﷺ'
                            : 'Background Voice: Salli Ala Al-Nabi',
                      ),
                      subtitle: Text(
                        strings.isArabic
                            ? 'ينطق بصوت عربي طبيعي «صلِّ على النبي» تلقائياً كل فترة تختارها'
                            : 'Plays a warm Arabic voice saying "Salli Ala Al-Nabi" at your chosen interval',
                      ),
                      value: s.voiceDhikrEnabled,
                      onChanged: (v) async {
                        await widget.settingsController
                            .update(s.copyWith(voiceDhikrEnabled: v));
                        await AdhkarBubbleService.scheduleVoiceDhikr(
                          enabled: v,
                          intervalMinutes: s.voiceDhikrIntervalMinutes,
                        );
                      },
                    ),
                    if (s.voiceDhikrEnabled) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [15, 30, 60, 120].map((min) {
                          final sel = s.voiceDhikrIntervalMinutes == min;
                          final f = (int n) => formatArabicNumber(
                                n,
                                useArabicDigits: strings.isArabic && s.useArabicDigits,
                              );
                          final lbl = min < 60
                              ? (strings.isArabic ? 'كل ${f(min)} د' : 'Every ${min}m')
                              : (strings.isArabic ? 'كل ${f(min ~/ 60)} س' : 'Every ${min ~/ 60}h');
                          return ChoiceChip(
                            label: Text(lbl),
                            selected: sel,
                            showCheckmark: false,
                            selectedColor: AppColors.gold,
                            backgroundColor: AppColors.emeraldSurface,
                            labelStyle: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: sel ? AppColors.emeraldDeep : AppColors.textSecondary,
                            ),
                            onSelected: (_) async {
                              await widget.settingsController.update(
                                s.copyWith(voiceDhikrIntervalMinutes: min),
                              );
                              await AdhkarBubbleService.scheduleVoiceDhikr(
                                enabled: true,
                                intervalMinutes: min,
                              );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.goldSoft,
                            side: const BorderSide(color: AppColors.goldDim),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => AdhkarBubbleService.speakVoiceDhikrNow(),
                          icon: const Icon(Icons.volume_up_rounded, size: 18),
                          label: Text(
                            strings.isArabic
                                ? 'جرّب الصوت الآن (صلِّ على النبي)'
                                : 'Test Voice Now',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // منع المكالمات والإشعارات أثناء الصلاة (أندرويد تلقائي + أتمتة آيفون)
              _SectionCard(
                child: Column(
                  children: [
                    if (DndService.isAndroidSupported) ...[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(strings.autoSilenceTitle),
                        subtitle: Text(strings.autoSilenceSub),
                        value: s.autoDndAndroid,
                        onChanged: (v) async {
                          await widget.settingsController
                              .update(s.copyWith(autoDndAndroid: v));
                          if (v && !_hasDndPermission) {
                            await DndService.openPolicySettings();
                          }
                        },
                      ),
                      const Divider(color: AppColors.emeraldBorder, height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          _hasDndPermission
                              ? Icons.check_circle_outline_rounded
                              : Icons.do_not_disturb_on_outlined,
                          color: _hasDndPermission
                              ? AppColors.gold
                              : AppColors.textSecondary,
                        ),
                        title: Text(
                          _hasDndPermission
                              ? strings.dndPermissionGranted
                              : strings.dndPermissionNeeded,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: _hasDndPermission
                                ? AppColors.goldSoft
                                : AppColors.textPrimary,
                          ),
                        ),
                        onTap: DndService.openPolicySettings,
                      ),
                    ] else ...[
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.airplanemode_active_rounded,
                          color: AppColors.gold,
                        ),
                        title: Text(strings.iosAutoRowTitle),
                        subtitle: Text(strings.iosAutoRowSub),
                        trailing: Icon(
                          strings.isArabic
                              ? Icons.chevron_left_rounded
                              : Icons.chevron_right_rounded,
                          color: AppColors.textSecondary,
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => IosAutomationScreen(
                                languageCode: s.languageCode,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // الخصوصية
              _SectionCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.privacy_tip_outlined,
                    color: AppColors.gold,
                  ),
                  title: Text(strings.privacyRowTitle),
                  subtitle: Text(strings.privacyRowSub),
                  trailing: Icon(
                    strings.isArabic
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PrivacyScreen(
                          languageCode: s.languageCode,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 14),

              // قنوات التواصل والدعم الفني
              _SectionCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.mail_outline_rounded,
                    color: AppColors.gold,
                  ),
                  title: Text(
                    strings.isArabic ? 'تواصل معنا' : 'Contact Us',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: const Text(
                    'support@maroska.com',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.goldSoft,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.copy_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  onTap: () async {
                    await Clipboard.setData(
                      const ClipboardData(text: 'support@maroska.com'),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.emeraldCard,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                        content: Text(
                          strings.isArabic
                              ? 'تم نسخ البريد الإلكتروني: support@maroska.com'
                              : 'Email copied: support@maroska.com',
                          style: const TextStyle(color: AppColors.goldSoft),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.emeraldCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.emeraldBorder),
      ),
      child: child,
    );
  }
}
