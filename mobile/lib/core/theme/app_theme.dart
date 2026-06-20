import 'package:flutter/material.dart';
import 'app_tokens.dart';

export 'app_tokens.dart';

class AppTheme {
  static const String fontFamily = AppText.family;

  // ── Deprecated aliases (kept so existing screens keep compiling) ──
  @Deprecated('Use AppColors.primary')
  static const Color primaryColor = AppColors.primary;
  @Deprecated('Use AppColors.accentInfo')
  static const Color secondaryColor = AppColors.accentInfo;
  @Deprecated('Use AppColors.bg')
  static const Color backgroundColor = AppColors.bg;
  @Deprecated('Use AppColors.surface1')
  static const Color surfaceColor = AppColors.surface1;
  @Deprecated('Use AppColors.surface2')
  static const Color cardColor = AppColors.surface2;
  @Deprecated('Use AppColors.accentLike')
  static const Color accentColor = AppColors.accentLike;
  @Deprecated('Use AppColors.textPrimary')
  static const Color textPrimary = AppColors.textPrimary;
  @Deprecated('Use AppColors.textSecondary')
  static const Color textSecondary = AppColors.textSecondary;

  static final TextTheme _textTheme = const TextTheme(
    displaySmall: AppText.display,
    titleLarge: AppText.titleL,
    titleMedium: AppText.titleM,
    bodyLarge: AppText.body,
    bodyMedium: AppText.caption,
    labelLarge: AppText.bodyStrong,
    labelSmall: AppText.overline,
  ).apply(fontFamily: AppText.family);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.bg,
      fontFamily: AppText.family,
      splashFactory: InkSparkle.splashFactory,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.accentInfo,
        surface: AppColors.surface1,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
      ),
      textTheme: _textTheme,
      scrollbarTheme: const ScrollbarThemeData(thickness: WidgetStatePropertyAll(0)),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppText.titleL,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface1,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: AppColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface1,
        height: 64,
        elevation: 0,
        indicatorColor: AppColors.primary.withOpacity(0.18),
        labelTextStyle: WidgetStatePropertyAll(
          AppText.overline.copyWith(letterSpacing: 0.2),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.primary : AppColors.textTertiary,
            size: 24,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          textStyle: AppText.bodyStrong,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          textStyle: AppText.bodyStrong,
          side: BorderSide(color: AppColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface2,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        labelStyle: AppText.caption,
        hintStyle: AppText.caption.copyWith(color: AppColors.textTertiary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surface2,
        contentTextStyle: AppText.body,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface2,
        selectedColor: AppColors.primary.withOpacity(0.18),
        labelStyle: AppText.caption.copyWith(color: AppColors.textPrimary),
        side: BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
      ),
      dividerTheme: DividerThemeData(color: AppColors.divider, thickness: 1, space: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.primary),
    );
  }
}
