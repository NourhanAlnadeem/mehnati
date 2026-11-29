import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/photo_widgets.dart';
import '../../../core/widgets/picker_field.dart';
import '../../location/presentation/location_picker_screen.dart';
import '../../notifications/data/notification_repository.dart';
import '../../profile/domain/saved_address.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/specializations.dart';
import '../../providers/domain/provider_profile.dart';
import '../data/draft_store.dart';
import '../data/request_repository.dart';
import '../domain/service_request.dart';
import 'request_sent_screen.dart';

/// "طلب خدمة" (Figma Customer): who receives it, service type, problem,
/// location, preferred time, then "Send request" or "Save as draft".
///
/// Opened from a provider's page ([provider] set): the customer chooses
/// "this provider only" or "several providers".
/// Opened from the explore banner ([provider] null): always "several
/// providers", and the customer picks the service type.
class RequestFormScreen extends StatefulWidget {
  const RequestFormScreen({
    super.key,
    required this.customer,
    this.provider,
    this.draft,
    required this.requests,
    required this.notifications,
  });

  final UserProfile customer;
  final ProviderProfile? provider;

  /// A saved draft to continue (from "ما ينتظر الإرسال").
  final RequestDraft? draft;
  final RequestRepository requests;
  final NotificationRepository notifications;

