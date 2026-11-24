import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../notifications/data/notification_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/domain/provider_profile.dart';
import '../../providers/presentation/provider_card.dart';
import '../data/request_repository.dart';
import '../domain/service_request.dart';
import 'request_details_screen.dart';
import 'request_widgets.dart';

/// Customer "طلباتي" (tabs: active / history) and provider "الطلبات"
/// (tabs: new requests / ongoing work), as in Figma.
class RequestsListScreen extends StatefulWidget {
  const RequestsListScreen({
    super.key,
    required this.viewer,
    required this.asProvider,
    required this.requests,
    required this.notifications,
    this.provider,
  });

  /// Only for providers: their work profile (for the availability switch).
  final ProviderProfile? provider;

  final UserProfile viewer;
  final bool asProvider;
  final RequestRepository requests;
  final NotificationRepository notifications;

  @override
  State<RequestsListScreen> createState() => _RequestsListScreenState();
}

class _RequestsListScreenState extends State<RequestsListScreen> {
  int _tab = 0;
  late final Stream<List<ServiceRequest>> _stream = widget.requests.watchMine(
    widget.viewer.uid,
    asProvider: widget.asProvider,
  );

  /// Which requests belong to the selected tab.
  bool _inTab(ServiceRequest r) {
    if (widget.asProvider) {
      return _tab == 0 ? r.status == RequestStatus.pending : r.status == RequestStatus.accepted;
    }
    return _tab == 0 ? r.isActive : !r.isActive;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.asProvider ? AppStrings.providerRequestsTitle : AppStrings.tabRequests),
        actions: [
          if (widget.asProvider)
            const Padding(
              padding: EdgeInsetsDirectional.only(end: AppSpacing.screenPadding),
              child: PillTag(AppStrings.providerMode),
            ),
        ],
      ),
      body: StreamBuilder<List<ServiceRequest>>(
        stream: _stream,
        builder: (context, snapshot) {
          final all = snapshot.data ?? const <ServiceRequest>[];
          final newCount = all.where((r) => r.status == RequestStatus.pending).length;
          final list = all.where(_inTab).toList();

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              // Figma provider home: «متاح لاستقبال الطلبات» switch.
              if (widget.asProvider && widget.provider != null) ...[
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      AppStrings.availableForRequests,
                      style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      widget.provider!.isAvailable
                          ? AppStrings.availableOn
                          : AppStrings.availableOff,
                      style: AppTextStyles.caption,
                    ),
                    value: widget.provider!.isAvailable,
                    activeThumbColor: AppColors.onPrimary,
                    activeTrackColor: AppColors.primary,
                    onChanged: (v) => AppServices.providers.setAvailability(widget.viewer.uid, v),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              _Segmented(
                labels: widget.asProvider
                    ? ['${AppStrings.tabNewRequests} ($newCount)', AppStrings.tabOngoing]
                    : const [AppStrings.tabActive, AppStrings.tabHistory],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (!snapshot.hasData)
                const Center(child: CircularProgressIndicator())
              else if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                  child: Text(
                    AppStrings.noRequests,
                    style: AppTextStyles.secondary,
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final r in list) ...[
                RequestCard(
                  request: r,
                  forProvider: widget.asProvider,
                  // No server time yet = still waiting to reach the server.
                  pendingSync: r.createdAt == null,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RequestDetailsScreen(
                        requestId: r.id,
                        viewer: widget.viewer,
                        requests: widget.requests,
                        notifications: widget.notifications,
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
    );
  }
}

/// Two-option switch (Figma: teal filled pill on a light track).
class _Segmented extends StatelessWidget {
  const _Segmented({required this.labels, required this.index, required this.onChanged});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: i == index ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(
                      color: i == index ? AppColors.onPrimary : AppColors.textPrimary,
                      fontWeight: i == index ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
