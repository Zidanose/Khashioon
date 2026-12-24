import 'package:flutter/material.dart';

/// مصفوفة ألوان تحوّل الخطوط المضيئة إلى فضي بلاتيني ساطع وتجعل الخلفية السوداء (0,0,0)
/// شفافة تماماً (Alpha = 0) حتى يظهر التوهّج الفضي خلف الأيقونة بدون أي مربع رمادي.
const ColorFilter _brightPlatinumFilter = ColorFilter.matrix(<double>[
  0.42, 0.78, 0.22, 0, 0,
  0.42, 0.78, 0.24, 0, 0,
  0.44, 0.80, 0.28, 0, 0,
  0.75, 1.25, 0.40, 0, 0,
]);

/// توهّج فضي دائري ناعم خلف الأيقونة ليمنحها إضاءة فخمة بدون حواف مربعة.
class _LuminousBackdrop extends StatelessWidget {
  const _LuminousBackdrop({
    required this.width,
    required this.height,
    required this.intensity,
    required this.child,
  });

  final double width;
  final double height;
  final double intensity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            const Color(0xFFDCE3EA).withValues(alpha: intensity),
            const Color(0xFFDCE3EA).withValues(alpha: intensity * 0.35),
            Colors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
      child: child,
    );
  }
}

/// أيقونة «السجدة» الفنية الفضية الكبيرة بخلفية منورة ناعمة.
class SujoodPostureIcon extends StatelessWidget {
  const SujoodPostureIcon({
    super.key,
    required this.size,
    required this.color,
    this.filled = false,
  });

  final double size;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final w = size * 1.65;
    final h = size * 1.15;
    return _LuminousBackdrop(
      width: w,
      height: h,
      intensity: filled ? 0.26 : 0.09,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 240),
        opacity: filled ? 1.0 : 0.42,
        child: ColorFiltered(
          colorFilter: _brightPlatinumFilter,
          child: Image.asset(
            'assets/images/icon_sujood.jpg',
            width: w,
            height: h,
            fit: BoxFit.contain,
            color: Colors.white,
            colorBlendMode: BlendMode.modulate,
          ),
        ),
      ),
    );
  }
}

/// أيقونة «القيام / الركعة» الكبيرة المضيئة بجانب رقم الركعة.
class RakahPostureIcon extends StatelessWidget {
  const RakahPostureIcon({
    super.key,
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final w = size * 0.92;
    final h = size;
    return _LuminousBackdrop(
      width: w,
      height: h,
      intensity: 0.24,
      child: ColorFiltered(
        colorFilter: _brightPlatinumFilter,
        child: Image.asset(
          'assets/images/icon_qiyam.jpg',
          width: w,
          height: h,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// أيقونة «التشهد الأخير» الكبيرة المضيئة.
class TashahhudPostureIcon extends StatelessWidget {
  const TashahhudPostureIcon({
    super.key,
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final w = size * 1.05;
    final h = size;
    return _LuminousBackdrop(
      width: w,
      height: h,
      intensity: 0.28,
      child: ColorFiltered(
        colorFilter: _brightPlatinumFilter,
        child: Image.asset(
          'assets/images/icon_tashahhud.jpg',
          width: w,
          height: h,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
