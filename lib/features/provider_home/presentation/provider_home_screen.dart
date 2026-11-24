import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/domain/provider_profile.dart';
import '../../providers/presentation/provider_card.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_details_screen.dart';
import '../../requests/presentation/request_widgets.dart';
import '../../requests/presentation/requests_list_screen.dart';
import 'approval_status_view.dart';

/// Provider «الرئيسية» (Figma Provider home): availability switch,
/// today's summary, earnings, and booked jobs.
///
/// Figma shows a wallet balance with «السحب». Payment is cash to the
/// provider (no electronic payment), so the app shows this month's cash
/// earnings instead of a wallet.
class ProviderHomeScreen extends StatelessWidget {
  const ProviderHomeScreen({
    super.key,
    required this.viewer,
    required this.provider,
    required this.myRequests,
    required this.openForMe,
    required this.onOpenSchedule,
  });

  final UserProfile viewer;
  final ProviderProfile provider;
  final Stream<List<ServiceRequest>> myRequests;
  final Stream<List<ServiceRequest>> openForMe;
  final VoidCallback onOpenSchedule;

  void _openList(BuildContext context, int tab) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RequestsListScreen(
          viewer: viewer,
          asProvider: true,
          provider: provider,
          initialTab: tab,
          requests: AppServices.requests,
          notifications: AppServices.notifications,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Until the admin approves the profile, show «حالة الاعتماد».
    if (!provider.isApproved) return ApprovalStatusView(viewer: viewer, provider: provider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.tabHome),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: AppSpacing.screenPadding),
            child: PillTag(AppStrings.providerMode),
          ),
        ],
      ),
      body: StreamBuilder<List<ServiceRequest>>(
        stream: openForMe,
        builder: (context, openSnap) => StreamBuilder<List<ServiceRequest>>(
          stream: myRequests,
          builder: (context, snap) {
            final mine = snap.data ?? const <ServiceRequest>[];
            final mineIds = {for (final r in mine) r.id};
            final newCount =
                mine.where((r) => r.isWaitingForOffers).length +
                (openSnap.data ?? const <ServiceRequest>[])
                    .where((r) => !mineIds.contains(r.id) && r.customerId != viewer.uid)
                    .length;
            final ongoing = mine.where((r) => r.isOngoing).toList();

            // Earnings = completed work (confirmed by the customer).
            final now = DateTime.now();
            int earned(bool Function(DateTime d) inPeriod) => mine
                .where(
                  (r) =>
                      r.status == RequestStatus.completed &&
                      r.updatedAt != null &&
                      inPeriod(r.updatedAt!),
                )
                .fold(0, (sum, r) => sum + (r.price ?? 0));
            final today = earned(
              (d) => d.year == now.year && d.month == now.month && d.day == now.day,
            );
            final month = earned((d) => d.year == now.year && d.month == now.month);

            return ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              children: [
                _AvailabilitySwitch(uid: viewer.uid),
                const SizedBox(height: AppSpacing.lg),
                Text(AppStrings.todaySummary, style: AppTextStyles.title),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        value: '$newCount',
                        label: AppStrings.tabNewRequests,
                        onTap: () => _openList(context, 0),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _StatTile(
                        value: '${ongoing.length}',
                        label: AppStrings.ongoingJobs,
                        onTap: () => _openList(context, 1),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _StatTile(value: '$today ₪', label: AppStrings.earningsToday),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppStrings.earningsMonth, style: AppTextStyles.caption),
                      Text('$month ₪', style: AppTextStyles.headline),
                      Text(AppStrings.earningsCashNote, style: AppTextStyles.caption),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(child: Text(AppStrings.ongoingJobs, style: AppTextStyles.title)),
                    TextButton(
                      onPressed: onOpenSchedule,
                      child: Text(AppStrings.tabSchedule, style: AppTextStyles.secondary),
                    ),
                  ],
                ),
                if (ongoing.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Text(
                      AppStrings.noJobsToday,
                      style: AppTextStyles.secondary,
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final r in ongoing.take(5)) ...[
                  RequestCard(
                    request: r,
                    forProvider: true,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RequestDetailsScreen(
                          requestId: r.id,
                          viewer: viewer,
                          requests: AppServices.requests,
                          notifications: AppServices.notifications,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.betweenCards),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// «متاح لاستقبال الطلبات». Reads the live profile, so the switch shows
/// the saved value even after a change from another screen.
class _AvailabilitySwitch extends StatelessWidget {
  const _AvailabilitySwitch({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ProviderProfile?>(
      stream: AppServices.providers.watchProvider(uid),
      builder: (context, snap) {
        final available = snap.data?.isAvailable ?? true;
        return _Card(
          padding: EdgeInsets.zero,
          child: SwitchListTile(
            title: Text(
              AppStrings.availableForRequests,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              available ? AppStrings.availableOn : AppStrings.availableOff,
              style: AppTextStyles.caption,
            ),
            value: available,
            activeThumbColor: AppColors.onPrimary,
            activeTrackColor: AppColors.primary,
            onChanged: (v) => AppServices.providers.setAvailability(uid, v),
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label, this.onTap});

  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            children: [
              FittedBox(child: Text(value, style: AppTextStyles.headline)),
              Text(label, style: AppTextStyles.caption, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(AppSpacing.cardPadding)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.divider),
    ),
    child: child,
  );
}
