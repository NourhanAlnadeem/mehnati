import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The Mehnati logo (exported from Figma to assets/images/logo.png).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64, this.onDarkBackground = false});

  final double size;

  /// On the teal splash the teal logo square would blend into the
  /// background, so we add a thin white outline there.
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.2);

    final image = ClipRRect(
      borderRadius: radius,
      child: Image.asset(
        'assets/images/logo.png',
        width: size,
        height: size,
        semanticLabel: 'شعار مِهنتي', // read aloud by screen readers
      ),
    );

    if (!onDarkBackground) return image;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.surface.withValues(alpha: 0.6), width: 2),
      ),
      child: image,
    );
  }
}
