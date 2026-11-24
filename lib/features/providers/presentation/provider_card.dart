import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/specializations.dart';
import '../domain/provider_profile.dart';

/// Provider card (Figma DS 06 "بطاقة حرفي"): initial avatar, name,
/// specialization · rating, and small tags.
class ProviderCard extends StatelessWidget {
  const ProviderCard({super.key, required this.provider, this.showCoversArea = false, this.onTap});

  final ProviderProfile provider;
  final bool showCoversArea;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final specialization = Specializations.byId(provider.specializationId)?.name ?? '';
    final rating = provider.ratingCount == 0
        ? AppStrings.newProvider
        : '★ ${provider.ratingAverage.toStringAsFixed(1)} (${provider.ratingCount})';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Initial letter instead of a photo (photos come after v1).
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.surfaceMuted,
              child: Text(
                provider.name.isEmpty ? '؟' : provider.name.characters.first,
                style: AppTextStyles.title.copyWith(color: AppColors.primary),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(provider.name, style: AppTextStyles.title),
                  Text('$specialization · $rating', style: AppTextStyles.secondary),
                  if (provider.bio != null && provider.bio!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(provider.bio!, style: AppTextStyles.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                  if (showCoversArea) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const _Tag(AppStrings.coversYourArea),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small pill tag (Figma: fully rounded).
class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.info)),
    );
  }
}
