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
import '../../providers/data/specializations.dart';
import '../data/draft_store.dart';
import '../data/request_repository.dart';
import '../domain/service_request.dart';
import 'request_details_screen.dart';
import 'request_form_screen.dart';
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

  /// Providers also see open "several providers" requests of their
  /// specialization in their coverage areas.
  late final Stream<List<ServiceRequest>> _open =
      widget.asProvider && widget.provider != null
      ? widget.requests.watchOpenFor(
          specializationId: widget.provider!.specializationId,
          areaIds: widget.provider!.coverageAreaIds,
        )
      : Stream.value(const <ServiceRequest>[]);

  final _drafts = DraftStore();
  late Future<List<RequestDraft>> _draftList = _drafts.all();

  /// Which requests belong to the selected tab.
  bool _inTab(ServiceRequest r) {
    if (widget.asProvider) {
      return _tab == 0 ? r.isWaitingForOffers : r.isOngoing;
    }
    return _tab == 0 ? r.isActive : !r.isActive;
  }

  /// Continue a saved draft in the request form.
  Future<void> _openDraft(RequestDraft d) async {
    final provider = d.providerId == null
        ? null
        : await AppServices.providers.watchProvider(d.providerId!).first;
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RequestFormScreen(
          customer: widget.viewer,
          provider: provider,
          draft: d,
          requests: widget.requests,
          notifications: widget.notifications,
        ),
      ),
    );
    if (mounted) setState(() => _draftList = _drafts.all());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.asProvider
              ? AppStrings.providerRequestsTitle
              : AppStrings.tabRequests,
        ),
        actions: [
          if (widget.asProvider)
            const Padding(
              padding: EdgeInsetsDirectional.only(
                end: AppSpacing.screenPadding,
              ),
              child: PillTag(AppStrings.providerMode),
            ),
        ],
      ),
      body: StreamBuilder<List<ServiceRequest>>(
        stream: _open,
        builder: (context, openSnap) => StreamBuilder<List<ServiceRequest>>(
          stream: _stream,
          builder: (context, snapshot) {
            final mine = snapshot.data ?? const <ServiceRequest>[];
            // Mine first; an open request is added only if not already mine.
            final ids = {for (final r in mine) r.id};
            final all = [
              ...mine,
              for (final r in openSnap.data ?? const <ServiceRequest>[])
                if (!ids.contains(r.id) && r.customerId != widget.viewer.uid) r,
            ];
            final newCount = all.where((r) => r.isWaitingForOffers).length;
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
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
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
                      onChanged: (v) => AppServices.providers.setAvailability(
                        widget.viewer.uid,
                        v,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                _Segmented(
                  labels: widget.asProvider
                      ? [
                          '${AppStrings.tabNewRequests} ($newCount)',
                          AppStrings.tabOngoing,
                        ]
                      : const [AppStrings.tabActive, AppStrings.tabHistory],
                  index: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
                const SizedBox(height: AppSpacing.lg),
                // Figma «ما ينتظر الإرسال»: drafts saved on this phone.
                if (!widget.asProvider && _tab == 0)
                  FutureBuilder<List<RequestDraft>>(
                    future: _draftList,
                    builder: (context, snap) {
                      final drafts = snap.data ?? const <RequestDraft>[];
                      if (drafts.isEmpty) return const SizedBox.shrink();
                      return _DraftsBox(drafts: drafts, onOpen: _openDraft);
                    },
                  ),
                if (!snapshot.hasData)
                  const Center(child: CircularProgressIndicator())
                else if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xxl,
                    ),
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
      ),
    );
  }
}

/// Unsent drafts (Figma «ما ينتظر الإرسال · مسودة»).
class _DraftsBox extends StatelessWidget {
  const _DraftsBox({required this.drafts, required this.onOpen});

  final List<RequestDraft> drafts;
  final ValueChanged<RequestDraft> onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${AppStrings.drafts} (${drafts.length})',
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(AppStrings.draftsNote, style: AppTextStyles.caption),
          for (final d in drafts)
            Row(
              children: [
                Expanded(
                  child: Text(
                    [
                      Specializations.byId(d.specializationId)?.name ??
                          AppStrings.saveDraft,
                      if (d.providerName != null) d.providerName!,
                    ].join(' · '),
                    style: AppTextStyles.secondary,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: () => onOpen(d),
                  child: const Text(AppStrings.view),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Two-option switch (Figma: teal filled pill on a light track).
class _Segmented extends StatelessWidget {
  const _Segmented({
    required this.labels,
    required this.index,
    required this.onChanged,
  });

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
                      color: i == index
                          ? AppColors.onPrimary
                          : AppColors.textPrimary,
                      fontWeight: i == index
                          ? FontWeight.w700
                          : FontWeight.w400,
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
