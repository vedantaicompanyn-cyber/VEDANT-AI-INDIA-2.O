import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg = Color(0xFF070B14);
  static const primary = Color(0xFF00E5FF);
  static const secondary = Color(0xFF8A2BE2);
  static const accent = Color(0xFFFF2E93);
  static const gold = Color(0xFFFFC83D);
  static const text = Color(0xFFE6F1FF);
  static const glass = Color(0x0FFFFFFF);
}

ThemeData darkTheme() {
  final base = ThemeData.dark();
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.text, displayColor: AppColors.text),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF0C1322),
      indicatorColor: AppColors.primary.withOpacity(0.18),
    ),
  );
}
