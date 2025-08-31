import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryColor = Color(0xFFFFA400); // Primary color (FFA400)
  static const Color secondaryColor = Color(0xFFF9EFDC); // Secondary color (F9EFDC)
  static const Color backgroundColor = Color(0xFFF5F5F5); // Light Gray background
  static const Color textColorPrimary = Color(0xFF142129); // Font Primary Color (142129)
  static const Color textColorSecondary = Color(0xFF979082); // Font Secondary Color (979082)
  static const Color whiteColor = Color(0xFFFFFFFF); // White Color
  static const Color blackColor = Color(0xFF000000); // Black Color
  static const Color overlayColor = Color(0x80000000); // Semi-transparent Black for overlays
}

// Global Fonts
class AppFonts {
  static const String primaryFont = 'Manrope'; // Set Manrope as the primary font

  static TextStyle heading1 = TextStyle(
    fontFamily: primaryFont,
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textColorPrimary, // Use font primary color
  );

  static TextStyle heading2 = TextStyle(
    fontFamily: primaryFont,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textColorPrimary, // Use font primary color
  );

  static TextStyle bodyText = TextStyle(
    fontFamily: primaryFont,
    fontSize: 16,
    color: AppColors.textColorPrimary, // Use font primary color
  );

  static TextStyle secondaryText = TextStyle(
    fontFamily: primaryFont,
    fontSize: 14,
    color: AppColors.textColorSecondary, // Use font secondary color
  );

  static TextStyle buttonText = TextStyle(
    fontFamily: primaryFont,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.whiteColor, // White color for button text
  );
}