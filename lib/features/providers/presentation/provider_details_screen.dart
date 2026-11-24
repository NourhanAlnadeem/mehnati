import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../location/data/gaza_locations.dart';
import '../data/specializations.dart';
import '../domain/provider_profile.dart';
import 'provider_card.dart';

/// Provider profile as a customer sees it (Figma Customer "ملف الحرفي").
///
/// Version 1 shows: avatar, name, specialization, covered areas, rating,
/// bio, reviews section and "Request service".
/// Postponed: works gallery (needs photo storage), favorite, chat,
/// "verified" tag (no verification process yet).
class ProviderDetailsScreen extends StatelessWidget {
  const ProviderDetailsScreen({super.key, required this.provider, this.onRequest});

  final ProviderProfile provider;

  /// Opens the request form (Day 5). When null the button says "soon".
  final VoidCallback? onRequest;

  /// Names of all covered areas, e.g. "الرمال، تل الهوى".
  String _coveredAreas() {
    final names = <String>[];
    for (final g in GazaLocations.governorates) {
      for (final a in g.areas) {
        if (provider.coverageAreaIds.contains(a.id)) names.add(a.name);
      }
    }
    return names.join('، ');
  }

  @override
  Widget build(BuildContext context) {
    final specialization = Specializations.byId(provider.specializationId)?.name ?? '';
    final rating = provider.ratingCount == 0
        ? AppStrings.newProvider
        : '${provider.ratingAverage.toStringAsFixed(1)} · ${provider.ratingCount} ${AppStrings.ratingsWord}';

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.providerProfileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProviderAvatar(name: provider.name, radius: 36),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(provider.name, style: AppTextStyles.headline),
                    Text(
                      '$specialization · ${AppStrings.covers}: ${_coveredAreas()}',
                      style: AppTextStyles.secondary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PillTag(rating),
                  ],
                ),
              ),
            ],
          ),
          if (provider.bio != null && provider.bio!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(provider.bio!, style: AppTextStyles.body),
          ],
          const SizedBox(height: AppSpacing.xl),
          Text(AppStrings.latestReviews, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          Text(AppStrings.noReviewsYet, style: AppTextStyles.secondary),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: AppButton(
            label: AppStrings.requestService,
            onPressed:
                onRequest ??
                () =>
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text(AppStrings.requestsComingSoon))),
          ),
        ),
      ),
    );
  }
}
