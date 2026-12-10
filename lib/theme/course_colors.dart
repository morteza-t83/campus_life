import 'package:flutter/material.dart';

({Color accent, Color fill}) courseColors(String hex, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final palette = <String, (int, int, int)>{
    '#2563EB': (0xffeff6ff, 0xff8ab4f8, 0xff243b61),
    '#0D9488': (0xfff0fdfa, 0xff5eead4, 0xff134e4a),
    '#7C3AED': (0xfff5f3ff, 0xffc084fc, 0xff4c1d95),
    '#D97706': (0xfffffbeb, 0xfffbbf24, 0xff451a03),
    '#DC2626': (0xfffef2f2, 0xfff87171, 0xff450a0a),
  }[hex];
  final base = Color(int.parse(hex.substring(1), radix: 16) | 0xff000000);
  if (palette != null) {
    return (
      accent: dark ? Color(palette.$2) : base,
      fill: Color(dark ? palette.$3 : palette.$1),
    );
  }
  final accent = dark
      ? HSLColor.fromColor(base).withLightness(0.75).toColor()
      : base;
  return (accent: accent, fill: accent.withValues(alpha: dark ? 0.25 : 0.1));
}
