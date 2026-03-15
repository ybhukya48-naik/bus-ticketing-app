import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

ThemeData buildAppTheme() {
  final baseTextTheme = GoogleFonts.manropeTextTheme();
  final textTheme = baseTextTheme.copyWith(
    displayLarge: GoogleFonts.spaceGrotesk(
        textStyle: baseTextTheme.displayLarge, fontWeight: FontWeight.w700),
    displayMedium: GoogleFonts.spaceGrotesk(
        textStyle: baseTextTheme.displayMedium, fontWeight: FontWeight.w700),
    displaySmall: GoogleFonts.spaceGrotesk(
        textStyle: baseTextTheme.displaySmall, fontWeight: FontWeight.w700),
    headlineLarge: GoogleFonts.spaceGrotesk(
        textStyle: baseTextTheme.headlineLarge, fontWeight: FontWeight.w700),
    headlineMedium: GoogleFonts.spaceGrotesk(
        textStyle: baseTextTheme.headlineMedium, fontWeight: FontWeight.w700),
    headlineSmall: GoogleFonts.spaceGrotesk(
        textStyle: baseTextTheme.headlineSmall, fontWeight: FontWeight.w700),
    titleLarge: GoogleFonts.spaceGrotesk(
        textStyle: baseTextTheme.titleLarge, fontWeight: FontWeight.w700),
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryNavy,
      primary: AppColors.primaryNavy,
      secondary: AppColors.skyBlue,
      tertiary: AppColors.cyanAccent,
      primaryContainer: const Color(0x26FFC857),
      surface: AppColors.cardBackground,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.textPrimary,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.cardBackground,
      elevation: 1,
      shadowColor: const Color(0x16000000),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardBackground,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.accentGold, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryNavy,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFFF1F5FA),
      selectedColor: const Color(0xFFE5EEF9),
      disabledColor: const Color(0xFFE7EBF1),
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.cardBackground,
      indicatorColor: const Color(0x26FFC857),
      labelTextStyle: WidgetStateProperty.all(
        textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: AppColors.primaryNavy);
        }
        return const IconThemeData(color: Color(0xFF9AA0A6));
      }),
    ),
    dividerColor: AppColors.border,
  );
}
