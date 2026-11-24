import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/selection_tile.dart';
import '../../location/data/gaza_locations.dart';
import '../../profile/domain/user_profile.dart';
import '../data/provider_repository.dart';
import '../data/specializations.dart';
import '../domain/provider_profile.dart';

enum _Step { specialization, coverage, bio }

/// Work-profile setup for providers (Figma DS 06 + Location 78):
/// one specialization (radio) -> coverage areas (checkboxes) -> short bio.
class ProviderSetupFlow extends StatefulWidget {
  const ProviderSetupFlow({super.key, required this.profile, required this.repository});

  final UserProfile profile;
  final ProviderRepository repository;

  @override
  State<ProviderSetupFlow> createState() => _ProviderSetupFlowState();
}

class _ProviderSetupFlowState extends State<ProviderSetupFlow> {
  _Step _step = _Step.specialization;
  String? _specializationId;

  /// A Set cannot hold the same area twice, which fits multi-select.
  /// We start with the provider's own area already selected.
  late final Set<String> _coverage = {widget.profile.areaId};

  final _bioController = TextEditingController();

  @override
  void dispose() {
    _bioController.dispose();
    super.dispose();
  }

  void _goTo(_Step step) => setState(() => _step = step);

  void _save() {
    widget.repository.saveProvider(
      ProviderProfile(
        uid: widget.profile.uid,
        name: widget.profile.name,
        specializationId: _specializationId!,
        governorateId: widget.profile.governorateId,
        areaId: widget.profile.areaId,
        coverageAreaIds: _coverage.toList(),
        bio: _bioController.text.trim(),
      ),
    );
    // AuthGate listens to providers/{uid} and moves on by itself.
  }

  @override
  Widget build(BuildContext context) {
    final (String title, Widget body, Widget button) = switch (_step) {
      _Step.specialization => (
          AppStrings.specializationTitle,
          _specializationList(),
          AppButton(
            label: AppStrings.continueLabel,
            onPressed: _specializationId == null ? null : () => _goTo(_Step.coverage),
          ),
        ),
      _Step.coverage => (
          AppStrings.coverageTitle,
          _coverageList(),
          AppButton(
            label: AppStrings.continueLabel,
            onPressed: _coverage.isEmpty ? null : () => _goTo(_Step.bio),
          ),
        ),
      _Step.bio => (
          AppStrings.bioTitle,
          _bioForm(),
          AppButton(label: AppStrings.finishSetup, onPressed: _save),
        ),
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step != _Step.specialization) _goTo(_Step.values[_step.index - 1]);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          leading: _step == _Step.specialization
              ? null
              : BackButton(onPressed: () => _goTo(_Step.values[_step.index - 1])),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(child: body),
              Padding(padding: const EdgeInsets.all(AppSpacing.screenPadding), child: button),
            ],
          ),
        ),
      ),
    );
  }

  Widget _specializationList() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        Text(AppStrings.specializationSubtitle, style: AppTextStyles.secondary),
        const SizedBox(height: AppSpacing.lg),
        for (final s in Specializations.all) ...[
          SelectionTile(
            title: s.name,
            selected: _specializationId == s.id,
            onTap: () => setState(() => _specializationId = s.id),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _coverageList() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        Text(AppStrings.coverageSubtitle, style: AppTextStyles.secondary),
        // Areas grouped under their governorate.
        for (final g in GazaLocations.governorates) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(g.name, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          for (final a in g.areas) ...[
            SelectionTile(
              title: a.name,
              multiSelect: true,
              selected: _coverage.contains(a.id),
              onTap: () => setState(() {
                _coverage.contains(a.id) ? _coverage.remove(a.id) : _coverage.add(a.id);
              }),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ],
    );
  }

  Widget _bioForm() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        Text(AppStrings.bioSubtitle, style: AppTextStyles.secondary),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          label: AppStrings.bioLabel,
          controller: _bioController,
          hint: AppStrings.bioHint,
        ),
      ],
    );
  }
}
