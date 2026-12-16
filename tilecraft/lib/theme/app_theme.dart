import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color slate = Color(0xFF0B1524);
  static const Color slateSurface = Color(0xFF142136);
  static const Color slateCardInner = Color(0xFF1A2940);

  static const Color citrus = Color(0xFFA3F145);
  static const Color citrusDark = Color(0xFF224207);
  static const Color citrusBadgeText = Color(0xFF284D09);

  static const Color white = Color(0xFFFFFFFF);
  static const Color mist = Color(0xFFECF1F5);
  static const Color scaffold = Color(0xFFF6F8FA);
  static const Color border = Color(0xFFE6ECF1);

  static const Color textPrimary = Color(0xFF0E1726);
  static const Color textSecondary = Color(0xFF647285);
  static const Color textMuted = Color(0xFF8C99AA);

  static const Color switchActive = Color(0xFF65A30D);
  static const Color dangerBg = Color(0xFFFEE2DD);
  static const Color dangerText = Color(0xFFB42318);
}

enum TileThemeVariant {
  slate,
  citrus,
  white,
  mist,
}

extension TileThemeVariantX on TileThemeVariant {
  String get label => switch (this) {
        TileThemeVariant.slate => 'Slate',
        TileThemeVariant.citrus => 'Citrus',
        TileThemeVariant.white => 'White',
        TileThemeVariant.mist => 'Mist',
      };

  Color get background => switch (this) {
        TileThemeVariant.slate => AppColors.slate,
        TileThemeVariant.citrus => AppColors.citrus,
        TileThemeVariant.white => AppColors.white,
        TileThemeVariant.mist => AppColors.mist,
      };

  Color get foreground => switch (this) {
        TileThemeVariant.slate => Colors.white,
        TileThemeVariant.citrus => const Color(0xFF162B04),
        TileThemeVariant.white => AppColors.textPrimary,
        TileThemeVariant.mist => AppColors.textPrimary,
      };

  Color get secondaryForeground => switch (this) {
        TileThemeVariant.slate => const Color(0xFF93A4BA),
        TileThemeVariant.citrus => const Color(0xFF33590E),
        TileThemeVariant.white => AppColors.textSecondary,
        TileThemeVariant.mist => AppColors.textSecondary,
      };

  Color get accent => switch (this) {
        TileThemeVariant.slate => AppColors.citrus,
        TileThemeVariant.citrus => const Color(0xFF1E3E05),
        TileThemeVariant.white => AppColors.switchActive,
        TileThemeVariant.mist => AppColors.slate,
      };

  Color get surfaceInner => switch (this) {
        TileThemeVariant.slate => AppColors.slateCardInner,
        TileThemeVariant.citrus => const Color(0xFF93DF37),
        TileThemeVariant.white => const Color(0xFFF3F6F9),
        TileThemeVariant.mist => const Color(0xFFE0E7EE),
      };

  Color get borderColor => switch (this) {
        TileThemeVariant.slate => const Color(0xFF192840),
        TileThemeVariant.citrus => const Color(0xFF94E039),
        TileThemeVariant.white => AppColors.border,
        TileThemeVariant.mist => const Color(0xFFDCE4EC),
      };

  bool get isDark => this == TileThemeVariant.slate;
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.scaffold,
      colorScheme: const ColorScheme.light(
        primary: AppColors.slate,
        secondary: AppColors.citrus,
        surface: AppColors.white,
        onPrimary: Colors.white,
        onSecondary: AppColors.slate,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      dividerColor: AppColors.border,
    );
  }

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    );

    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFF070E18),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.citrus,
        secondary: AppColors.citrus,
        surface: AppColors.slate,
        onPrimary: AppColors.slate,
        onSecondary: AppColors.slate,
        onSurface: Colors.white,
      ),
      textTheme: textTheme,
      dividerColor: const Color(0xFF1C2B42),
    );
  }

  static TextStyle mono({
    double size = 24,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.textPrimary,
    double? letterSpacing,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }
}
