import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../services/prayer_times_service.dart';
import '../services/settings_service.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({
    super.key,
    required this.settingsController,
    required this.prayerTimesController,
    this.isActive = true,
  });

  final SettingsController settingsController;
  final PrayerTimesController prayerTimesController;
  final bool isActive;

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> with WidgetsBindingObserver {
  StreamSubscription<CompassEvent>? _sub;
  double? _heading;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.isActive) {
      _startCompass();
    }
  }

  @override
  void didUpdateWidget(covariant QiblaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _startCompass();
    } else if (!widget.isActive && oldWidget.isActive) {
      _stopCompass();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (widget.isActive) _startCompass();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _stopCompass();
    }
  }

  void _startCompass() {
    if (_sub != null) return;
    _sub = FlutterCompass.events?.listen((event) {
      if (!mounted || !widget.isActive) return;
      final h = event.heading;
      if (h == null) return;
      final qibla = widget.prayerTimesController.qiblaDirection;
      final diff = _angleDiff(h, qibla).abs();
      final aligned = diff <= 5.0;
      if (aligned && !_wasAligned && widget.settingsController.settings.hapticFeedback) {
        HapticFeedback.mediumImpact();
      }
      _wasAligned = aligned;
      setState(() => _heading = h);
    });
  }

  void _stopCompass() {
    _sub?.cancel();
    _sub = null;
    _wasAligned = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopCompass();
    super.dispose();
  }

  double _angleDiff(double a, double b) {
    var d = (b - a + 540) % 360 - 180;
    if (d < -180) d += 360;
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settingsController.settings;
    final strings = AppStrings(settings.languageCode);
    final isArabic = strings.isArabic;

    return ListenableBuilder(
      listenable: widget.prayerTimesController,
      builder: (context, _) {
        final ptc = widget.prayerTimesController;
        final qiblaDeg = ptc.qiblaDirection;
        final heading = _heading;
        final relativeDeg = heading == null ? 0.0 : _angleDiff(heading, qiblaDeg);
        final isAligned = heading != null && relativeDeg.abs() <= 5.0;
        final qiblaRounded = qiblaDeg.round();

        return Scaffold(
          backgroundColor: AppColors.emeraldDeep,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.tabQibla,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              ptc.cityName(isArabic),
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: strings.detectLocationTooltip,
                        onPressed: ptc.locating
                            ? null
                            : () => ptc.detectGpsLocation(isArabic: isArabic),
                        icon: ptc.locating
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.gold,
                                ),
                              )
                            : const Icon(Icons.my_location_rounded, color: AppColors.gold),
                      ),
                    ],
                  ),
                  const Spacer(),

                  // حالة الاتجاه
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: isAligned ? AppColors.emeraldCard : AppColors.emeraldSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isAligned ? AppColors.goldSoft : AppColors.emeraldBorder,
                        width: isAligned ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      heading == null
                          ? strings.qiblaCalibrating
                          : isAligned
                              ? strings.qiblaAligned
                              : strings.qiblaTurnHint(relativeDeg > 0),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isAligned ? AppColors.goldSoft : AppColors.textSecondary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // قرص البوصلة
                  SizedBox(
                    width: 270,
                    height: 270,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // القرص الدوّار حسب اتجاه الشمال
                        Transform.rotate(
                          angle: heading == null ? 0 : -heading * math.pi / 180,
                          child: CustomPaint(
                            size: const Size(270, 270),
                            painter: _CompassDialPainter(isAligned: isAligned),
                          ),
                        ),
                        // سهم الكعبة المشرفة
                        Transform.rotate(
                          angle: relativeDeg * math.pi / 180,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.navigation_rounded,
                                size: 46,
                                color: isAligned ? AppColors.goldSoft : AppColors.gold,
                              ),
                              const SizedBox(height: 76),
                            ],
                          ),
                        ),
                        // المركز
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.emeraldSurface,
                            border: Border.all(
                              color: isAligned ? AppColors.goldSoft : AppColors.emeraldBorder,
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${formatArabicNumber(qiblaRounded, useArabicDigits: isArabic && settings.useArabicDigits)}°',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),
                  Text(
                    strings.qiblaFlatHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CompassDialPainter extends CustomPainter {
  const _CompassDialPainter({required this.isAligned});

  final bool isAligned;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isAligned ? 2.2 : 1.4
      ..color = isAligned ? AppColors.goldSoft : AppColors.emeraldBorder;
    canvas.drawCircle(center, radius, ringPaint);

    final tickPaint = Paint()
      ..strokeWidth = 1.4
      ..color = AppColors.textMuted;

    for (var i = 0; i < 36; i++) {
      final angle = i * 10 * math.pi / 180;
      final isMajor = i % 9 == 0;
      final inner = radius - (isMajor ? 14 : 7);
      final p1 = Offset(
        center.dx + inner * math.sin(angle),
        center.dy - inner * math.cos(angle),
      );
      final p2 = Offset(
        center.dx + radius * math.sin(angle),
        center.dy - radius * math.cos(angle),
      );
      canvas.drawLine(
        p1,
        p2,
        isMajor ? (tickPaint..color = AppColors.goldDim) : (tickPaint..color = AppColors.emeraldBorder),
      );
    }

    const labels = ['N', 'E', 'S', 'W'];
    for (var i = 0; i < 4; i++) {
      final angle = i * 90 * math.pi / 180;
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            color: i == 0 ? AppColors.goldSoft : AppColors.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final r = radius - 28;
      final pos = Offset(
        center.dx + r * math.sin(angle) - tp.width / 2,
        center.dy - r * math.cos(angle) - tp.height / 2,
      );
      tp.paint(canvas, pos);
    }
  }

  @override
  bool shouldRepaint(covariant _CompassDialPainter oldDelegate) =>
      oldDelegate.isAligned != isAligned;
}
