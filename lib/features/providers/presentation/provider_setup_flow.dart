import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/arabic_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/photo_widgets.dart';
import '../../../core/widgets/picker_field.dart';
import '../../../core/widgets/selection_tile.dart';
import '../../location/data/gaza_locations.dart';
import '../../profile/domain/user_profile.dart';
import '../data/provider_repository.dart';
import '../data/specializations.dart';
import '../domain/provider_profile.dart';
import 'provider_card.dart';

/// "إكمال ملف المزوّد" (Figma Provider 1) as ONE form:
/// specialization (one only), years of experience, coverage areas, bio.
///
/// After saving, the profile waits for the admin's review (Figma
/// «إرسال للمراجعة»). A rejected provider comes back here with [existing]
/// to fix the profile and send it again.
class ProviderSetupFlow extends StatefulWidget {
  const ProviderSetupFlow({
    super.key,
    required this.profile,
    required this.repository,
    this.existing,
  });

  final UserProfile profile;

  /// The rejected profile being corrected (null for a new provider).
  final ProviderProfile? existing;
  final ProviderRepository repository;

  @override
  State<ProviderSetupFlow> createState() => _ProviderSetupFlowState();
}

class _ProviderSetupFlowState extends State<ProviderSetupFlow> {
  late String? _specializationId = widget.existing?.specializationId;

  /// Starts with the provider's own area already selected.
  late Set<String> _coverage = widget.existing?.coverageAreaIds.toSet() ?? {widget.profile.areaId};
  late final _years = TextEditingController(text: widget.existing?.yearsExperience?.toString());
  late final _bio = TextEditingController(text: widget.existing?.bio);
  bool _showErrors = false;

  /// ID photo for the admin review (Figma «صورة الهوية»).
  Uint8List? _idPhoto;

  /// A new provider must add it; a resubmitted profile already has one.
  bool get _needsId => widget.existing == null && _idPhoto == null;

  @override
  void dispose() {
    _years.dispose();
    _bio.dispose();
    super.dispose();
  }

  /// Bottom sheet with the specializations (single choice).
  Future<void> _pickSpecialization() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            for (final s in Specializations.all) ...[
              SelectionTile(
                title: s.name,
                selected: _specializationId == s.id,
                onTap: () => Navigator.of(context).pop(s.id),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _specializationId = picked);
  }

  Future<void> _pickCoverage() async {
    final picked = await Navigator.of(context).push<Set<String>>(
      MaterialPageRoute(builder: (_) => _CoveragePickerScreen(initial: _coverage)),
    );
    if (picked != null) setState(() => _coverage = picked);
  }

  String? _coverageLabel() {
    if (_coverage.isEmpty) return null;
    final names = <String>[];
    for (final g in GazaLocations.governorates) {
      for (final a in g.areas) {
        if (_coverage.contains(a.id)) names.add(a.name);
      }
    }
    return names.join('، ');
  }

