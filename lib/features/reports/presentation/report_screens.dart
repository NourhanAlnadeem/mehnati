import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/specializations.dart';
import '../../requests/domain/service_request.dart';
import '../data/report_repository.dart';

/// Arabic label and colors of a report status (Figma pills).
({String label, Color fg, Color bg}) reportStatusStyle(ReportStatus s) => switch (s) {
  ReportStatus.received => (
    label: AppStrings.reportReceived,
    fg: AppColors.warning,
    bg: AppColors.warningLight,
  ),
  ReportStatus.reviewing => (
    label: AppStrings.reportReviewing,
    fg: AppColors.warning,
    bg: AppColors.warningLight,
  ),
  ReportStatus.resolved => (
    label: AppStrings.reportResolved,
    fg: AppColors.success,
    bg: AppColors.successLight,
  ),
};

/// «إبلاغ أو نزاع» (Figma Common): request, type, reason, details.
/// Opened from a request page, so the request is already known.
class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({
    super.key,
    required this.request,
    required this.viewer,
    this.initialType = ReportType.dispute,
    this.initialReason,
  });

  final ServiceRequest request;
  final UserProfile viewer;
  final ReportType initialType;
  final String? initialReason;

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  late ReportType _type = widget.initialType;
  late String? _reason = widget.initialReason;
  final _details = TextEditingController();
  String? _reasonError;
  String? _detailsError;

  String get _requestTitle {
    final r = widget.request;
    final spec = Specializations.byId(r.specializationId)?.name ?? '';
    return '${AppStrings.requestNo}${r.shortId} · $spec';
  }

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  void _send() {
    final details = _details.text.trim();
    setState(() {
      _reasonError = _reason == null ? AppStrings.chooseReason : null;
      _detailsError = details.length < 5 ? AppStrings.reportDetailsHint : null;
    });
    if (_reasonError != null || _detailsError != null) return;

    final r = widget.request;
    final me = widget.viewer.uid;
    AppServices.reports.send(
      Report(
        id: '',
        reporterId: me,
        reporterName: widget.viewer.name,
        requestId: r.id,
        requestTitle: _requestTitle,
        againstUid: me == r.customerId ? r.providerId : r.customerId,
        type: _type,
        reason: _reason!,
        details: details,
      ),
    );
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(AppStrings.reportSent)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.reportTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  _Label(AppStrings.reportRequest),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Text(_requestTitle, style: AppTextStyles.body),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _Label(AppStrings.reportType),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final t in ReportType.values)
                        ChoiceChip(
                          label: Text(t.label),
                          selected: _type == t,
                          shape: const StadiumBorder(),
                          onSelected: (_) => setState(() {
                            _type = t;
                            // A reason from another type no longer fits.
                            if (!t.reasons.contains(_reason)) _reason = null;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _Label(AppStrings.reportReason),
                  DropdownButtonFormField<String>(
                    // A new key resets the field when the type changes.
                    key: ValueKey(_type),
                    initialValue: _reason,
                    isExpanded: true,
                    hint: const Text(AppStrings.chooseReason),
                    decoration: InputDecoration(errorText: _reasonError),
                    items: [
                      for (final reason in _type.reasons)
                        DropdownMenuItem(value: reason, child: Text(reason)),
                    ],
                    onChanged: (v) => setState(() {
                      _reason = v;
                      _reasonError = null;
                    }),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: AppStrings.reportDetails,
                    controller: _details,
                    hint: AppStrings.reportDetailsHint,
                    errorText: _detailsError,
                    maxLines: 5,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.verified_user_outlined, color: AppColors.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(AppStrings.reportNote, style: AppTextStyles.secondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: AppButton(label: AppStrings.sendReport, onPressed: _send),
            ),
          ],
        ),
      ),
    );
  }
}

/// «بلاغاتي» (Figma Common).
class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key, required this.viewer});

  final UserProfile viewer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.myReports)),
      body: StreamBuilder<List<Report>>(
        stream: AppServices.reports.watchMine(viewer.uid),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                  child: Text(
                    AppStrings.noReports,
                    style: AppTextStyles.secondary,
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final r in list) ...[
                ReportCard(report: r),
                const SizedBox(height: AppSpacing.betweenCards),
              ],
              if (list.isNotEmpty) Text(AppStrings.reportStatesNote, style: AppTextStyles.caption),
            ],
          );
        },
      ),
    );
  }
}

/// One report: type · request, date, status, and the admin's note.
class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.report, this.showReporter = false, this.footer});

  final Report report;

  /// Admin list: also shows who reported.
  final bool showReporter;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final r = report;
    final style = reportStatusStyle(r.status);
    final date = r.createdAt;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${r.type.label} · ${r.requestTitle}', style: AppTextStyles.title),
          Text(
            [
              r.reason,
              if (showReporter) r.reporterName,
              if (date != null) '${date.day}/${date.month}/${date.year}',
            ].join(' · '),
            style: AppTextStyles.caption,
          ),
          if (showReporter) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(r.details, style: AppTextStyles.secondary),
          ],
          if ((r.adminNote ?? '').isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(r.adminNote!, style: AppTextStyles.body),
          ],
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
            decoration: BoxDecoration(
              color: style.bg,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              style.label,
              style: AppTextStyles.caption.copyWith(color: style.fg, fontWeight: FontWeight.w700),
            ),
          ),
          ?footer,
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(text, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
  );
}
