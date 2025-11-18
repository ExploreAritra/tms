import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF262B2E);
  static const Color primaryDark = Color(0xFF000000);
  static const Color primaryLight = Color(0xFF636363);

  // Accent Colors
  static const Color accent = Color(0xFF717171);
  static const Color accentLight = Color(0xFF919191);

  // Background
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color cardBackground = Colors.white;

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textAlternate = Colors.white;
  static const Color textHint = Color(0xFF9D9D9D);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Device Status
  static const Color online = Color(0xFF4CAF50);
  static const Color offline = Color(0xFF9E9E9E);
  static const Color alert = Color(0xFFFF9800);

  // Chart Colors
  static const Color chartTemperature = Color(0xFFFF5722);
  static const Color chartCycleTime = Color(0xFF2196F3);
  static const Color chartShotCount = Color(0xFF4CAF50);
  static const Color chartVibration = Color(0xFF9C27B0);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadows
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];
}
