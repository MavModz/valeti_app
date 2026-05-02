import 'package:flutter/material.dart';

/// Black & white (grayscale) palette to align with the marketing site.
class AppColors {
  /// Accents, primary actions, key icons (replaces previous orange)
  static const Color primaryColor = Color(0xFF000000);
  static const Color secondaryColor = Color(0xFFFFFFFF);
  static const Color backgroundColor = Color(0xFFFFFFFF);
  static const Color textColorPrimary = Color(0xFF000000);
  /// Muted text / captions (grayscale only)
  static const Color textColorSecondary = Color(0xFF666666);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color blackColor = Color(0xFF000000);
  static const Color overlayColor = Color(0x80000000);
  static const Color borderColor = Color(0xFFDDDDDD);
}

// Global Fonts — family must match `pubspec.yaml` `fonts:` → `family:`
class AppFonts {
  static const String primaryFont = 'Concord';

  static TextStyle heading1 = TextStyle(
    fontFamily: primaryFont,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    color: AppColors.textColorPrimary, // Use font primary color
  );

  static TextStyle heading2 = TextStyle(
    fontFamily: primaryFont,
    fontSize: 24,
    fontWeight: FontWeight.w500,
    color: AppColors.textColorPrimary, // Use font primary color
  );

  static TextStyle bodyText = TextStyle(
    fontFamily: primaryFont,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textColorPrimary, // Use font primary color
  );

  static TextStyle secondaryText = TextStyle(
    fontFamily: primaryFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textColorSecondary, // Use font secondary color
  );

  static TextStyle buttonText = TextStyle(
    fontFamily: primaryFont,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.whiteColor, // White color for button text
  );
}