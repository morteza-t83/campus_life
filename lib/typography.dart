import 'package:flutter/material.dart';

/// Approved typography-guide roles. Sizes are logical pixels; height is a ratio.
abstract final class CampusTypography {
  static TextTheme forLocale(Locale locale) {
    final persian = locale.languageCode == 'fa';
    final family = persian ? 'B Nazanin' : 'Inter';
    final fallback = [persian ? 'Inter' : 'B Nazanin'];

    TextStyle style(double size, double lineHeight, FontWeight weight) {
      return TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback,
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
      );
    }

    return TextTheme(
      displayLarge: style(30, 38, FontWeight.w700),
      headlineMedium: style(22, 28, FontWeight.w700),
      bodyLarge: style(14, 22, FontWeight.w400),
      bodyMedium: style(12, 18, FontWeight.w400),
      bodySmall: style(10, 14, FontWeight.w400),
    );
  }
}
