import 'package:flutter/material.dart';

import '../../../app/services.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/picker_field.dart';
import '../../location/presentation/location_picker_screen.dart';
import '../../notifications/data/notification_repository.dart';
import '../../profile/domain/saved_address.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/specializations.dart';
import '../../providers/domain/provider_profile.dart';
import '../data/request_repository.dart';
import '../domain/service_request.dart';
import 'request_sent_screen.dart';

/// "طلب خدمة" (Figma Customer): service type, problem, location,
/// preferred time, then "Send request".
///
/// Version 1 sends to THIS provider only. Postponed from Figma: photos
/// (need storage), "several providers" + offers, drafts.
class RequestFormScreen extends StatefulWidget {
  const RequestFormScreen({
    super.key,
    required this.customer,
    required this.provider,
    required this.requests,
    required this.notifications,
  });

  final UserProfile customer;
  final ProviderProfile provider;
  final RequestRepository requests;
  final NotificationRepository notifications;

  @override
  State<RequestFormScreen> createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends State<RequestFormScreen> {
  final _problem = TextEditingController();
  final _schedule = TextEditingController();
  late PickedLocation _location = PickedLocation(
    governorateId: widget.customer.governorateId,
    areaId: widget.customer.areaId,
    neighborhood: widget.customer.neighborhood,
    landmark: widget.customer.landmark,
  );
  PreferredTime _time = PreferredTime.asap;
  String? _problemError;

  @override
  void dispose() {
    _problem.dispose();
    _schedule.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final picked = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(builder: (_) => LocationPickerScreen(initial: _location)),
    );
    if (picked != null) setState(() => _location = picked);
  }

  void _send() {
    final problem = _problem.text.trim();
    if (problem.length < 5) {
      setState(() => _problemError = AppStrings.problemTooShort);
      return;
    }
    final customer = widget.customer;
    final provider = widget.provider;

    final id = widget.requests.create(
      ServiceRequest(
        id: '',
        customerId: customer.uid,
        customerName: customer.name,
        providerId: provider.uid,
        providerName: provider.name,
        specializationId: provider.specializationId,
        description: problem,
        governorateId: _location.governorateId,
        areaId: _location.areaId,
        neighborhood: _location.neighborhood,
        landmark: _location.landmark,
        preferredTime: _time,
        scheduleNote: _time == PreferredTime.scheduled ? _schedule.text.trim() : null,
        status: RequestStatus.pending,
      ),
      customerPhone: customer.phone,
    );

    widget.notifications.send(
      toUid: provider.uid,
      fromUid: customer.uid,
      title: AppStrings.notifNewRequest,
      body: '${customer.name}: $problem',
      requestId: id,
    );

    // Replace the form with the success screen, so "back" does not return
    // to a form that was already sent.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => RequestSentScreen(
          requestId: id,
          providerName: provider.name,
          requests: widget.requests,
          notifications: widget.notifications,
          viewer: customer,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final specialization = Specializations.byId(widget.provider.specializationId)?.name ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.requestFormTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  const _Label(AppStrings.serviceTypeLabel),
                  _ReadOnlyBox('$specialization · ${widget.provider.name}'),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: AppStrings.problemLabel,
                    controller: _problem,
                    hint: AppStrings.problemHint,
                    errorText: _problemError,
                    maxLines: 4,
                    onChanged: (_) {
                      if (_problemError != null) setState(() => _problemError = null);
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _Label(AppStrings.requestLocationLabel),
                  PickerField(text: _location.label, hint: '', onTap: _pickLocation),
                  // Saved addresses (from Account): one tap to reuse one.
                  StreamBuilder<List<SavedAddress>>(
                    stream: AppServices.profiles.watchAddresses(widget.customer.uid),
                    builder: (context, snap) {
                      final addresses = snap.data ?? const <SavedAddress>[];
                      if (addresses.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (final a in addresses)
                              ActionChip(
                                avatar: const Icon(Icons.bookmark_border, size: 18),
                                label: Text(a.label),
                                shape: const StadiumBorder(),
                                onPressed: () => setState(
                                  () => _location = PickedLocation(
                                    governorateId: a.governorateId,
                                    areaId: a.areaId,
                                    neighborhood: a.neighborhood,
                                    landmark: a.landmark,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _Label(AppStrings.preferredTimeLabel),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final (value, label) in const [
                        (PreferredTime.asap, AppStrings.timeAsap),
                        (PreferredTime.today, AppStrings.timeToday),
                        (PreferredTime.scheduled, AppStrings.timeScheduled),
                      ])
                        _Pill(
                          label: label,
                          selected: _time == value,
                          onTap: () => setState(() => _time = value),
                        ),
                    ],
                  ),
                  if (_time == PreferredTime.scheduled) ...[
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _schedule,
                      decoration: const InputDecoration(hintText: AppStrings.scheduleHint),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  // Figma's offline reassurance ("حُفظ تلقائيًا على جهازك").
                  Row(
                    children: [
                      const Icon(Icons.check, size: 18, color: AppColors.success),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          AppStrings.offlineSaveNote,
                          style: AppTextStyles.caption.copyWith(color: AppColors.success),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: AppButton(label: AppStrings.sendRequest, onPressed: _send),
            ),
          ],
        ),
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

class _ReadOnlyBox extends StatelessWidget {
  const _ReadOnlyBox(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Text(text, style: AppTextStyles.body),
  );
}

/// Choice pill (Figma: filled teal when selected).
class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadius.pill),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: selected ? AppColors.primary : AppColors.inputBorder),
      ),
      child: Text(
        label,
        style: AppTextStyles.body.copyWith(
          color: selected ? AppColors.onPrimary : AppColors.textPrimary,
        ),
      ),
    ),
  );
}