  @override
  State<RequestFormScreen> createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends State<RequestFormScreen> {
  final _drafts = DraftStore();
  final _problem = TextEditingController();
  final _schedule = TextEditingController();
  late PickedLocation _location = PickedLocation(
    governorateId: widget.customer.governorateId,
    areaId: widget.customer.areaId,
    neighborhood: widget.customer.neighborhood,
    landmark: widget.customer.landmark,
  );
  PreferredTime _time = PreferredTime.asap;
  late bool _toSeveral = widget.provider == null;
  late String? _specializationId = widget.provider?.specializationId;
  String? _problemError;

  /// Photos of the problem (Figma «الصور»), up to 3, compressed.
  final List<Uint8List> _photos = [];
  String? _typeError;

  /// The neighborhood is needed so the provider can find the place
  /// («اجمع المعلومة عندما تحتاجها»: asked here, not at sign-up).
  String? _locationError;

  /// One draft per target, so two drafts never overwrite each other.
  String get _draftKey => widget.provider?.uid ?? 'broadcast';

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    final d = widget.draft ?? await _drafts.find(_draftKey);
    if (d == null || !mounted) return;
    setState(() {
      _problem.text = d.description;
      _schedule.text = d.scheduleNote;
      _time = PreferredTime.values.asNameMap()[d.preferredTime] ?? PreferredTime.asap;
      if (widget.provider != null) _toSeveral = d.toSeveral;
      _specializationId ??= d.specializationId;
    });
  }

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
    if (picked != null) {
      setState(() {
        _location = picked;
        _locationError = null;
      });
    }
  }

  Future<void> _saveDraft() async {
    await _drafts.save(
      RequestDraft(
        key: _draftKey,
        providerId: widget.provider?.uid,
        providerName: widget.provider?.name,
        specializationId: _specializationId,
        description: _problem.text.trim(),
        preferredTime: _time.name,
        scheduleNote: _schedule.text.trim(),
        toSeveral: _toSeveral,
        savedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(AppStrings.draftSavedAt)));
    Navigator.of(context).pop();
  }

  void _send() {
    final problem = _problem.text.trim();
    final specializationId = _specializationId;
    setState(() {
      _problemError = problem.length < 5 ? AppStrings.problemTooShort : null;
      _typeError = specializationId == null ? AppStrings.chooseServiceType : null;
      _locationError = (_location.neighborhood ?? '').trim().isEmpty
          ? AppStrings.neighborhoodRequired
          : null;
    });
    if (_problemError != null || specializationId == null || _locationError != null) return;

    final customer = widget.customer;
    final provider = widget.provider;
    final direct = !_toSeveral && provider != null;

    final id = widget.requests.create(
      ServiceRequest(
        id: '',
        mode: direct ? RequestMode.direct : RequestMode.broadcast,
        customerId: customer.uid,
        customerName: customer.name,
        providerId: direct ? provider.uid : '',
        providerName: direct ? provider.name : '',
        specializationId: specializationId,
        description: problem,
        governorateId: _location.governorateId,
        areaId: _location.areaId,
        preferredTime: _time,
        scheduleNote: _time == PreferredTime.scheduled ? _schedule.text.trim() : null,
        status: direct ? RequestStatus.pending : RequestStatus.open,
      ),
      customerPhone: customer.phone,
      neighborhood: _location.neighborhood,
      landmark: _location.landmark,
    );
    _drafts.remove(_draftKey);
    if (_photos.isNotEmpty) AppServices.photos.addRequestPhotos(id, _photos);

    final body = '${customer.name}: $problem';
    if (direct) {
      widget.notifications.send(
        toUid: provider.uid,
        fromUid: customer.uid,
        title: AppStrings.notifNewRequest,
        body: body,
        requestId: id,
      );
    } else {
      _notifyMatchingProviders(specializationId, id, body);
    }

    // Replace the form with the success screen, so "back" does not return
    // to a form that was already sent.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => RequestSentScreen(
          requestId: id,
          providerName: direct ? provider.name : null,
          requests: widget.requests,
          notifications: widget.notifications,
          viewer: customer,
        ),
      ),
    );
  }

  /// "Several providers": tells every available provider of this service
  /// who covers the area. `.first` takes the current list once (from the
  /// cache when offline; the notifications are sent when back online).
  Future<void> _notifyMatchingProviders(String specializationId, String id, String body) async {
    final providers = await AppServices.providers
        .watchProvidersFor(specializationId: specializationId, areaId: _location.areaId)
        .first;
    for (final p in providers.where((p) => p.isAvailable && p.uid != widget.customer.uid)) {
      widget.notifications.send(
        toUid: p.uid,
        fromUid: widget.customer.uid,
        title: AppStrings.notifNewRequest,
        body: body,
        requestId: id,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.requestFormTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  if (provider != null) ...[
                    const _Label(AppStrings.sendTo),
                    // IntrinsicHeight + stretch: both cards take the height
                    // of the taller one, so they always look like a pair.
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _ModeCard(
                              title: AppStrings.toThisProvider,
                              subtitle: provider.name,
                              selected: !_toSeveral,
                              onTap: () => setState(() => _toSeveral = false),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _ModeCard(
                              title: AppStrings.toSeveral,
                              subtitle: AppStrings.describeAndGetOffers,
                              selected: _toSeveral,
                              onTap: () => setState(() => _toSeveral = true),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  const _Label(AppStrings.serviceTypeLabel),
                  if (provider != null)
                    _ReadOnlyBox(Specializations.byId(provider.specializationId)?.name ?? '')
                  else ...[
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final s in Specializations.all)
                          _Pill(
                            label: s.name,
                            selected: _specializationId == s.id,
                            onTap: () => setState(() {
                              _specializationId = s.id;
                              _typeError = null;
                            }),
                          ),
                      ],
                    ),
                    if (_typeError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Text(
                          _typeError!,
                          style: AppTextStyles.caption.copyWith(color: AppColors.error),
                        ),
                      ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: AppStrings.problemLabel,
                    controller: _problem,
                    hint: AppStrings.problemHint,
                    errorText: _problemError,
                    maxLines: 4,
                    onChanged: (_) {
                      if (_problemError != null) {
                        setState(() => _problemError = null);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _Label(AppStrings.requestPhotos),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (var i = 0; i < _photos.length; i++)
                        PhotoThumb(
                          bytes: _photos[i],
                          onDelete: () => setState(() => _photos.removeAt(i)),
                        ),
                      if (_photos.length < 3)
                        AddPhotoTile(
                          label: AppStrings.addPhoto,
                          onTap: () async {
                            final bytes = await pickPhoto(context);
                            if (bytes != null) setState(() => _photos.add(bytes));
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _Label(AppStrings.requestLocationLabel),
                  PickerField(
                    text: _location.label,
                    hint: '',
                    error: _locationError,
                    onTap: _pickLocation,
                  ),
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
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      '${AppStrings.exactAddress}: ${AppStrings.addressAfterBooking}',
                      style: AppTextStyles.caption,
                    ),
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
              child: Column(
                children: [
                  AppButton(label: AppStrings.sendRequest, onPressed: _send),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: AppStrings.saveDraft,
                    variant: AppButtonVariant.secondary,
                    onPressed: _saveDraft,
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

/// "هذا الحرفي فقط" / "عدة حرفيين" (Figma: two cards, the chosen one teal).
class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: selected ? AppColors.surfaceMuted : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.inputBorder,
          width: selected ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
          Text(
            subtitle,
            style: AppTextStyles.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ),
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
