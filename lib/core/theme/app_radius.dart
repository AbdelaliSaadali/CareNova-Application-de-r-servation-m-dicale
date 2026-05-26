import 'package:flutter/material.dart';

class AppRadius {
  AppRadius._();

  static const double sm = 4.0;
  static const double base = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  
  static const double heroOnboardingPage1 = 34.0;
  static const double heroOnboardingPage2 = 36.0;
  static const double heroOnboardingPage3 = 34.0;
  
  static const double buttonAuth = 10.0;
  static const double buttonOnboarding = 9999.0;
  
  // BorderRadius helpers
  static const BorderRadius borderSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius borderBase = BorderRadius.all(Radius.circular(base));
  static const BorderRadius borderMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius borderLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius borderXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius borderFull = BorderRadius.all(Radius.circular(buttonOnboarding));
}
