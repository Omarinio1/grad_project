import 'package:flutter/material.dart';

class AppColors {
  static const gradientStart = Color(0xFF2F6FED);
  static const gradientEnd = Color(0xFF56CCF2);

  static const lightBackground = Color(0xFFF8F9FC);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE5E7EB);
  static const lightTextPrimary = Color(0xFF1D2939);
  static const lightTextSecondary = Color(0xFF667085);
  static const lightTextHint = Color(0xFF98A2B3);
  static const lightNavBar = Color(0xFFFFFFFF);

  static const darkBackground = Color(0xFF0F1117);
  static const darkCard = Color(0xFF1A1D27);
  static const darkBorder = Color(0xFF2C2F3E);
  static const darkTextPrimary = Color(0xFFF2F4F7);
  static const darkTextSecondary = Color(0xFFB0B8C4);
  static const darkTextHint = Color(0xFF6B7280);
  static const darkNavBar = Color(0xFF1A1D27);

  static const success = Color(0xFF27C840);
  static const error = Color(0xFFF04438);
  static const warning = Color(0xFFFEBC2F);

  static const selectedNav = Color(0xFF2F6FED);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
