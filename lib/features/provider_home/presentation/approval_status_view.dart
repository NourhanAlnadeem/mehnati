import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/domain/provider_profile.dart';
import '../../providers/presentation/provider_card.dart';
import '../../providers/presentation/provider_setup_flow.dart';
import '../../requests/presentation/request_widgets.dart';

/// «حالة الاعتماد» (Figma Provider): shown instead of the provider home
/// until the admin approves the profile.
class ApprovalStatusView extends StatelessWidget {
  const ApprovalStatusView({super.key, required this.viewer, required this.provider});

  final UserProfile viewer;
  final ProviderProfile provider;

  bool get _rejected => provider.verificationStatus == VerificationStatus.rejected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.approvalStatus),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: AppSpacing.screenPadding),
            child: PillTag(AppStrings.providerMode),
          ),
        ],
      ),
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
                      decoration: BoxDecoration(
                        color: _rejected ? AppColors.errorLight : AppColors.warningLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _rejected ? Icons.error_outline : Icons.hourglass_bottom,
                        size: 48,
                        color: _rejected ? AppColors.error : AppColors.warning,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    _rejected ? AppStrings.rejectedTitle : AppStrings.underReview,
                    style: AppTextStyles.display,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    _rejected ? AppStrings.rejectedSub : AppStrings.underReviewSub,
                    style: AppTextStyles.secondary,
                    textAlign: TextAlign.center,
                  ),
                  if (_rejected && (provider.rejectReason ?? '').isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      decoration: BoxDecoration(
                        color: AppColors.errorLight,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Text(
                        '${AppStrings.rejectReasonLabel}: ${provider.rejectReason}',
                        style: AppTextStyles.body,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  Text(AppStrings.availableWhileWaiting, style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.sm),
                  const _Allowed(AppStrings.waitBrowse, allowed: true),
                  const _Allowed(AppStrings.waitEdit, allowed: true),
                  const _Allowed(AppStrings.waitLocked, allowed: false),
                  if (!_rejected) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Text(AppStrings.reviewStages, style: AppTextStyles.title),
                    const SizedBox(height: AppSpacing.md),
                    const StepsTimeline(
                      current: 1,
                      steps: [
                        (AppStrings.stageReceived, ''),
                        (AppStrings.stageChecking, AppStrings.stageChecking2),
                        (AppStrings.stageDecision, AppStrings.stageDecisionSub),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                children: [
                  if (_rejected) ...[
                    AppButton(
                      label: AppStrings.fixAndResend,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProviderSetupFlow(
                            profile: viewer,
                            repository: AppServices.providers,
                            existing: provider,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  AppButton(
                    label: AppStrings.browseAsCustomer,
                    variant: AppButtonVariant.secondary,
                    // AuthGate shows the customer screens after the switch.
                    onPressed: () => AppServices.profiles.switchRole(viewer.uid, UserRole.customer),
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

class _Allowed extends StatelessWidget {
  const _Allowed(this.text, {required this.allowed});

  final String text;
  final bool allowed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: allowed ? AppColors.successLight : AppColors.surfaceMuted,
          child: Icon(
            allowed ? Icons.check : Icons.lock_outline,
            size: 16,
            color: allowed ? AppColors.success : AppColors.textMuted,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.body.copyWith(
              color: allowed ? AppColors.textPrimary : AppColors.textMuted,
            ),
          ),
        ),
      ],
    ),
  );
}
