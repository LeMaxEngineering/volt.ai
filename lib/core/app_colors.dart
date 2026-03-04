import 'package:flutter/material.dart';

class AppColors {
  // Primary Dark Theme Colors
  static const Color primaryDark = Color(0xFF0D1B2A);
  static const Color secondaryDark = Color(0xFF1B263B);
  static const Color tertiaryDark = Color(0xFF415A77);

  // Accent Colors
  static const Color electricOrange = Color(0xFFFB8500);
  static const Color electricYellow = Color(0xFFFFB703);
  static const Color electricCyan = Color(0xFF219EBC);
  static const Color electricBlue = Color(0xFF8ECAE6);
  static const Color electricPurple = Color(0xFF6A0572);
  static const Color electricMagenta = Color(0xFFA4508B);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  // Text Colors
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textMuted = Color(0xFF6B6B6B);

  // Gradients
  static const List<Color> motorGradient = [electricOrange, electricYellow];
  static const List<Color> feederGradient = [electricCyan, electricBlue];
  static const List<Color> voltageDropGradient = [
    electricPurple,
    electricMagenta,
  ];
  static const List<Color> projectGradient = [
    Color(0xFF0F2027),
    Color(0xFF2C5364),
  ];

  // Card & Surface Colors
  static const Color cardBackground = Color(0xFF1B263B);
  static const Color surfaceLight = Color(0x0DFFFFFF);
}
