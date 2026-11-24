import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../profile/domain/user_profile.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_details_screen.dart';
import '../../requests/presentation/request_widgets.dart';

/// Provider «الجدول»: booked work grouped by stage, so the provider sees
/// what is happening now, what is booked next, and what waits for the
/// customer's confirmation.
///
/// Requests store a preferred time («في أقرب وقت / اليوم / موعد»), not an
/// exact clock time, so the schedule is grouped by stage, not by hour.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key, required this.viewer, required this.myRequests});

  final UserProfile viewer;
  final Stream<List<ServiceRequest>> myRequests;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabSchedule)),
      body: StreamBuilder<List<ServiceRequest>>(
        stream: myRequests,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final all = snap.data!;
          final weekAgo = DateTime.now().subtract(const Duration(days: 7));
          final sections = [
            (
              AppStrings.scheduleNow,
              all
                  .where(
                    (r) =>
                        r.status == RequestStatus.onTheWay || r.status == RequestStatus.inProgress,
                  )
                  .toList(),
            ),
            (
              AppStrings.scheduleBooked,
              all.where((r) => r.status == RequestStatus.confirmed).toList(),
            ),
            (
              AppStrings.scheduleAwaiting,
              all.where((r) => r.status == RequestStatus.done).toList(),
            ),
            (
              AppStrings.scheduleDone,
              all
                  .where(
                    (r) =>
                        r.status == RequestStatus.completed &&
                        (r.updatedAt ?? DateTime.now()).isAfter(weekAgo),
                  )
                  .toList(),
            ),
          ];
          if (sections.every((s) => s.$2.isEmpty)) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  AppStrings.noSchedule,
                  style: AppTextStyles.secondary,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              for (final (title, list) in sections)
                if (list.isNotEmpty) ...[
                  Text('$title (${list.length})', style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.sm),
                  for (final r in list) ...[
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
                  const SizedBox(height: AppSpacing.md),
                ],
            ],
          );
        },
      ),
    );
  }
}
