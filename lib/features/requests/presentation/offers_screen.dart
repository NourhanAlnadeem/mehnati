import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../notifications/data/notification_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/specializations.dart';
import '../data/request_repository.dart';
import '../domain/service_request.dart';
import 'request_widgets.dart';

/// "العروض المستلمة" (Figma Customer): offers sorted cheapest first;
/// "اختيار" confirms the booking with that provider and price.
class OffersScreen extends StatelessWidget {
  const OffersScreen({
    super.key,
    required this.request,
    required this.viewer,
    required this.requests,
    required this.notifications,
  });

  final ServiceRequest request;
  final UserProfile viewer;
  final RequestRepository requests;
  final NotificationRepository notifications;

  void _choose(BuildContext context, Offer offer) {
    requests.chooseOffer(request.id, offer);
    notifications.send(
      toUid: offer.providerId,
      fromUid: viewer.uid,
      title: AppStrings.offerChosen,
      body: Specializations.byId(request.specializationId)?.name ?? '',
      requestId: request.id,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => BookingConfirmedScreen(offer: offer)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.receivedOffers)),
      body: StreamBuilder<List<Offer>>(
        stream: requests.watchOffers(request.id),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final offers = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${offers.length} ${AppStrings.offersWord}',
                      style: AppTextStyles.title,
                    ),
                  ),
                  const Icon(Icons.sort, size: 18, color: AppColors.textMuted),
                  const SizedBox(width: AppSpacing.xs),
                  Text(AppStrings.cheapestFirst, style: AppTextStyles.caption),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (offers.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                  child: Text(
                    AppStrings.noOffersYet,
                    style: AppTextStyles.secondary,
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final o in offers) ...[
                _OfferCard(
                  offer: o,
                  cheapest: o == offers.first && offers.length > 1,
                  onChoose: () => _choose(context, o),
                ),
                const SizedBox(height: AppSpacing.betweenCards),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.offer,
    required this.cheapest,
    required this.onChoose,
  });

  final Offer offer;
  final bool cheapest;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: cheapest ? AppColors.primary : AppColors.divider,
          width: cheapest ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(offer.providerName, style: AppTextStyles.title),
              ),
              Text(
                '${offer.price} ₪',
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.star, size: 16, color: AppColors.warning),
              const SizedBox(width: 2),
              Text(
                offer.ratingCount == 0
                    ? AppStrings.newProvider
                    : '${offer.ratingAverage.toStringAsFixed(1)} (${offer.ratingCount})',
                style: AppTextStyles.caption,
              ),
              const SizedBox(width: AppSpacing.md),
              const Icon(Icons.schedule, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 2),
              Expanded(
                child: Text(offer.arrival, style: AppTextStyles.caption),
              ),
            ],
          ),
          if ((offer.note ?? '').isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(offer.note!, style: AppTextStyles.secondary),
          ],
          const SizedBox(height: AppSpacing.md),
          AppButton(label: AppStrings.choose, onPressed: onChoose),
        ],
      ),
    );
  }
}

/// "تم تأكيد حجزك" (Figma Customer): provider, agreed price, next steps.
class BookingConfirmedScreen extends StatelessWidget {
  const BookingConfirmedScreen({super.key, required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.bookingConfirmed)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(
                        color: AppColors.successLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 48,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    AppStrings.bookingConfirmedTitle,
                    style: AppTextStyles.display,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    AppStrings.bookingConfirmedBody,
                    style: AppTextStyles.secondary,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                offer.providerName,
                                style: AppTextStyles.title,
                              ),
                              Text(offer.arrival, style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AppStrings.agreedPrice,
                              style: AppTextStyles.caption,
                            ),
                            Text(
                              '${offer.price} ₪',
                              style: AppTextStyles.headline.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(AppStrings.nextSteps, style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.md),
                  const StepsTimeline(
                    current: 0,
                    steps: [
                      (AppStrings.stageOnTheWay, AppStrings.stageOnTheWaySub),
                      (
                        AppStrings.stageInProgress,
                        AppStrings.stageInProgressSub,
                      ),
                      (AppStrings.stageDone, AppStrings.stageDoneSub),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: AppButton(
                label: AppStrings.trackRequest,
                // Back to the request page, which now shows the booking.
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
