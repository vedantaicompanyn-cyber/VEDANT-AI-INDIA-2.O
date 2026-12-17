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

TextStyle orbitron(
        {double size = 18,
        Color color = AppColors.text,
        double spacing = 3}) =>
    GoogleFonts.orbitron(
      fontSize: size,
      fontWeight: FontWeight.w700,
      letterSpacing: spacing,
      color: color,
    );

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
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: orbitron(size: 15),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF0C1322),
      indicatorColor: AppColors.primary.withOpacity(0.18),
    ),
  );
}
