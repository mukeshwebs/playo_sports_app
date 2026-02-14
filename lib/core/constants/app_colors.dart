import 'package:flutter/material.dart';

/// Application color constants - Modern dark theme with vibrant accents
class AppColors {
  AppColors._();

  // Primary Colors - Vibrant Cyan/Electric Blue (great contrast on dark)
  static const Color primary = Color(0xFF00D4FF);
  static const Color primaryDark = Color(0xFF00A8CC);
  static const Color primaryLight = Color(0xFF5CE1FF);
  static const Color onPrimary = Color(0xFF0D0D14);

  // Secondary Colors - Vibrant Purple
  static const Color secondary = Color(0xFFA855F7);
  static const Color secondaryDark = Color(0xFF8B3FD9);
  static const Color secondaryLight = Color(0xFFC084FC);
  static const Color onSecondary = Colors.white;

  // Accent Colors
  static const Color accent = Color(0xFFFF6B6B);
  static const Color accentLight = Color(0xFFFF8E8E);
  static const Color accentOrange = Color(0xFFFF9F43);
  static const Color accentCyan = Color(0xFF00D9FF);
  static const Color accentGreen = Color(0xFF10B981);

  // Dark Background Colors
  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF12121A);
  static const Color scaffoldBackground = Color(0xFF0A0A0F);
  static const Color cardBackground = Color(0xFF1A1A25);
  static const Color cardBackgroundLight = Color(0xFF222230);

  // Text Colors - Light text for dark theme
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textHint = Color(0xFF6B7280);
  static const Color textDisabled = Color(0xFF4B5563);
  static const Color textOnPrimary = Color(0xFF0A0A0F);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF1A3D2E);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFF3D1A1A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFF3D3A1A);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFF1A2A3D);

  // Border & Divider Colors
  static const Color border = Color(0xFF2A2A3A);
  static const Color divider = Color(0xFF222230);

  // Overlay Colors
  static const Color overlay = Color(0xCC000000);
  static const Color shimmerBase = Color(0xFF222230);
  static const Color shimmerHighlight = Color(0xFF2A2A3A);

  // Glass effect
  static const Color glassBackground = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Sport Colors - Vibrant neon colors
  static const Color badminton = Color(0xFF00D9FF);
  static const Color football = Color(0xFF10B981);
  static const Color cricket = Color(0xFFFF9F43);
  static const Color tennis = Color(0xFFFF6B9D);
  static const Color basketball = Color(0xFFFF6B6B);
  static const Color swimming = Color(0xFF06B6D4);
  static const Color tableTennis = Color(0xFFA855F7);
  static const Color volleyball = Color(0xFFFBBC04);
  static const Color hockey = Color(0xFF3B82F6);
  static const Color boxing = Color(0xFFEF4444);

  // Skill Level Colors
  static const Color beginner = Color(0xFF10B981);
  static const Color intermediate = Color(0xFFF59E0B);
  static const Color advanced = Color(0xFFA855F7);
  static const Color professional = Color(0xFFEF4444);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00D4FF), Color(0xFF00A8CC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFFFF6B6B), Color(0xFFFF9F43)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFFA855F7), Color(0xFF6366F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1A1A25), Color(0xFF0A0A0F)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFFA855F7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF222230), Color(0xFF1A1A25)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Get color for sport
  static Color getSportColor(String sport) {
    switch (sport.toLowerCase()) {
      case 'badminton':
        return badminton;
      case 'football':
        return football;
      case 'cricket':
        return cricket;
      case 'tennis':
        return tennis;
      case 'basketball':
        return basketball;
      case 'swimming':
        return swimming;
      case 'table tennis':
        return tableTennis;
      case 'volleyball':
        return volleyball;
      case 'hockey':
        return hockey;
      case 'boxing':
        return boxing;
      default:
        return primary;
    }
  }

  /// Get color for skill level
  static Color getSkillLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'beginner':
        return beginner;
      case 'intermediate':
        return intermediate;
      case 'advanced':
        return advanced;
      case 'professional':
        return professional;
      default:
        return textSecondary;
    }
  }
}
