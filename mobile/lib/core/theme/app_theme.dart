import 'package:flutter/material.dart';

import 'app_colors.dart';

/// ثيمات التطبيق (فاتح + داكن) بخط Tajawal.
class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Tajawal';

  static ThemeData light() => _build(
        brightness: Brightness.light,
        background: AppColors.bgLight,
        card: AppColors.cardLight,
        text: AppColors.textLight,
        textMuted: AppColors.textMutedLight,
        divider: AppColors.dividerLight,
      );

  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        background: AppColors.bgDark,
        card: AppColors.cardDark,
        text: AppColors.textDark,
        textMuted: AppColors.textMutedDark,
        divider: AppColors.dividerDark,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color card,
    required Color text,
    required Color textMuted,
    required Color divider,
  }) {
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
      primary: isDark ? const Color(0xFF7FBF9B) : AppColors.primary,
      secondary: AppColors.secondary,
      tertiary: AppColors.accent,
      surface: card,
      error: AppColors.danger,
    );

    final TextTheme textTheme = TextTheme(
      displaySmall: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w800, color: text, fontSize: 30),
      headlineLarge: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w800, color: text, fontSize: 24),
      headlineMedium: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, color: text, fontSize: 20),
      headlineSmall: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, color: text, fontSize: 18),
      titleLarge: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, color: text, fontSize: 17),
      titleMedium: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, color: text, fontSize: 15.5),
      titleSmall: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w500, color: text, fontSize: 14),
      bodyLarge: TextStyle(fontFamily: fontFamily, color: text, fontSize: 15.5, height: 1.55),
      bodyMedium: TextStyle(fontFamily: fontFamily, color: text, fontSize: 14, height: 1.5),
      bodySmall: TextStyle(fontFamily: fontFamily, color: textMuted, fontSize: 12.5, height: 1.45),
      labelLarge: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, color: text, fontSize: 14.5),
      labelMedium: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w500, color: textMuted, fontSize: 12.5),
      labelSmall: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w500, color: textMuted, fontSize: 11),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: background,
      dividerColor: divider,
      splashFactory: InkRipple.splashFactory,

      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: text,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 17, color: text),
        iconTheme: IconThemeData(color: text),
      ),

      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: divider, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF232B25) : const Color(0xFFF4F4EF),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        hintStyle: TextStyle(fontFamily: fontFamily, color: textMuted, fontSize: 14),
        labelStyle: TextStyle(fontFamily: fontFamily, color: textMuted, fontSize: 14),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? const Color(0xFF7FBF9B) : AppColors.primary,
          side: BorderSide(color: isDark ? const Color(0xFF7FBF9B) : AppColors.primary, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          textStyle: const TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: isDark ? const Color(0xFF232B25) : const Color(0xFFF4F4EF),
        selectedColor: isDark ? const Color(0xFF33513F) : const Color(0xFFDDEAE2),
        labelStyle: TextStyle(fontFamily: fontFamily, fontSize: 13, color: text),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentTextStyle: const TextStyle(fontFamily: fontFamily, fontSize: 14, color: Colors.white),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 17, color: text),
        contentTextStyle: TextStyle(fontFamily: fontFamily, fontSize: 14, color: text, height: 1.5),
      ),

      dividerTheme: DividerThemeData(color: divider, thickness: 1),
    );
  }
}
