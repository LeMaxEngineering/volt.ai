import 'package:flutter/material.dart';

class AppColors {
  static const electricOrange = Color(0xFFFFA500);
  static const electricCyan = Color(0xFF00FFFF);
  static const electricYellow = Color(0xFFFFFF00);
  static const secondaryDark = Color(0xFF424242);
  static const success = Colors.green;
  static const error = Colors.red;

  static const projectGradient = LinearGradient(
    colors: [electricOrange, electricCyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
