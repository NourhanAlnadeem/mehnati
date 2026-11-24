import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/data/specializations.dart';

/// One category: rounded square icon + name (Figma Customer 13).
///
/// Figma uses a different background color per category, including the
/// orange accent. We use ONE color for all, because the design system
/// reserves orange for stars and the logo dot only.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.specialization,
    required this.onTap,
  });

  final Specialization specialization;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Icon(
                specialization.icon,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              specialization.name,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}
