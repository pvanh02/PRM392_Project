import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final baseTheme = ThemeData.light();
    
    return baseTheme.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.light(
        primary: AppColors.primary,
        primaryContainer: AppColors.primaryContainer,
        secondary: AppColors.secondary,
        secondaryContainer: AppColors.secondaryContainer,
        tertiary: AppColors.tertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        surface: AppColors.surface,
        error: AppColors.error,
        onPrimary: AppColors.onPrimary,
        onSecondary: AppColors.onSecondary,
        onSurface: AppColors.onSurface,
        onBackground: AppColors.onBackground,
        errorContainer: AppColors.errorContainer,
        onError: AppColors.onError,
        onErrorContainer: AppColors.onErrorContainer,
      ),
      textTheme: GoogleFonts.outfitTextTheme(baseTheme.textTheme).copyWith(
        // displayLarge
        displayLarge: GoogleFonts.outfit(
          fontSize: 48,
          height: 56 / 48,
          letterSpacing: -0.02 * 48,
          fontWeight: FontWeight.bold,
          color: AppColors.onSurface,
        ),
        // headlineLarge
        headlineLarge: GoogleFonts.outfit(
          fontSize: 32,
          height: 40 / 32,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        // headlineMedium (used for headline-lg-mobile)
        headlineMedium: GoogleFonts.outfit(
          fontSize: 28,
          height: 36 / 28,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        // titleLarge (used for title-md)
        titleLarge: GoogleFonts.outfit(
          fontSize: 20,
          height: 28 / 20,
          fontWeight: FontWeight.w500,
          color: AppColors.onSurface,
        ),
        // bodyLarge (used for body-lg)
        bodyLarge: GoogleFonts.outfit(
          fontSize: 18,
          height: 28 / 18,
          fontWeight: FontWeight.normal,
          color: AppColors.onSurface,
        ),
        // bodyMedium (used for body-md)
        bodyMedium: GoogleFonts.outfit(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.normal,
          color: AppColors.onSurface,
        ),
        // labelLarge (used for label-md)
        labelLarge: GoogleFonts.outfit(
          fontSize: 14,
          height: 20 / 14,
          letterSpacing: 0.05 * 14,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paperWhite.withOpacity(0.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
