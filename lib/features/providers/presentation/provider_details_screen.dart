import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/photo_widgets.dart';
import '../../photos/data/photo_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../location/data/gaza_locations.dart';
import '../../profile/domain/user_profile.dart';
import '../../requests/presentation/request_form_screen.dart';
import '../../reviews/data/review_repository.dart';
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
  const ProviderDetailsScreen({super.key, required this.provider, this.customer});

  final ProviderProfile provider;

  /// The customer looking at this profile. Needed to send a request;
  /// when null (e.g. the provider looking at their own card) no button.
  final UserProfile? customer;

  /// Covered areas, short enough to read at a glance:
  /// a fully covered governorate is one phrase («محافظة غزة كاملة»),
  /// and a long list shows 3 names + «و8 مناطق أخرى».
  String _coveredAreas() {
    final parts = <String>[];
    for (final g in GazaLocations.governorates) {
      final covered = g.areas.where((a) => provider.coverageAreaIds.contains(a.id)).toList();
      if (covered.isEmpty) continue;
      if (covered.length == g.areas.length) {
        parts.add('محافظة ${g.name} كاملة');
      } else {
        parts.addAll(covered.map((a) => a.name));
      }
    }
    if (parts.length <= 3) return parts.join('، ');
    final rest = parts.length - 3;
    final more = rest == 1
        ? 'منطقة أخرى'
        : rest == 2
        ? 'منطقتين أخريين'
        : rest <= 10
        ? '$rest مناطق أخرى'
        : '$rest منطقة أخرى';
    return '${parts.take(3).join('، ')} و$more';
  }

  @override
  Widget build(BuildContext context) {
    final specialization = Specializations.byId(provider.specializationId)?.name ?? '';
    final rating = provider.ratingCount == 0
        ? AppStrings.newProvider
        : '${provider.ratingAverage.toStringAsFixed(1)} · ${provider.ratingCount} ${AppStrings.ratingsWord}';

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.providerProfileTitle),
        actions: [
          // Favorite heart (Figma): only for customers, not on your own card.
          if (customer != null && customer!.uid != provider.uid)
            StreamBuilder<Set<String>>(
              stream: AppServices.profiles.watchFavoriteIds(customer!.uid),
              builder: (context, snap) {
                final isFavorite = snap.data?.contains(provider.uid) ?? false;
                return IconButton(
                  tooltip: AppStrings.favorites,
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? AppColors.error : AppColors.textPrimary,
                  ),
                  onPressed: () =>
                      AppServices.profiles.setFavorite(customer!.uid, provider.uid, !isFavorite),
                );
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProviderAvatar(uid: provider.uid, name: provider.name, radius: 36),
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
          _Portfolio(
            providerUid: provider.uid,
            // Only the provider opens their own card without a customer.
            isOwner: customer == null,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(AppStrings.latestReviews, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          StreamBuilder<List<Review>>(
            stream: AppServices.reviews.watchForProvider(provider.uid),
            builder: (context, snap) {
              final reviews = snap.data ?? const <Review>[];
              if (reviews.isEmpty) {
                return Text(AppStrings.noReviewsYet, style: AppTextStyles.secondary);
              }
              return Column(
                children: [
                  for (final r in reviews.take(5))
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: '${r.customerName} · '),
                                TextSpan(
                                  text: '★' * r.stars,
                                  style: const TextStyle(color: AppColors.accent),
                                ),
                              ],
                            ),
                            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                          ),
                          if (r.comment.isNotEmpty) Text(r.comment, style: AppTextStyles.secondary),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: customer == null || customer!.uid == provider.uid
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                child: !provider.isAvailable
                    // Explain WHY the action is not possible (design principle).
                    ? Text(
                        AppStrings.providerUnavailableNote,
                        style: AppTextStyles.secondary,
                        textAlign: TextAlign.center,
                      )
                    : AppButton(
                        label: AppStrings.requestService,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RequestFormScreen(
                              customer: customer!,
                              provider: provider,
                              requests: AppServices.requests,
                              notifications: AppServices.notifications,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
    );
  }
}

/// «أعمالي»: photos of past work. The owner can add (up to 12) and delete.
class _Portfolio extends StatelessWidget {
  const _Portfolio({required this.providerUid, required this.isOwner});

  final String providerUid;
  final bool isOwner;

  Future<void> _add(BuildContext context) async {
    final bytes = await pickPhoto(context);
    if (bytes != null) AppServices.photos.addPortfolio(providerUid, bytes);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<StoredPhoto>>(
      stream: AppServices.photos.watchPortfolio(providerUid),
      builder: (context, snap) {
        final photos = snap.data ?? const <StoredPhoto>[];
        if (photos.isEmpty && !isOwner) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.portfolio, style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final p in photos)
                  PhotoThumb(
                    bytes: p.bytes,
                    onDelete: isOwner
                        ? () => AppServices.photos.deletePortfolio(providerUid, p.id)
                        : null,
                  ),
                if (isOwner && photos.length < 12)
                  AddPhotoTile(label: AppStrings.addWorkPhoto, onTap: () => _add(context)),
              ],
            ),
          ],
        );
      },
    );
  }
}
