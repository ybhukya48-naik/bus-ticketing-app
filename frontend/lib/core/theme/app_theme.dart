import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

ThemeData buildAppTheme() {
  final baseTextTheme = GoogleFonts.manropeTextTheme();
  final textTheme = baseTextTheme.copyWith(
    displayLarge: GoogleFonts.spaceGrotesk(
        fontSize: 28, fontWeight: FontWeight.w700),
    displayMedium: GoogleFonts.spaceGrotesk(
        fontSize: 24, fontWeight: FontWeight.w700),
    displaySmall: GoogleFonts.spaceGrotesk(
        fontSize: 21, fontWeight: FontWeight.w700),
    headlineLarge: GoogleFonts.spaceGrotesk(
        fontSize: 24, fontWeight: FontWeight.w700),
    headlineMedium: GoogleFonts.spaceGrotesk(
        fontSize: 20, fontWeight: FontWeight.w700),
    headlineSmall: GoogleFonts.spaceGrotesk(
        fontSize: 18, fontWeight: FontWeight.w700),
    titleLarge: GoogleFonts.spaceGrotesk(
        fontSize: 17, fontWeight: FontWeight.w700),
    titleMedium: GoogleFonts.manrope(
        fontSize: 14, fontWeight: FontWeight.w600),
    titleSmall: GoogleFonts.manrope(
        fontSize: 12, fontWeight: FontWeight.w600),
    bodyLarge: GoogleFonts.manrope(
        fontSize: 14, fontWeight: FontWeight.w400),
    bodyMedium: GoogleFonts.manrope(
        fontSize: 13, fontWeight: FontWeight.w400),
    bodySmall: GoogleFonts.manrope(
        fontSize: 11, fontWeight: FontWeight.w400),
    labelLarge: GoogleFonts.manrope(
        fontSize: 13, fontWeight: FontWeight.w600),
    labelMedium: GoogleFonts.manrope(
        fontSize: 11, fontWeight: FontWeight.w500),
    labelSmall: GoogleFonts.manrope(
        fontSize: 10, fontWeight: FontWeight.w500),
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
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.textPrimary,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.cardBackground,
      elevation: 0.5,
      shadowColor: const Color(0x0D000000),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border, width: 0.5),
      ),
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardBackground,
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accentGold, width: 1.4),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryNavy,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 16),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        elevation: 0,
        minimumSize: const Size(0, 42),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryNavy,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        minimumSize: const Size(0, 40),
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
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border, width: 0.5),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.cardBackground,
      indicatorColor: AppColors.accentGold.withAlpha(40),
      height: 64,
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
    dividerColor: AppColors.border,
  );
}
