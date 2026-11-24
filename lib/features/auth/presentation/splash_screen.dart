import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

/// Teal splash (Figma Common 1). Shown while Firebase tells us whether the
/// user is already signed in — usually a fraction of a second.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 88, inverted: true),
            const SizedBox(height: AppSpacing.lg),
            Text(AppStrings.appName,
                style: AppTextStyles.display.copyWith(color: AppColors.onPrimary)),
            const SizedBox(height: AppSpacing.xs),
            Text(AppStrings.appTagline,
                style: AppTextStyles.secondary.copyWith(color: AppColors.surfaceMuted)),
          ],
        ),
      ),
    );
  }
}

/// Temporary logo: rounded square with the letter "م" and the orange
/// accent dot. TODO(design): replace with the exported logo from Figma.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64, this.inverted = false});

  final double size;

  /// White square on teal backgrounds, teal square on light backgrounds.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final background = inverted ? AppColors.surface : AppColors.primary;
    final foreground = inverted ? AppColors.primary : AppColors.onPrimary;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text('م', style: AppTextStyles.display.copyWith(color: foreground, fontSize: size * 0.5)),
          Positioned(
            top: size * 0.18,
            left: size * 0.22,
            child: Container(
              width: size * 0.12,
              height: size * 0.12,
              decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }
}
