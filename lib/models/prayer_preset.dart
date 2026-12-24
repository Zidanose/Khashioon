import 'package:flutter/material.dart';

/// نوع الصلاة داخل كل وقت (فرض، سنة قبلية، سنة بعدية، وتر، أو نافلة حرة).
enum PrayerKind {
  fard,
  sunnahBefore,
  sunnahAfter,
  witr,
  free,
}

/// خيار محدد يبدأ به المصلي جلسته (مثل: فرض الظهر ٤ ركعات، أو سنة الظهر القبلية ركعتان).
class PrayerOption {
  const PrayerOption({
    required this.prayerId,
    required this.kind,
    required this.targetRakaat,
  });

  final String prayerId;
  final PrayerKind kind;

  /// عدد الركعات المستهدف، أو `null` في الوضع الحر.
  final int? targetRakaat;
}

/// تعريف الصلوات الخمس + النافلة الحرة مع السنن الرواتب لكل صلاة.
class PrayerPreset {
  const PrayerPreset({
    required this.id,
    required this.icon,
    required this.options,
  });

  final String id;
  final IconData icon;
  final List<PrayerOption> options;

  bool get isFreeMode => options.length == 1 && options.first.kind == PrayerKind.free;

  static const List<PrayerPreset> all = [
    PrayerPreset(
      id: 'fajr',
      icon: Icons.wb_twilight_rounded,
      options: [
        PrayerOption(prayerId: 'fajr', kind: PrayerKind.fard, targetRakaat: 2),
        PrayerOption(
          prayerId: 'fajr',
          kind: PrayerKind.sunnahBefore,
          targetRakaat: 2,
        ),
      ],
    ),
    PrayerPreset(
      id: 'dhuhr',
      icon: Icons.wb_sunny_outlined,
      options: [
        PrayerOption(prayerId: 'dhuhr', kind: PrayerKind.fard, targetRakaat: 4),
        PrayerOption(
          prayerId: 'dhuhr',
          kind: PrayerKind.sunnahBefore,
          targetRakaat: 2,
        ),
        PrayerOption(
          prayerId: 'dhuhr',
          kind: PrayerKind.sunnahBefore,
          targetRakaat: 4,
        ),
        PrayerOption(
          prayerId: 'dhuhr',
          kind: PrayerKind.sunnahAfter,
          targetRakaat: 2,
        ),
      ],
    ),
    PrayerPreset(
      id: 'asr',
      icon: Icons.light_mode_outlined,
      options: [
        PrayerOption(prayerId: 'asr', kind: PrayerKind.fard, targetRakaat: 4),
        PrayerOption(
          prayerId: 'asr',
          kind: PrayerKind.sunnahBefore,
          targetRakaat: 2,
        ),
      ],
    ),
    PrayerPreset(
      id: 'maghrib',
      icon: Icons.nights_stay_outlined,
      options: [
        PrayerOption(
          prayerId: 'maghrib',
          kind: PrayerKind.fard,
          targetRakaat: 3,
        ),
        PrayerOption(
          prayerId: 'maghrib',
          kind: PrayerKind.sunnahAfter,
          targetRakaat: 2,
        ),
      ],
    ),
    PrayerPreset(
      id: 'isha',
      icon: Icons.dark_mode_outlined,
      options: [
        PrayerOption(prayerId: 'isha', kind: PrayerKind.fard, targetRakaat: 4),
        PrayerOption(
          prayerId: 'isha',
          kind: PrayerKind.sunnahAfter,
          targetRakaat: 2,
        ),
        PrayerOption(prayerId: 'isha', kind: PrayerKind.witr, targetRakaat: 1),
        PrayerOption(prayerId: 'isha', kind: PrayerKind.witr, targetRakaat: 3),
      ],
    ),
    PrayerPreset(
      id: 'nafl',
      icon: Icons.all_inclusive_rounded,
      options: [
        PrayerOption(prayerId: 'nafl', kind: PrayerKind.free, targetRakaat: null),
      ],
    ),
  ];
}
