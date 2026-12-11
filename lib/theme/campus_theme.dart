import 'package:flutter/material.dart';

import 'typography.dart';

ColorScheme campusColors(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final primary = dark ? const Color(0xff8ab4f8) : const Color(0xff2563eb);
  final surface = dark ? const Color(0xff171e2a) : Colors.white;
  final border = dark ? const Color(0xff334155) : const Color(0xffe2e8f0);
  return ColorScheme.fromSeed(
    seedColor: primary,
    brightness: brightness,
  ).copyWith(
    primary: primary,
    onPrimary: dark ? const Color(0xff0f172a) : Colors.white,
    surface: surface,
    onSurface: dark ? const Color(0xffe2e8f0) : const Color(0xff0f172a),
    onSurfaceVariant: dark ? const Color(0xff94a3b8) : const Color(0xff64748b),
    primaryContainer: dark ? const Color(0xff243b61) : const Color(0xffeff6ff),
    outlineVariant: border,
  );
}

ThemeData campusTheme(Locale locale, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = campusColors(brightness);
  final surface = scheme.surface;
  final border = scheme.outlineVariant;
  final primary = scheme.primary;
  final outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: border),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? const Color(0xff10141d)
        : const Color(0xfff8fafc),
    fontFamily: locale.languageCode == 'fa' ? 'B Nazanin' : 'Inter',
    fontFamilyFallback: [locale.languageCode == 'fa' ? 'Inter' : 'B Nazanin'],
    textTheme: CampusTypography.forLocale(locale),
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 72,
      centerTitle: false,
      shape: Border(bottom: BorderSide(color: border)),
      titleTextStyle: CampusTypography.forLocale(locale).headlineMedium
          ?.copyWith(color: scheme.onSurface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: BorderSide(color: primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      errorMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
