import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_logo.dart';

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
            const AppLogo(size: 96, onDarkBackground: true),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppStrings.appName,
              style: AppTextStyles.display.copyWith(color: AppColors.onPrimary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.appTagline,
              style: AppTextStyles.secondary.copyWith(color: AppColors.surfaceMuted),
            ),
          ],
        ),
      ),
    );
  }
}
