import 'package:flutter/material.dart';

/// الهوية البصرية لتطبيق «خَاشِعُونَ — Khashi'oon»
/// مستلهمة من الشعار: أسود أوبسيديان مطفي مع فضي بلاتيني مصقول، وأسود خالص لشاشة الصلاة.
class AppColors {
  AppColors._();

  // نحافظ على نفس أسماء الثوابت للتوافق السلس مع جميع الشاشات، مع ألوان الأسود والفضي البلاتيني
  static const Color emeraldDeep = Color(0xFF0C0D0E);     // Obsidian Matte Background
  static const Color emeraldSurface = Color(0xFF141618);  // Charcoal Surface
  static const Color emeraldCard = Color(0xFF1B1E21);     // Elevated Slate Card
  static const Color emeraldBorder = Color(0xFF2C3136);   // Brushed Gunmetal Border

  static const Color gold = Color(0xFFD6DADF);            // Brushed Platinum Silver
  static const Color goldSoft = Color(0xFFEEF1F4);        // Bright Silver Highlight
  static const Color goldDim = Color(0xFF8C939B);         // Muted Titanium Silver

  static const Color trueBlack = Color(0xFF000000);       // OLED True Black
  static const Color textPrimary = Color(0xFFF3F5F7);
  static const Color textSecondary = Color(0xFF9EA5AD);
  static const Color textMuted = Color(0xFF636A72);

  // ألوان شاشة الصلاة الهادئة (للحفاظ على الخشوع وراحة العين)
  static const Color prayerNumberBright = Color(0xFFEDF0F3);
  static const Color prayerNumberDim = Color(0xFF9CA3AB);
  static const Color sujoodActive = Color(0xFFD6DADF);
  static const Color sujoodInactive = Color(0xFF282C30);
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.emeraldDeep,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        onPrimary: AppColors.emeraldDeep,
        secondary: AppColors.goldSoft,
        surface: AppColors.emeraldSurface,
        onSurface: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.textPrimary,
      ),
      cardTheme: CardThemeData(
        color: AppColors.emeraldCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.emeraldBorder, width: 1),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.emeraldDeep;
          }
          return AppColors.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.gold;
          }
          return AppColors.emeraldBorder;
        }),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.gold,
        inactiveTrackColor: AppColors.emeraldBorder,
        thumbColor: AppColors.goldSoft,
        overlayColor: Color(0x29D6DADF),
      ),
    );
  }
}

/// تحويل الأرقام إلى أرقام عربية هندية عند تفعيل الخيار في الإعدادات.
String formatArabicNumber(int number, {required bool useArabicDigits}) {
  final raw = number.toString();
  if (!useArabicDigits) return raw;
  const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  var result = raw;
  for (var i = 0; i < western.length; i++) {
    result = result.replaceAll(western[i], eastern[i]);
  }
  return result;
}
