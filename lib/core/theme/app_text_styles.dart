import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Text styles using the Cairo font (Figma "DS 02 Typography").
///
/// Cairo is bundled as a *variable* font: one file that contains every
/// weight. Flutter needs [FontVariation] ('wght' axis) to pick the weight,
/// so [_cairo] sets both fontWeight and the matching variation.
/// TODO(design): confirm sizes against DS 02.
abstract final class AppTextStyles {
  static const String fontFamily = 'Cairo';

  static TextStyle _cairo(double size, FontWeight weight, {Color? color, double height = 1.5}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: height,
      color: color ?? AppColors.textPrimary,
    );
  }

  static final TextStyle headline = _cairo(24, FontWeight.w700, height: 1.4);
  static final TextStyle title = _cairo(20, FontWeight.w700, height: 1.4);
  static final TextStyle subtitle = _cairo(16, FontWeight.w600);
  static final TextStyle body = _cairo(14, FontWeight.w400);
  static final TextStyle bodyMuted = _cairo(14, FontWeight.w400, color: AppColors.textMuted);
  static final TextStyle caption = _cairo(12, FontWeight.w400, color: AppColors.textMuted);
  static final TextStyle button = _cairo(16, FontWeight.w700, color: AppColors.onPrimary);
}
