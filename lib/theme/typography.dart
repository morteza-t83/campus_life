import 'package:flutter/material.dart';

abstract final class CampusTypography {
  static TextSpan recordText(String text, {TextStyle? style}) {
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in RegExp(r'[A-Za-z][A-Za-z0-9 ._/-]*').allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      spans.add(
        TextSpan(
          text: match[0],
          style: const TextStyle(fontFamily: 'Inter'),
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
    return TextSpan(style: style, children: spans);
  }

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
