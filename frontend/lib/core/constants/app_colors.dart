import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryNavy = Color(0xFF1C2F8A);
  static const Color primaryGreen = primaryNavy;
  static const Color royalViolet = Color(0xFF2B86F6);
  static const Color cyanAccent = Color(0xFF3AB5FF);
  static const Color accentGold = Color(0xFFFFC857);
  static const Color highlightTeal = cyanAccent;
  static const Color skyBlue = Color(0xFF169DEB);
  static const Color travelBlue = Color(0xFF28A9F5);
  static const Color premiumPurple = royalViolet;
  static const Color parcelOrange = accentGold;
  static const Color background = Color(0xFFF4F8FF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF17192F);
  static const Color textSecondary = Color(0xFF5B607E);
  static const Color success = Color(0xFF6FCF97);
  static const Color warning = Color(0xFFFFC857);
  static const Color border = Color(0xFFD9DDF4);

  static const Color primaryRed = primaryGreen;

  static const Gradient heroGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryNavy, skyBlue],
  );

  static const Gradient brandGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryNavy, skyBlue],
  );

  static const Gradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
  );

  static const Gradient offerGoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD6A419), Color(0xFFF4D35E)],
  );
}
