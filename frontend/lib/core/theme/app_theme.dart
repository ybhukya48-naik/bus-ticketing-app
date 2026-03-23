import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

ThemeData buildAppTheme() {
  final baseTextTheme = GoogleFonts.manropeTextTheme();
  final textTheme = baseTextTheme.copyWith(
    displayLarge: GoogleFonts.spaceGrotesk(
    fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.3),
    displayMedium: GoogleFonts.spaceGrotesk(
    fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.25),
    displaySmall: GoogleFonts.spaceGrotesk(
    fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: -0.2),
    headlineLarge: GoogleFonts.spaceGrotesk(
    fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: -0.2),
    headlineMedium: GoogleFonts.spaceGrotesk(
    fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.15),
    headlineSmall: GoogleFonts.spaceGrotesk(
    fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -0.1),
    titleLarge: GoogleFonts.spaceGrotesk(
    fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -0.1),
    titleMedium: GoogleFonts.manrope(
    fontSize: 13, fontWeight: FontWeight.w600),
    titleSmall: GoogleFonts.manrope(
    fontSize: 11, fontWeight: FontWeight.w600),
    bodyLarge: GoogleFonts.manrope(
    fontSize: 13, fontWeight: FontWeight.w400, height: 1.4),
    bodyMedium: GoogleFonts.manrope(
    fontSize: 12, fontWeight: FontWeight.w400, height: 1.4),
    bodySmall: GoogleFonts.manrope(
    fontSize: 10.5, fontWeight: FontWeight.w400, height: 1.35),
    labelLarge: GoogleFonts.manrope(
    fontSize: 12, fontWeight: FontWeight.w600),
    labelMedium: GoogleFonts.manrope(
    fontSize: 10.5, fontWeight: FontWeight.w500),
    labelSmall: GoogleFonts.manrope(
    fontSize: 9.5, fontWeight: FontWeight.w500),
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryNavy,
      primary: AppColors.primaryNavy,
      secondary: AppColors.skyBlue,
      tertiary: AppColors.premiumPurple,
      error: AppColors.error,
      primaryContainer: const Color(0x1AE8AD36),
      surface: AppColors.cardBackground,
      onSurface: AppColors.textPrimary,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.textPrimary,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.cardBackground,
      elevation: 1.2,
      shadowColor: const Color(0x1A0F172A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 0.5),
      ),
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardBackground,
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accentGold, width: 1.4),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        elevation: 0.8,
        minimumSize: const Size(0, 40),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryNavy,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 38),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFFF1F5FA),
      selectedColor: const Color(0xFFE5EEF9),
      disabledColor: const Color(0xFFE7EBF1),
      labelStyle: textTheme.bodySmall?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.border, width: 0.5),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xF7FFFFFF),
      indicatorColor: AppColors.accentGold.withAlpha(40),
      height: 62,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primaryNavy);
        }
        return textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w500, color: const Color(0xFF94A3B8));
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: AppColors.primaryNavy);
        }
        return const IconThemeData(color: Color(0xFF94A3B8));
      }),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.primaryNavy,
      unselectedLabelColor: AppColors.textSecondary,
      indicatorColor: AppColors.accentGold,
      indicatorSize: TabBarIndicatorSize.label,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primaryNavy,
      foregroundColor: Colors.white,
      elevation: 2,
    ),
    dividerColor: AppColors.border,
  );
}
