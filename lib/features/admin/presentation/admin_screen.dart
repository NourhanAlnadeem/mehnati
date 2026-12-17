import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/photo_widgets.dart';
import '../../location/data/gaza_locations.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/specializations.dart';
import '../../providers/domain/provider_profile.dart';
import '../../reports/data/report_repository.dart';
import '../../reports/presentation/report_screens.dart';

/// «لوحة الإدارة»: approvals, reports and area coverage.
///
/// Figma planned a separate web panel. Building it inside the app reuses
/// the same login, rules and screens, and the admin can work from a phone.
/// It appears only for users listed in `admins/{uid}`.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key, required this.admin});

  final UserProfile admin;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.adminPanel),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: AppStrings.adminApprovals),
              Tab(text: AppStrings.adminReports),
              Tab(text: AppStrings.adminRegions),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _Approvals(admin: admin),
            _Reports(admin: admin),
            const _Regions(),
          ],
        ),
      ),
    );
  }
}

// ----- Approvals -----

class _Approvals extends StatelessWidget {
  const _Approvals({required this.admin});

  final UserProfile admin;

  Future<void> _reject(BuildContext context, ProviderProfile p) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${AppStrings.reject}: ${p.name}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 200,
          decoration: const InputDecoration(labelText: AppStrings.rejectReasonLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.back),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text(AppStrings.reject, style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    controller.dispose();
    // A reason is required: the provider must know what to fix.
    if (reason == null || reason.isEmpty) return;
    AppServices.admin.reject(p.uid, reason);
    AppServices.notifications.send(
      toUid: p.uid,
      fromUid: admin.uid,
      title: AppStrings.notifRejected,
      body: reason,
      requestId: '',
    );
  }

  void _approve(ProviderProfile p) {
    AppServices.admin.approve(p.uid);
    AppServices.notifications.send(
      toUid: p.uid,
      fromUid: admin.uid,
      title: AppStrings.notifApproved,
      body: Specializations.byId(p.specializationId)?.name ?? '',
      requestId: '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ProviderProfile>>(
      stream: AppServices.admin.watchAwaitingReview(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final list = snap.data!;
        if (list.isEmpty) {
          return Center(child: Text(AppStrings.noPendingProviders, style: AppTextStyles.secondary));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.betweenCards),
          itemBuilder: (context, i) {
            final p = list[i];
            final area = GazaLocations.areaById(p.governorateId, p.areaId)?.name ?? '';
            return _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: AppTextStyles.title),
                  Text(
                    [
                      Specializations.byId(p.specializationId)?.name ?? '',
                      area,
                      if (p.yearsExperience != null) '${p.yearsExperience} سنوات',
                    ].join(' · '),
                    style: AppTextStyles.caption,
                  ),
                  if ((p.bio ?? '').isNotEmpty) Text(p.bio!, style: AppTextStyles.secondary),
                  Text(
                    '${AppStrings.adminRegions}: ${p.coverageAreaIds.length}',
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  // ID photo: only admins (and the owner) can read it.
                  StreamBuilder(
                    stream: AppServices.photos.watchIdPhoto(p.uid),
                    builder: (context, snap) => snap.data == null
                        ? Text(AppStrings.noIdPhoto, style: AppTextStyles.caption)
                        : Row(
                            children: [
                              PhotoThumb(bytes: snap.data!, size: 64),
                              const SizedBox(width: AppSpacing.sm),
                              Text(AppStrings.viewId, style: AppTextStyles.caption),
                            ],
                          ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _approve(p),
                          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                          child: const Text(AppStrings.approve),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _reject(context, p),
                          style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                          child: const Text(AppStrings.reject),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ----- Reports -----

class _Reports extends StatelessWidget {
  const _Reports({required this.admin});

  final UserProfile admin;

  Future<void> _move(BuildContext context, Report r, ReportStatus to) async {
    String? note;
    if (to == ReportStatus.resolved) {
      final controller = TextEditingController();
      note = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text(AppStrings.markResolved),
          content: TextField(
            controller: controller,
            maxLength: 500,
            maxLines: 3,
            decoration: const InputDecoration(labelText: AppStrings.adminNoteLabel),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.back),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text(AppStrings.markResolved),
            ),
          ],
        ),
      );
      controller.dispose();
      if (note == null) return; // closed with «تراجع»
    }
    AppServices.reports.setStatus(r.id, to, adminNote: note);
    AppServices.notifications.send(
      toUid: r.reporterId,
      fromUid: admin.uid,
      title: AppStrings.notifReportUpdate,
      body: '${r.requestTitle} · ${reportStatusStyle(to).label}',
      requestId: r.requestId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Report>>(
      stream: AppServices.reports.watchAll(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        // Open reports first, resolved ones at the end.
        final list = [...snap.data!]
          ..sort(
            (a, b) =>
                (a.status == ReportStatus.resolved ? 1 : 0) -
                (b.status == ReportStatus.resolved ? 1 : 0),
          );
        if (list.isEmpty) {
          return Center(child: Text(AppStrings.noReports, style: AppTextStyles.secondary));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.betweenCards),
          itemBuilder: (context, i) {
            final r = list[i];
            return ReportCard(
              report: r,
              showReporter: true,
              footer: r.status == ReportStatus.resolved
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Row(
                        children: [
                          if (r.status == ReportStatus.received)
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _move(context, r, ReportStatus.reviewing),
                                child: const Text(AppStrings.markReviewing),
                              ),
                            ),
                          if (r.status == ReportStatus.received)
                            const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _move(context, r, ReportStatus.resolved),
                              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                              child: const Text(AppStrings.markResolved),
                            ),
                          ),
                        ],
                      ),
                    ),
            );
          },
        );
      },
    );
  }
}

// ----- Regions -----

/// Approved providers covering each area, so the admin sees the gaps.
class _Regions extends StatelessWidget {
  const _Regions();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ProviderProfile>>(
      stream: AppServices.admin.watchAllProviders(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final count = <String, int>{};
        for (final p in snap.data!.where((p) => p.isApproved)) {
          for (final a in p.coverageAreaIds) {
            count[a] = (count[a] ?? 0) + 1;
          }
        }
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            Text(AppStrings.regionsNote, style: AppTextStyles.caption),
            const SizedBox(height: AppSpacing.md),
            for (final g in GazaLocations.governorates) ...[
              // «شمال غزة · 2 من 5 مغطاة»: the gap is visible at a glance.
              Text.rich(
                TextSpan(
                  text: g.name,
                  style: AppTextStyles.title,
                  children: [
                    TextSpan(
                      text:
                          '  ·  ${g.areas.where((a) => (count[a.id] ?? 0) > 0).length} ${AppStrings.coveredOf} ${g.areas.length}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              _Card(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final a in g.areas)
                      ListTile(
                        dense: true,
                        title: Text(a.name, style: AppTextStyles.body),
                        trailing: _CoverageBadge(count[a.id] ?? 0),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(AppSpacing.cardPadding)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.divider),
      ),
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Number of approved providers in an area: red when there is none.
class _CoverageBadge extends StatelessWidget {
  const _CoverageBadge(this.n);

  final int n;

  @override
  Widget build(BuildContext context) {
    final empty = n == 0;
    final label = empty
        ? AppStrings.noneShort
        : n == 1
        ? AppStrings.oneProvider
        : n == 2
        ? AppStrings.twoProviders
        : '$n ${AppStrings.providersCount}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
      decoration: BoxDecoration(
        color: empty ? AppColors.errorLight : AppColors.infoLight,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: empty ? AppColors.error : AppColors.info,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
