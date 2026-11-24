import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Text styles using the Cairo font, from Figma "DS 02 Typography".
///
/// Design rules: only two weights (400 for text, 700 for titles and
/// buttons), and no text smaller than 13.
///
/// Cairo is bundled as a *variable* font: one file that contains every
/// weight. Flutter needs [FontVariation] ('wght' axis) to pick the weight,
/// so [_cairo] sets both fontWeight and the matching variation.
abstract final class AppTextStyles {
  static const String fontFamily = 'Cairo';

  /// [size] and [lineHeight] are the two numbers in Figma, e.g. "24/35".
  static TextStyle _cairo(
    double size,
    double lineHeight,
    FontWeight weight, {
    Color color = AppColors.textPrimary,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      // Flutter's height is a multiplier of the font size: 35 / 24 ≈ 1.46.
      height: lineHeight / size,
      color: color,
    );
  }

  /// display 24/35: success and important states.
  static final TextStyle display = _cairo(24, 35, FontWeight.w700);

  /// headline 20/29: page titles inside the content.
  static final TextStyle headline = _cairo(20, 29, FontWeight.w700);

  /// title 17/25: app bar and card titles.
  static final TextStyle title = _cairo(17, 25, FontWeight.w700);

  /// body 15/22: main text, fields and buttons.
  static final TextStyle body = _cairo(15, 22, FontWeight.w400);

  /// secondary 14/20: second line in cards and paragraphs.
  static final TextStyle secondary = _cairo(
    14,
    20,
    FontWeight.w400,
    color: AppColors.textMuted,
  );

  /// caption 13/19: labels, times and small notes.
  static final TextStyle caption = _cairo(
    13,
    19,
    FontWeight.w400,
    color: AppColors.textMuted,
  );

  /// Buttons use the body size with the bold weight.
  static final TextStyle button = _cairo(
    15,
    22,
    FontWeight.w700,
    color: AppColors.onPrimary,
  );
}
