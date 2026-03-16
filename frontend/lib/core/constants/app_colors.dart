import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryNavy = Color(0xFF0B1B5C);
  static const Color primaryGreen = primaryNavy;
  static const Color royalViolet = Color(0xFF4A6CF7);
  static const Color cyanAccent = Color(0xFF38BDF8);
  static const Color accentGold = Color(0xFFE8A523);
  static const Color highlightTeal = Color(0xFF06B6D4);
  static const Color skyBlue = Color(0xFF2196F3);
  static const Color travelBlue = Color(0xFF3B82F6);
  static const Color premiumPurple = Color(0xFF6366F1);
  static const Color parcelOrange = Color(0xFFD97706);
  static const Color background = Color(0xFFF0F4FF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color border = Color(0xFFE2E8F0);

  static const Color primaryRed = primaryGreen;

  static const Gradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B1B5C), Color(0xFF1E40AF), Color(0xFF3B82F6)],
  );

  static const Gradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B1B5C), Color(0xFF1E40AF)],
  );

  static const Gradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B1B5C), Color(0xFF1E3A8A), Color(0xFF1D4ED8)],
  );

  static const Gradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE8A523), Color(0xFFF59E0B), Color(0xFFFBBF24)],
  );

  static const Gradient offerGoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFB45309), Color(0xFFE8A523)],
  );
}
