import 'package:flutter/material.dart';

// Re-export from core for backward compatibility
class AppColors {
  static const Color primary = Color(0xFFCDFF00);
  static const Color primaryDark = Color(0xFFA8D600);
  static const Color primaryLight = Color(0xFFE5FF66);
  static const Color accent = Color(0xFFFF6B6B);
  static const Color background = Color(0xFF0D0D14);
  static const Color cardBackground = Color(0xFF1E1E38);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0C0);
  static const Color divider = Color(0xFF252545);
  static const Color success = Color(0xFF00E676);
  static const Color error = Color(0xFFFF5252);
  static const Color warning = Color(0xFFFFD600);
}

class AppTextStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static const TextStyle body1 = TextStyle(
    fontSize: 16,
    color: Colors.white,
  );

  static const TextStyle body2 = TextStyle(
    fontSize: 14,
    color: Color(0xFFB0B0C0),
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: Color(0xFFB0B0C0),
  );
}

class SportsList {
  static const List<Map<String, dynamic>> sports = [
    {'name': 'Badminton', 'icon': Icons.sports_tennis, 'color': Color(0xFF00D9FF)},
    {'name': 'Football', 'icon': Icons.sports_soccer, 'color': Color(0xFFCDFF00)},
    {'name': 'Cricket', 'icon': Icons.sports_cricket, 'color': Color(0xFFFF9F43)},
    {'name': 'Tennis', 'icon': Icons.sports_tennis, 'color': Color(0xFFFF6B9D)},
    {'name': 'Basketball', 'icon': Icons.sports_basketball, 'color': Color(0xFFFF6B6B)},
    {'name': 'Swimming', 'icon': Icons.pool, 'color': Color(0xFF4ECDC4)},
    {'name': 'Table Tennis', 'icon': Icons.sports_tennis, 'color': Color(0xFFA855F7)},
    {'name': 'Volleyball', 'icon': Icons.sports_volleyball, 'color': Color(0xFFFBBC04)},
    {'name': 'Hockey', 'icon': Icons.sports_hockey, 'color': Color(0xFF64B5F6)},
    {'name': 'Boxing', 'icon': Icons.sports_mma, 'color': Color(0xFFFF4757)},
  ];
}

class SkillLevels {
  static const List<String> levels = ['Beginner', 'Intermediate', 'Advanced', 'Professional'];
}
