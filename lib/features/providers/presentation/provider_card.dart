import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/photo_widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../location/data/gaza_locations.dart';
import '../data/specializations.dart';
import '../domain/provider_profile.dart';

/// Provider card (Figma DS 06 / Customer 13–14): avatar, name,
/// "specialization · rating", and a tag.
///
/// The "موثّق" (verified) tag from Figma is NOT shown in version 1:
/// there is no verification process yet, so it would mislead customers.
class ProviderCard extends StatelessWidget {
  const ProviderCard({super.key, required this.provider, this.customerAreaId, this.onTap});

  final ProviderProfile provider;

  /// When given, the card says whether the provider covers this area
  /// or only a neighboring one.
  final String? customerAreaId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final specialization = Specializations.byId(provider.specializationId)?.name ?? '';
    final rating = provider.ratingCount == 0
        ? AppStrings.newProvider
        : '${provider.ratingAverage.toStringAsFixed(1)} (${provider.ratingCount} ${AppStrings.ratingsWord})';

    String? tag;
    if (customerAreaId != null) {
      if (provider.coverageAreaIds.contains(customerAreaId)) {
        tag = AppStrings.coversYourArea;
      } else {
        final area = GazaLocations.areaById(provider.governorateId, provider.areaId)?.name;
        if (area != null) tag = '${AppStrings.nearbyArea}: $area';
      }
    }

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProviderAvatar(uid: provider.uid, name: provider.name),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(provider.name, style: AppTextStyles.title),
                    // The star is a separate span so it can be orange.
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '$specialization · '),
                          if (provider.ratingCount > 0)
                            const TextSpan(
                              text: '★ ',
                              style: TextStyle(color: AppColors.accent),
                            ),
                          TextSpan(text: rating),
                        ],
                      ),
                      style: AppTextStyles.secondary,
                    ),
                    if (tag != null || !provider.isAvailable) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          if (tag != null) PillTag(tag),
                          if (!provider.isAvailable) const PillTag(AppStrings.notAvailableNow),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round profile photo, or the first letter of the name.
class ProviderAvatar extends StatelessWidget {
  const ProviderAvatar({super.key, required this.uid, required this.name, this.radius = 24});

  final String uid;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) => AppAvatar(uid: uid, name: name, radius: radius);
}

/// Small fully rounded tag (Figma DS 03: tags are pill-shaped).
class PillTag extends StatelessWidget {
  const PillTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.primaryDark)),
    );
  }
}
