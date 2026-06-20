import 'package:flutter/material.dart';

/// Design tokens for SkillTok.
///
/// One cohesive near-black neutral ramp (bg → surface1 → surface2) so elevation
/// reads as lightness, plus a single violet primary. Color is reserved for
/// meaning (primary action, like, reason, success/warning/error).
class AppColors {
  // Neutral ramp
  static const Color bg = Color(0xFF0B0B0F);
  static const Color surface1 = Color(0xFF15151C);
  static const Color surface2 = Color(0xFF1E1E27);
  static Color get surfaceGlass => Colors.white.withOpacity(0.08);

  // Brand / meaning
  static const Color primary = Color(0xFF7C7BFF);
  static const Color primaryPressed = Color(0xFF6A69E6);
  static const Color accentLike = Color(0xFFFF4D6D);
  static const Color accentInfo = Color(0xFF34D2C4);
  static const Color success = Color(0xFF39D98A);
  static const Color warning = Color(0xFFF2C14E);
  static const Color error = Color(0xFFFF5C5C);

  // Text ramp
  static const Color textPrimary = Color(0xFFF4F4F6);
  static const Color textSecondary = Color(0xFFA8A8B3);
  static const Color textTertiary = Color(0xFF6E6E78);

  // Lines
  static Color get border => Colors.white.withOpacity(0.08);
  static Color get divider => Colors.white.withOpacity(0.06);

  // Reel scrims
  static const List<Color> scrimTop = [Color(0x8C000000), Color(0x00000000)];
  static const List<Color> scrimBottom = [Color(0x00000000), Color(0xCC000000)];

  // A subtle brand gradient for thumbnails/empty fallbacks.
  static const List<Color> brandGradient = [Color(0xFF7C7BFF), Color(0xFF34D2C4)];
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 999;
}

/// Inter is available in 400 / 600 / 700 only — the scale never uses other weights.
class AppText {
  static const String family = 'Inter';

  static const TextStyle display = TextStyle(
      fontSize: 26, height: 1.23, fontWeight: FontWeight.w700, color: AppColors.textPrimary);
  static const TextStyle titleL = TextStyle(
      fontSize: 20, height: 1.3, fontWeight: FontWeight.w700, color: AppColors.textPrimary);
  static const TextStyle titleM = TextStyle(
      fontSize: 17, height: 1.29, fontWeight: FontWeight.w600, color: AppColors.textPrimary);
  static const TextStyle body = TextStyle(
      fontSize: 15, height: 1.4, fontWeight: FontWeight.w400, color: AppColors.textPrimary);
  static const TextStyle bodyStrong = TextStyle(
      fontSize: 15, height: 1.4, fontWeight: FontWeight.w600, color: AppColors.textPrimary);
  static const TextStyle caption = TextStyle(
      fontSize: 13, height: 1.31, fontWeight: FontWeight.w400, color: AppColors.textSecondary);
  static const TextStyle overline = TextStyle(
      fontSize: 11,
      height: 1.27,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
      color: AppColors.textSecondary);
}
