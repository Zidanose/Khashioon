import 'package:flutter/material.dart';

/// مصفوفة ألوان تحوّل الخطوط المضيئة إلى فضي بلاتيني مصقول متطابق مع شعار «خَاشِعُونَ».
const ColorFilter _platinumSilverFilter = ColorFilter.matrix(<double>[
  0.32, 0.58, 0.14, 0, 14,
  0.32, 0.58, 0.16, 0, 16,
  0.34, 0.60, 0.20, 0, 22,
  0.00, 0.00, 0.00, 1, 0,
]);

/// أيقونة «السجدة» الفنية الفضية الفاخرة المتناسقة مع شعار «خَاشِعُونَ».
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
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 240),
      opacity: filled ? 1.0 : 0.22,
      child: ColorFiltered(
        colorFilter: _platinumSilverFilter,
        child: Image.asset(
          'assets/images/icon_sujood.jpg',
          width: size * 1.65,
          height: size * 1.15,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// أيقونة «القيام / الركعة» الفنية الفضية الفاخرة.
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
    return ColorFiltered(
      colorFilter: _platinumSilverFilter,
      child: Image.asset(
        'assets/images/icon_qiyam.jpg',
        width: size * 1.15,
        height: size * 1.25,
        fit: BoxFit.contain,
      ),
    );
  }
}

/// أيقونة «التشهد الأخير» الفنية الفضية الفاخرة.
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
    return ColorFiltered(
      colorFilter: _platinumSilverFilter,
      child: Image.asset(
        'assets/images/icon_tashahhud.jpg',
        width: size * 1.25,
        height: size * 1.25,
        fit: BoxFit.contain,
      ),
    );
  }
}
