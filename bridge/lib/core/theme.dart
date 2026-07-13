import 'package:flutter/material.dart';

// The palette from the Fineed reference, re-skinned for Bridge.
// One loud accent (lime), black ink on white, one gradient reserved for the
// profile hero banner only.
class AppColors {
  static const accent = Color(0xFFC6FF3D); // lime / chartreuse
  static const ink = Color(0xFF0E0E0E);
  static const bg = Color(0xFFFFFFFF);
  static const field = Color(0xFFF4F5F7); // input / chip fill
  static const muted = Color(0xFF6B7280);
  static const line = Color(0xFFE6E8EB);
  static const heroA = Color(0xFF8B5CF6); // purple
  static const heroB = Color(0xFFEC4899); // pink
  static const gradient = LinearGradient(
    colors: [heroA, heroB],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.ink,
      secondary: AppColors.accent,
      surface: AppColors.bg,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
  );
}
