import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/phone_number.dart';
import '../../../core/widgets/app_button.dart';
import '../../location/data/gaza_locations.dart';
import '../../notifications/data/notification_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/specializations.dart';
import '../../reviews/presentation/rate_screen.dart';
import '../data/request_repository.dart';
import '../domain/service_request.dart';
import 'request_widgets.dart';

/// One request, for the customer or the provider (the same screen, with
/// different buttons depending on who is looking and on the status).
class RequestDetailsScreen extends StatelessWidget {
  const RequestDetailsScreen({
    super.key,
    required this.requestId,
    required this.viewer,
    required this.requests,
    required this.notifications,
  });

  final String requestId;
  final UserProfile viewer;
  final RequestRepository requests;
  final NotificationRepository notifications;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.requestDetailsTitle)),
      body: StreamBuilder<ServiceRequest?>(
        stream: requests.watch(requestId),
        builder: (context, snapshot) {
          final r = snapshot.data;
          if (r == null) return const Center(child: CircularProgressIndicator());
          final isProvider = viewer.uid == r.providerId;
          return _Body(
            request: r,
            isProvider: isProvider,
            viewer: viewer,
            requests: requests,
            notifications: notifications,
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.request,
    required this.isProvider,
    required this.viewer,
    required this.requests,
    required this.notifications,
  });

  final ServiceRequest request;
  final bool isProvider;
  final UserProfile viewer;
  final RequestRepository requests;
  final NotificationRepository notifications;

  /// Changes the status and tells the other party.
  void _move(RequestStatus to, String title) {
    requests.setStatus(request.id, to);
    if (to == RequestStatus.accepted) requests.shareProviderPhone(request.id, viewer.phone);
    notifications.send(
      toUid: isProvider ? request.customerId : request.providerId,
      fromUid: viewer.uid,
      title: title,
      body: Specializations.byId(request.specializationId)?.name ?? '',
      requestId: request.id,
    );
  }

  int get _timelineStep => switch (request.status) {
    RequestStatus.pending => 0,
    RequestStatus.accepted => 1,
    RequestStatus.completed => 3,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final r = request;
    final specialization = Specializations.byId(r.specializationId)?.name ?? '';
    final governorate = GazaLocations.governorateById(r.governorateId)?.name ?? '';
    final area = GazaLocations.areaById(r.governorateId, r.areaId)?.name ?? '';
    final place = [
      if ((r.neighborhood ?? '').isNotEmpty) r.neighborhood!,
      '$area، $governorate',
      if ((r.landmark ?? '').isNotEmpty) r.landmark!,
    ].join(' · ');
    final finished = r.status == RequestStatus.declined || r.status == RequestStatus.cancelled;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        Row(
          children: [
            Expanded(child: Text(specialization, style: AppTextStyles.headline)),
            StatusPill(r.status),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _Info(
          isProvider ? AppStrings.customerLabel : AppStrings.providerLabel,
          isProvider ? r.customerName : r.providerName,
        ),
        _Info(AppStrings.problemLabel, r.description),
        _Info(AppStrings.requestLocationLabel, place),
        _Info(AppStrings.preferredTimeLabel, preferredTimeLabel(r)),

        // Phone: shown only after acceptance.
        // Two locks: the server rules refuse to send it before acceptance,
        // AND the screen does not even ask for it before acceptance.
        // The second lock matters when two accounts use the same phone:
        // Firestore's local cache may still hold the number written by the
        // other account, and the server's refusal does not erase that copy.
        const SizedBox(height: AppSpacing.sm),
        Text(AppStrings.contactPhone, style: AppTextStyles.caption),
        StreamBuilder<String?>(
          stream: (r.status == RequestStatus.accepted || r.status == RequestStatus.completed)
              ? requests.watchContactPhone(r.id, ofProvider: !isProvider)
              : Stream<String?>.value(null),
          builder: (context, snap) {
            final phone = snap.data;
            if (phone == null) {
              return Text(AppStrings.phoneAfterAccept, style: AppTextStyles.secondary);
            }
            return InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: phone));
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text(AppStrings.copied)));
              },
              child: Row(
                children: [
                  Text(
                    PhoneNumber.format(phone),
                    style: AppTextStyles.title.copyWith(color: AppColors.primary),
                    textDirection: TextDirection.ltr,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Icon(Icons.copy, size: 18, color: AppColors.primary),
                ],
              ),
            );
          },
        ),

        if (!finished) ...[
          const SizedBox(height: AppSpacing.xl),
          StepsTimeline(
            current: _timelineStep,
            steps: const [
              (AppStrings.next1Title, AppStrings.next1Body),
              (AppStrings.next2Title, AppStrings.next2Body),
              (AppStrings.next3Title, AppStrings.next3Body),
            ],
          ),
        ],

        const SizedBox(height: AppSpacing.lg),
        ..._actions(context),
      ],
    );
  }

  /// Buttons allowed for this viewer and status (the rules enforce the same).
  List<Widget> _actions(BuildContext context) {
    final r = request;
    if (isProvider && r.status == RequestStatus.pending) {
      return [
        AppButton(
          label: AppStrings.accept,
          onPressed: () => _move(RequestStatus.accepted, AppStrings.notifAccepted),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: AppStrings.decline,
          variant: AppButtonVariant.danger,
          onPressed: () => _move(RequestStatus.declined, AppStrings.notifDeclined),
        ),
      ];
    }
    if (isProvider && r.status == RequestStatus.accepted) {
      return [
        AppButton(
          label: AppStrings.markCompleted,
          onPressed: () => _move(RequestStatus.completed, AppStrings.notifCompleted),
        ),
      ];
    }
    if (!isProvider && r.status == RequestStatus.pending) {
      return [
        AppButton(
          label: AppStrings.cancelRequest,
          variant: AppButtonVariant.danger,
          onPressed: () => _move(RequestStatus.cancelled, AppStrings.notifCancelled),
        ),
      ];
    }
    if (!isProvider && r.status == RequestStatus.completed) {
      // Rate once: the button disappears after the review exists.
      return [
        StreamBuilder<bool>(
          stream: AppServices.reviews.watchExists(r.id),
          builder: (context, snap) {
            if (snap.data != false) return const SizedBox.shrink();
            return AppButton(
              label: 'قيّم الحرفي',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RateScreen(request: r, customer: viewer),
                ),
              ),
            );
          },
        ),
      ];
    }
    return const [];
  }
}

class _Info extends StatelessWidget {
  const _Info(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        Text(value, style: AppTextStyles.body),
      ],
    ),
  );
}
