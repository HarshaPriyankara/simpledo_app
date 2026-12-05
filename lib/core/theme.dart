import 'package:flutter/material.dart';

/// All colours used by the app live here (taken from the Figma design).
class AppColors {
  AppColors._();

  static const accent = Color(0xFF7B6BE0);
  static const bannerStart = Color(0xFF8E7CF0);
  static const bannerEnd = Color(0xFF5A48B0);
  static const statCard = Color(0xFFB4A8FB);
  static const lavender = Color(0xFFD9D0FF);

  static const white = Colors.white;
  static const peach = Color(0xFFFFCB9A);
  static const cyan = Color(0xFF8EE4E8);
  static const pink = Color(0xFFF5B0FA);

  /// Pastel colours used for project cards and notes (cycled on creation).
   static const cardPalette = <Color>[
    Colors.white,
    Color(0xFFFFCB9A), // peach
    Color(0xFF8EE4E8), // cyan
    Color(0xFFF5B0FA), // pink
    Color(0xFFC9BBFF), // lavender
    Color(0xFFB5F0C8), // mint
    Color(0xFFFFF0A3), // yellow
    Color(0xFFFFADA8), // coral
    Color(0xFFA9CCFF), // sky blue
    Color(0xFFD8F28F), // lime
  ];
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.accent),
        scaffoldBackgroundColor: const Color(0xFFF3F2F8),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF131417),
      );
}

/// Small helpers so widgets don't repeat `isDark ? a : b` everywhere.
extension ThemeContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get panelColor => isDark ? const Color(0xFF1B1C20) : Colors.white;
  Color get borderColor =>
      isDark ? const Color(0xFF2C2D33) : const Color(0xFFE2E0EA);
  Color get mutedColor => isDark ? Colors.grey.shade500 : Colors.grey.shade600;
  Color get textColor => isDark ? Colors.white : Colors.black87;
}
