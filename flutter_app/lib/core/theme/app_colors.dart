import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Main Colors - Halal Green + Student Orange
  static const Color primaryGreen = Color(0xFF2ECC71);
  static const Color primaryGreenDark = Color(0xFF27AE60);
  static const Color primaryOrange = Color(0xFFFF9F43);
  static const Color primaryOrangeLight = Color(0xFFFFE9D6);

  // Status Colors
  static const Color success = Color(0xFF2ED573);
  static const Color error = Color(0xFFFF4757);
  static const Color warning = Color(0xFFFFA502);
  static const Color discountRed = Color(0xFFEE5A5A);

  // Text Colors
  static const Color textPrimary = Color(0xFF2F3542);
  static const Color textSecondary = Color(0xFF747D8C);
  static const Color textHint = Color(0xFFBDC3C7);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Background & Border
  static const Color bgPage = Color(0xFFF8F9FA);
  static const Color bgCard = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE1E5EA);
  static const Color border = Color(0xFFE8E8E8);
  static const Color disabled = Color(0xFFBDC3C7);

  // Gradient
  static const List<Color> gradientGreen = [
    Color(0xFF2ECC71),
    Color(0xFF27AE60),
  ];
  static const List<Color> gradientOrange = [
    Color(0xFFFFB347),
    Color(0xFFFF9F43),
  ];
}
