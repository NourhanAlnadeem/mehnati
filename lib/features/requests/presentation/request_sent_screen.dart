import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../notifications/data/notification_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../data/request_repository.dart';
import 'request_details_screen.dart';
import 'request_widgets.dart';

/// "تم إرسال طلبك" (Figma Customer): success icon and what happens next:
/// providers review it → offers arrive → the customer chooses one.
class RequestSentScreen extends StatelessWidget {
  const RequestSentScreen({
    super.key,
    required this.requestId,
    required this.providerName,
    required this.requests,
    required this.notifications,
    required this.viewer,
  });

  final String requestId;

  /// Null when it was sent to several providers.
  final String? providerName;
  final RequestRepository requests;
  final NotificationRepository notifications;
  final UserProfile viewer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.requestSentTitle)),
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
                    AppStrings.requestSentTitle,
                    style: AppTextStyles.display,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    providerName == null
                        ? AppStrings.sentToSeveral
                        : '${AppStrings.requestSentBody} $providerName. ${AppStrings.requestSentBody2}',
                    style: AppTextStyles.secondary,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(AppStrings.whatNext, style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.md),
                  const StepsTimeline(
                    current: 0,
                    steps: [
                      (AppStrings.offerStep1, AppStrings.offerStep1Sub),
                      (AppStrings.offerStep2, AppStrings.offerStep2Sub),
                      (AppStrings.offerStep3, AppStrings.offerStep3Sub),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                children: [
                  AppButton(
                    label: AppStrings.trackRequest,
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => RequestDetailsScreen(
                          requestId: requestId,
                          viewer: viewer,
                          requests: requests,
                          notifications: notifications,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: AppStrings.backHome,
                    variant: AppButtonVariant.secondary,
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
