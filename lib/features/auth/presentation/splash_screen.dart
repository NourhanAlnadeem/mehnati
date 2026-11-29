import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_logo.dart';

/// Teal splash (Figma Common 1): logo, name, tagline and a thin
/// progress line at the bottom. Shown while Firebase checks sign-in.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        // Full width, so the column is centered. Without it the column is
        // only as wide as its widest child and sticks to the right (RTL).
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              const Spacer(),
              const AppLogo(size: 104, onDarkBackground: true),
              const SizedBox(height: AppSpacing.lg),
              Text(
                AppStrings.appName,
                style: AppTextStyles.display.copyWith(color: AppColors.onPrimary, fontSize: 32),
              ),
              Text(
                AppStrings.appTagline,
                style: AppTextStyles.body.copyWith(color: AppColors.surfaceMuted),
              ),
              const Spacer(),
              // Thin progress line, like Figma.
              const SizedBox(
                width: 110,
                child: LinearProgressIndicator(
                  minHeight: 3,
                  color: AppColors.onPrimary,
                  backgroundColor: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
