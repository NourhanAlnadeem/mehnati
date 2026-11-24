import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/picker_field.dart';
import '../../auth/presentation/choose_role_screen.dart';
import '../../legal/data/legal_texts.dart';
import '../../location/presentation/location_picker_screen.dart';
import '../data/profile_repository.dart';
import '../domain/user_profile.dart';

/// First-time setup after sign-in, as in Figma:
/// 1. "اختر نقطة البداية" (Common 5) — tap a card.
/// 2. "أكمل ملفك الشخصي" (Customer 2) — name + location on ONE form.
///
/// Name and location are both "about you", so one short form is natural;
/// the location field opens the step-by-step picker.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    required this.uid,
    required this.phone,
    required this.repository,
  });

  final String uid;
  final String phone;
  final ProfileRepository repository;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  UserRole? _role;
  bool _roleChosen = false;

  final _nameController = TextEditingController();
  PickedLocation? _location;
  String? _nameError;
  String? _locationError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    // push returns a Future that completes with the value given to pop().
    final picked = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(initial: _location),
      ),
    );
    if (picked != null) {
      setState(() {
        _location = picked;
        _locationError = null;
      });
    }
  }

  void _save() {
    final name = _nameController.text.trim();
    setState(() {
      _nameError = name.length < 2 ? AppStrings.nameInvalid : null;
      _locationError = _location == null ? AppStrings.locationRequired : null;
    });
    if (_nameError != null || _locationError != null) return;

    widget.repository.createProfile(
      UserProfile(
        uid: widget.uid,
        phone: widget.phone,
        name: name,
        role: _role!,
        governorateId: _location!.governorateId,
        areaId: _location!.areaId,
        neighborhood: _location!.neighborhood,
        landmark: _location!.landmark,
        termsVersion: LegalTexts.version,
      ),
    );
    // AuthGate listens to the profile and moves on by itself.
  }

  @override
  Widget build(BuildContext context) {
    if (!_roleChosen) {
      return ChooseRoleScreen(
        selected: _role,
        onContinue: (role) => setState(() {
          _role = role;
          _roleChosen = true;
        }),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _roleChosen = false);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.completeProfileTitle),
          leading: BackButton(
            onPressed: () => setState(() => _roleChosen = false),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenPadding),
                  children: [
                    AppTextField(
                      label: AppStrings.nameLabel,
                      controller: _nameController,
                      hint: AppStrings.nameHint,
                      errorText: _nameError,
                      autofocus: true,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      AppStrings.locationLabel,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PickerField(
                      text: _location?.label,
                      hint: AppStrings.locationHint,
                      error: _locationError,
                      onTap: _pickLocation,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(AppStrings.locationHelp, style: AppTextStyles.caption),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                child: AppButton(
                  label: AppStrings.saveAndContinue,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
