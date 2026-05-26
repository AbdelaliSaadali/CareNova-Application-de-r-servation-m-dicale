import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Common base style
  static TextStyle get _base => GoogleFonts.publicSans();

  // Display/App Name
  static TextStyle get appName => _base.copyWith(
        fontSize: 40.0,
        fontWeight: FontWeight.w600,
        color: AppColors.primaryText,
        letterSpacing: 0.5,
      );

  // Large Headings (Onboarding titles)
  static TextStyle get largeHeading => _base.copyWith(
        fontSize: 36.0,
        fontWeight: FontWeight.w600,
        height: 1.22,
        letterSpacing: 1.1,
        color: AppColors.primaryText,
      );

  // Auth Title "Welcome Back"
  static TextStyle get authWelcomeTitle => _base.copyWith(
        fontSize: 42.0,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.5,
        color: AppColors.primaryText,
      );

  // Register Title "Create Account"
  static TextStyle get registerTitle => _base.copyWith(
        fontSize: 32.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.5,
        color: AppColors.primaryText,
      );

  // Body Subtitle
  static TextStyle get bodySubtitle => _base.copyWith(
        fontSize: 20.0,
        fontWeight: FontWeight.w400,
        height: 1.45,
        letterSpacing: 1.2,
        color: AppColors.secondaryBodyText,
      );

  // Input Labels (Uppercase, large tracking)
  static TextStyle get inputLabel => _base.copyWith(
        fontSize: 17.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 5.0,
        color: AppColors.darkText,
      );

  // Input Field Values & Placeholders
  static TextStyle get inputPlaceholder => _base.copyWith(
        fontSize: 21.0,
        fontWeight: FontWeight.w400,
        letterSpacing: 1.0,
        color: const Color(0xFFB5BAC1),
      );

  static TextStyle get inputValue => _base.copyWith(
        fontSize: 21.0,
        fontWeight: FontWeight.w400,
        letterSpacing: 1.0,
        color: AppColors.darkText,
      );

  // Button Text
  static TextStyle get buttonText => _base.copyWith(
        fontSize: 19.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 3.5,
        color: Colors.white,
      );

  // Footer Text
  static TextStyle get footerText => _base.copyWith(
        fontSize: 19.0,
        fontWeight: FontWeight.w400,
        letterSpacing: 1.3,
        color: AppColors.secondaryBodyText,
      );

  // General Body Text
  static TextStyle get bodyLarge => _base.copyWith(
        fontSize: 18.0,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: AppColors.secondaryBodyText,
      );

  static TextStyle get bodyMedium => _base.copyWith(
        fontSize: 16.0,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.secondaryBodyText,
      );

  // Label text
  static TextStyle get labelMd => _base.copyWith(
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.05,
        color: AppColors.primaryText,
      );
}
