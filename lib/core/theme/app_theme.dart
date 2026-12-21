import 'package:blood_donor_finder/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Application light and dark [ThemeData] matching `DESIGN.md`.
abstract final class AppTheme {
  static const double cardRadius = 16;
  static const double controlRadius = 12;
  static const double minTouchTarget = 48;

  static ThemeData light({Locale? locale}) => _buildTheme(
        brightness: Brightness.light,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.lightPrimary,
          onPrimary: AppColors.lightOnPrimary,
          primaryContainer: AppColors.lightPrimaryContainer,
          onPrimaryContainer: AppColors.lightOnPrimaryContainer,
          secondary: AppColors.lightSecondary,
          onSecondary: AppColors.lightOnSecondary,
          secondaryContainer: AppColors.lightSecondaryContainer,
          onSecondaryContainer: AppColors.lightOnSecondaryContainer,
          tertiary: AppColors.lightAccent,
          onTertiary: AppColors.lightOnAccent,
          tertiaryContainer: AppColors.lightAccentContainer,
          onTertiaryContainer: AppColors.lightOnAccentContainer,
          error: AppColors.error,
          onError: AppColors.onError,
          errorContainer: AppColors.lightErrorContainer,
          onErrorContainer: AppColors.lightOnErrorContainer,
          surface: AppColors.lightSurface,
          onSurface: AppColors.lightOnSurface,
          surfaceContainerLow: AppColors.lightSurfaceContainerLow,
          surfaceContainer: AppColors.lightSurfaceContainer,
          surfaceContainerHigh: AppColors.lightSurfaceContainerHigh,
          onSurfaceVariant: AppColors.lightMuted,
          outline: AppColors.lightOutline,
          outlineVariant: AppColors.lightOutlineVariant,
        ),
        scaffoldBackgroundColor: AppColors.lightBackground,
        locale: locale,
      );

  static ThemeData dark({Locale? locale}) => _buildTheme(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme(
          brightness: Brightness.dark,
          primary: AppColors.darkPrimary,
          onPrimary: AppColors.darkOnPrimary,
          primaryContainer: AppColors.darkPrimaryContainer,
          onPrimaryContainer: AppColors.darkOnPrimaryContainer,
          secondary: AppColors.darkSecondary,
          onSecondary: AppColors.darkOnSecondary,
          secondaryContainer: AppColors.darkSecondaryContainer,
          onSecondaryContainer: AppColors.darkOnSecondaryContainer,
          tertiary: AppColors.darkAccent,
          onTertiary: AppColors.darkOnAccent,
          tertiaryContainer: AppColors.darkAccentContainer,
          onTertiaryContainer: AppColors.darkOnAccentContainer,
          error: AppColors.error,
          onError: AppColors.onError,
          errorContainer: AppColors.darkErrorContainer,
          onErrorContainer: AppColors.darkOnErrorContainer,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkOnSurface,
          surfaceContainerLow: AppColors.darkSurfaceContainerLow,
          surfaceContainer: AppColors.darkSurfaceContainer,
          surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
          onSurfaceVariant: AppColors.darkMuted,
          outline: AppColors.darkOutline,
          outlineVariant: AppColors.darkOutlineVariant,
        ),
        scaffoldBackgroundColor: AppColors.darkBackground,
        locale: locale,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required Color scaffoldBackgroundColor,
    Locale? locale,
  }) {
    final textTheme = _buildTextTheme(
      colorScheme: colorScheme,
      isNepali: locale?.languageCode == 'ne',
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(controlRadius),
    );
    const minTargetSize = Size(minTouchTarget, minTouchTarget);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      textTheme: textTheme,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackgroundColor,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: minTargetSize,
          shape: controlShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minTargetSize,
          shape: controlShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minTargetSize,
          shape: controlShape,
          side: BorderSide(color: colorScheme.outline),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minTargetSize,
          shape: controlShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minTargetSize),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(minTargetSize),
          shape: WidgetStatePropertyAll(controlShape),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
      ),
    );
  }

  static TextTheme _buildTextTheme({
    required ColorScheme colorScheme,
    required bool isNepali,
  }) {
    final devanagariFamily = GoogleFonts.notoSansDevanagari().fontFamily;
    final fallback =
        devanagariFamily != null ? <String>[devanagariFamily] : null;

    TextStyle headingStyle({
      required double fontSize,
      required FontWeight fontWeight,
      required double height,
      required double letterSpacing,
    }) {
      final base = TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height / fontSize,
        letterSpacing: letterSpacing,
        color: colorScheme.onSurface,
        fontFamilyFallback: fallback,
      );
      return isNepali
          ? GoogleFonts.notoSansDevanagari(textStyle: base)
          : GoogleFonts.poppins(textStyle: base);
    }

    TextStyle bodyStyle({
      required double fontSize,
      required FontWeight fontWeight,
      required double height,
      required double letterSpacing,
      Color? color,
    }) {
      final base = TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height / fontSize,
        letterSpacing: letterSpacing,
        color: color ?? colorScheme.onSurface,
        fontFamilyFallback: fallback,
      );
      return isNepali
          ? GoogleFonts.notoSansDevanagari(textStyle: base)
          : GoogleFonts.inter(textStyle: base);
    }

    return TextTheme(
      displayLarge: headingStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 36,
        letterSpacing: -0.25,
      ),
      headlineLarge: headingStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 32,
        letterSpacing: -0.2,
      ),
      headlineMedium: headingStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 28,
        letterSpacing: -0.1,
      ),
      titleLarge: headingStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 26,
        letterSpacing: 0,
      ),
      titleMedium: bodyStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 24,
        letterSpacing: 0,
      ),
      bodyLarge: bodyStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24,
        letterSpacing: 0,
      ),
      bodyMedium: bodyStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 22,
        letterSpacing: 0,
      ),
      bodySmall: bodyStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 18,
        letterSpacing: 0,
        color: colorScheme.onSurfaceVariant,
      ),
      labelLarge: bodyStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20,
        letterSpacing: 0.1,
      ),
      labelMedium: bodyStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16,
        letterSpacing: 0.2,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}
