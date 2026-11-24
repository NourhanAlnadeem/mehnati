import 'package:flutter/material.dart';

/// Mehnati color tokens, taken from Figma "DS 01 Colors".
///
/// Use these names everywhere instead of writing hex values in screens,
/// so a color can be changed in one place.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF0E7C7B);
  static const Color primaryDark = Color(0xFF0B5F5E); // pressed / darker teal
  static const Color primaryDeep = Color(0xFF0B3C49); // "ink": titles and dark text
  static const Color accent = Color(0xFFF2A33A); // TODO(design): confirm exact hex in Figma

  // Backgrounds and surfaces
  static const Color background = Color(0xFFF4F8F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEAF2F1);

  // Lines and text
  static const Color divider = Color(0xFFD9E3E1);
  static const Color inputBorder = Color(0xFF768D8A);
  static const Color textPrimary = primaryDeep;
  static const Color textMuted = Color(0xFF587073);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Status colors: strong color for text/icons, light color for backgrounds.
  static const Color success = Color(0xFF1E6E48);
  static const Color successLight = Color(0xFFE8F5EE); // TODO(design): confirm
  static const Color warning = Color(0xFF8A5200);
  static const Color warningLight = Color(0xFFFFF4E5); // TODO(design): confirm
  static const Color error = Color(0xFFB42318);
  static const Color errorLight = Color(0xFFFEF3F2); // TODO(design): confirm
  static const Color info = Color(0xFF0B5F5E);
  static const Color infoLight = Color(0xFFE3F1F0);
}
