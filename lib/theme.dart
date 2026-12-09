import 'package:flutter/material.dart';

/// Couleurs du style 1 « Monde illustré ».
class AppColors {
  static const sky = Color(0xFFBFE6FF);
  static const ink = Color(0xFF1F2A44);
  static const inkSoft = Color(0xFF4A5568);
  static const orange = Color(0xFFFF8A3D);
  static const yellow = Color(0xFFFFC93C);
  static const green = Color(0xFF3FB950);
  static const purple = Color(0xFFB9AEFF);
  static const cream = Color(0xFFFFE2C7);
  static const hillLight = Color(0xFFA8DE96);
  static const hillDark = Color(0xFF86CC74);
  static const road = Color(0xFFF6E3B4);
  static const locked = Color(0xFFE6EDF3);
  static const lockedText = Color(0xFF5B6B7F);
  static const parentBg = Color(0xFFEEF6FC);
  static const tipBg = Color(0xFFFFF4E5);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.orange,
      primary: AppColors.ink,
    ),
    scaffoldBackgroundColor: AppColors.sky,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
  );
}
