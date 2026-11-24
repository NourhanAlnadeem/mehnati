import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../location/data/gaza_locations.dart';
import '../../providers/data/specializations.dart';
import '../domain/service_request.dart';

/// Arabic label and colors for each status (Figma status pills:
/// light background + strong text, from the status color tokens).
({String label, Color fg, Color bg}) statusStyle(RequestStatus status) =>
    switch (status) {
      RequestStatus.open => (
        label: AppStrings.statusOpen,
        fg: AppColors.warning,
        bg: AppColors.warningLight,
      ),
      RequestStatus.pending => (
        label: AppStrings.statusPendingDirect,
        fg: AppColors.warning,
        bg: AppColors.warningLight,
      ),
      RequestStatus.confirmed => (
        label: AppStrings.statusConfirmed,
        fg: AppColors.info,
        bg: AppColors.infoLight,
      ),
      RequestStatus.onTheWay => (
        label: AppStrings.statusOnTheWay,
        fg: AppColors.info,
        bg: AppColors.infoLight,
      ),
      RequestStatus.inProgress => (
        label: AppStrings.statusInProgress,
        fg: AppColors.info,
        bg: AppColors.infoLight,
      ),
      RequestStatus.done => (
        label: AppStrings.statusDone,
        fg: AppColors.warning,
        bg: AppColors.warningLight,
      ),
      RequestStatus.completed => (
        label: AppStrings.statusCompleted,
        fg: AppColors.success,
        bg: AppColors.successLight,
      ),
      RequestStatus.declined => (
        label: AppStrings.statusDeclined,
        fg: AppColors.error,
        bg: AppColors.errorLight,
      ),
      RequestStatus.cancelled => (
        label: AppStrings.statusCancelled,
        fg: AppColors.textMuted,
        bg: AppColors.surfaceMuted,
      ),
    };

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final s = statusStyle(status);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: s.bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        s.label,
        style: AppTextStyles.caption.copyWith(
          color: s.fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

String preferredTimeLabel(ServiceRequest r) => switch (r.preferredTime) {
  PreferredTime.asap => AppStrings.timeAsap,
  PreferredTime.today => AppStrings.timeToday,
  PreferredTime.scheduled =>
    (r.scheduleNote ?? '').isEmpty ? AppStrings.timeScheduled : r.scheduleNote!,
};

/// Request card for lists (Figma "طلباتي" and provider "الطلبات").
class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.request,
    required this.forProvider,
    required this.onTap,
    this.pendingSync = false,
  });

  final ServiceRequest request;

  /// Providers see the customer's problem and area; customers see the provider.
  final bool forProvider;
  final VoidCallback onTap;

  /// True while the request is saved on the phone but not yet on the server.
  final bool pendingSync;

  @override
  Widget build(BuildContext context) {
    final specialization =
        Specializations.byId(request.specializationId)?.name ?? '';
    final area =
        GazaLocations.areaById(request.governorateId, request.areaId)?.name ??
        '';

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                forProvider ? request.customerName : specialization,
                style: AppTextStyles.title,
              ),
              Text(
                forProvider
                    ? request.description
                    : request.providerName.isEmpty
                    ? request.description
                    : '${request.providerName} · ${request.description}',
                style: AppTextStyles.secondary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${preferredTimeLabel(request)} · $area',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  StatusPill(request.status),
                  if (pendingSync) ...[
                    const SizedBox(width: AppSpacing.sm),
                    const Icon(
                      Icons.cloud_upload_outlined,
                      size: 16,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 2),
                    Text(AppStrings.waitingSync, style: AppTextStyles.caption),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Vertical timeline used on the success and details screens (Figma).
class StepsTimeline extends StatelessWidget {
  const StepsTimeline({super.key, required this.steps, required this.current});

  final List<(String, String)> steps;

  /// Index of the current step; earlier steps show a check.
  final int current;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    _Circle(state: i < current ? 0 : (i == current ? 1 : 2)),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: i < current
                              ? AppColors.primary
                              : AppColors.divider,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].$1,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: i <= current
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: i <= current
                                ? AppColors.textPrimary
                                : AppColors.textMuted,
                          ),
                        ),
                        Text(steps[i].$2, style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Circle extends StatelessWidget {
  /// 0 = done (check), 1 = current (ring), 2 = next (empty).
  const _Circle({required this.state});

  final int state;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: state == 0 ? AppColors.primary : AppColors.surface,
        border: Border.all(
          color: state == 2 ? AppColors.inputBorder : AppColors.primary,
          width: 2,
        ),
      ),
      child: state == 0
          ? const Icon(Icons.check, size: 16, color: AppColors.onPrimary)
          : state == 1
          ? Center(
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }
}