  void _save() {
    setState(() => _showErrors = true);
    if (_specializationId == null || _coverage.isEmpty || _needsId) return;
    if (_idPhoto != null) AppServices.photos.setIdPhoto(widget.profile.uid, _idPhoto!);

    widget.repository.saveProvider(
      ProviderProfile(
        uid: widget.profile.uid,
        name: widget.profile.name,
        specializationId: _specializationId!,
        governorateId: widget.profile.governorateId,
        areaId: widget.profile.areaId,
        coverageAreaIds: _coverage.toList(),
        bio: _bio.text.trim(),
        yearsExperience: int.tryParse(_years.text.trim()),
        // Keep what the provider cannot change themselves.
        isAvailable: widget.existing?.isAvailable ?? true,
        ratingAverage: widget.existing?.ratingAverage ?? 0,
        ratingCount: widget.existing?.ratingCount ?? 0,
        verificationStatus: VerificationStatus.pending,
      ),
    );
    if (widget.existing != null && mounted) Navigator.of(context).pop();
    // AuthGate listens to providers/{uid} and moves on by itself.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.providerSetupTitle),
        // Editing a rejected profile was opened with push: normal back arrow.
        automaticallyImplyLeading: widget.existing != null,
        actions: [
          const Padding(
            padding: EdgeInsetsDirectional.only(end: AppSpacing.sm),
            child: Center(child: PillTag(AppStrings.providerMode)),
          ),
          // A new provider must never be stuck here (design principle:
          // always a way out). AuthGate reacts to the role change or sign-out.
          if (widget.existing == null)
            PopupMenuButton<String>(
              onSelected: (choice) {
                if (choice == 'customer') {
                  AppServices.profiles.switchRole(widget.profile.uid, UserRole.customer);
                } else {
                  AppServices.auth.signOut();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'customer', child: Text(AppStrings.switchToCustomer)),
                PopupMenuItem(value: 'signOut', child: Text(AppStrings.signOut)),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  _Label(AppStrings.specializationLabel),
                  PickerField(
                    text: Specializations.byId(_specializationId)?.name,
                    hint: AppStrings.specializationHint,
                    error: _showErrors && _specializationId == null
                        ? AppStrings.requiredField
                        : null,
                    onTap: _pickSpecialization,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: AppStrings.experienceLabel,
                    controller: _years,
                    hint: AppStrings.experienceHint,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _Label(AppStrings.coverageLabel),
                  PickerField(
                    text: _coverageLabel(),
                    hint: AppStrings.coverageHint,
                    error: _showErrors && _coverage.isEmpty ? AppStrings.requiredField : null,
                    onTap: _pickCoverage,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: AppStrings.bioLabel,
                    controller: _bio,
                    hint: AppStrings.bioHint,
                    maxLines: 4,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    AppStrings.idPhoto,
                    style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(AppStrings.idPhotoNote, style: AppTextStyles.caption),
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _idPhoto == null
                        ? AddPhotoTile(
                            label: AppStrings.uploadId,
                            onTap: () async {
                              final bytes = await pickPhoto(context);
                              if (bytes != null) setState(() => _idPhoto = bytes);
                            },
                          )
                        : PhotoThumb(
                            bytes: _idPhoto!,
                            onDelete: () => setState(() => _idPhoto = null),
                          ),
                  ),
                  if (_showErrors && _needsId)
                    Text(
                      AppStrings.requiredField,
                      style: AppTextStyles.caption.copyWith(color: AppColors.error),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  // Figma: tells the provider about the review before sending.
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
                          child: Text(AppStrings.reviewNote, style: AppTextStyles.secondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: AppButton(label: AppStrings.sendForReview, onPressed: _save),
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
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(text, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
    );
  }
}

/// Multi-select of coverage areas, grouped by governorate, with search.
class _CoveragePickerScreen extends StatefulWidget {
  const _CoveragePickerScreen({required this.initial});

  final Set<String> initial;

  @override
  State<_CoveragePickerScreen> createState() => _CoveragePickerScreenState();
}

class _CoveragePickerScreenState extends State<_CoveragePickerScreen> {
  late final Set<String> _selected = {...widget.initial};
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.coverageTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: AppStrings.areaSearchHint,
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  for (final g in GazaLocations.governorates)
                    if (g.areas.any((a) => arabicContains(a.name, _search.text))) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Text(g.name, style: AppTextStyles.title),
                      const SizedBox(height: AppSpacing.sm),
                      for (final a in g.areas.where(
                        (a) => arabicContains(a.name, _search.text),
                      )) ...[
                        SelectionTile(
                          title: a.name,
                          multiSelect: true,
                          selected: _selected.contains(a.id),
                          onTap: () => setState(() {
                            _selected.contains(a.id) ? _selected.remove(a.id) : _selected.add(a.id);
                          }),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: AppButton(
                label: '${AppStrings.done} (${_selected.length})',
                onPressed: _selected.isEmpty ? null : () => Navigator.of(context).pop(_selected),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
