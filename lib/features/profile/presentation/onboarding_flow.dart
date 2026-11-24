import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/selection_tile.dart';
import '../../auth/presentation/choose_role_screen.dart';
import '../../legal/data/legal_texts.dart';
import '../../location/data/gaza_locations.dart';
import '../data/profile_repository.dart';
import '../domain/user_profile.dart';

/// Steps of the first-time setup after sign-in.
enum _Step { role, name, governorate, area, neighborhood }

/// Collects role, name and location, then creates the profile.
///
/// All answers live in this one State object, and [_step] decides which
/// page to show. This is simpler than passing data between many routes.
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
  _Step _step = _Step.role;

  UserRole? _role;
  final _nameController = TextEditingController();
  final _neighborhoodController = TextEditingController();
  final _landmarkController = TextEditingController();
  String? _governorateId;
  String? _areaId;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _neighborhoodController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  void _goTo(_Step step) => setState(() {
        _error = null;
        _step = step;
      });

  void _back() => _goTo(_Step.values[_step.index - 1]);

  void _finish() {
    final neighborhood = _neighborhoodController.text.trim();
    if (neighborhood.isEmpty) {
      setState(() => _error = AppStrings.neighborhoodRequired);
      return;
    }
    widget.repository.createProfile(
      UserProfile(
        uid: widget.uid,
        phone: widget.phone,
        name: _nameController.text.trim(),
        role: _role!,
        governorateId: _governorateId!,
        areaId: _areaId!,
        neighborhood: neighborhood,
        landmark: _landmarkController.text.trim(),
        termsVersion: LegalTexts.version,
      ),
    );
    // No navigation here: AuthGate is listening to the profile and will
    // show the home screen as soon as the profile exists.
  }

  @override
  Widget build(BuildContext context) {
    if (_step == _Step.role) {
      return ChooseRoleScreen(
        onContinue: (role) {
          _role = role;
          _goTo(_Step.name);
        },
      );
    }

    // PopScope: the Android back button goes to the previous step
    // instead of closing the app.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_titleFor(_step)),
          leading: BackButton(onPressed: _back),
        ),
        body: SafeArea(child: _body()),
      ),
    );
  }

  String _titleFor(_Step step) => switch (step) {
        _Step.role => AppStrings.roleTitle,
        _Step.name => AppStrings.nameTitle,
        _Step.governorate => AppStrings.governorateTitle,
        _Step.area => AppStrings.areaTitle,
        _Step.neighborhood => AppStrings.neighborhoodTitle,
      };

  Widget _body() {
    switch (_step) {
      case _Step.role:
        return const SizedBox.shrink(); // handled in build()

      case _Step.name:
        return _Page(
          content: [
            AppTextField(
              label: AppStrings.nameLabel,
              controller: _nameController,
              hint: AppStrings.nameHint,
              errorText: _error,
              autofocus: true,
            ),
          ],
          button: AppButton(
            label: AppStrings.continueLabel,
            onPressed: () {
              final name = _nameController.text.trim();
              if (name.length < 2) {
                setState(() => _error = AppStrings.nameInvalid);
                return;
              }
              _goTo(_Step.governorate);
            },
          ),
        );

      case _Step.governorate:
        return _Page(
          subtitle: AppStrings.governorateSubtitle,
          content: [
            for (final g in GazaLocations.governorates) ...[
              SelectionTile(
                title: g.name,
                selected: _governorateId == g.id,
                onTap: () => setState(() {
                  // A new governorate means the old area is no longer valid.
                  if (_governorateId != g.id) _areaId = null;
                  _governorateId = g.id;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
          button: AppButton(
            label: AppStrings.continueLabel,
            onPressed: _governorateId == null ? null : () => _goTo(_Step.area),
          ),
        );

      case _Step.area:
        final governorate = GazaLocations.governorateById(_governorateId)!;
        return _Page(
          subtitle: governorate.name,
          content: [
            for (final a in governorate.areas) ...[
              SelectionTile(
                title: a.name,
                selected: _areaId == a.id,
                onTap: () => setState(() => _areaId = a.id),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
          button: AppButton(
            label: AppStrings.continueLabel,
            onPressed: _areaId == null ? null : () => _goTo(_Step.neighborhood),
          ),
        );

      case _Step.neighborhood:
        return _Page(
          subtitle: AppStrings.neighborhoodSubtitle,
          content: [
            AppTextField(
              label: AppStrings.neighborhoodLabel,
              controller: _neighborhoodController,
              hint: AppStrings.neighborhoodHint,
              errorText: _error,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: AppStrings.landmarkLabel,
              controller: _landmarkController,
              hint: AppStrings.landmarkHint,
            ),
          ],
          button: AppButton(label: AppStrings.finishSetup, onPressed: _finish),
        );
    }
  }
}

/// Common page layout: optional subtitle, content, and a bottom button.
class _Page extends StatelessWidget {
  const _Page({required this.content, required this.button, this.subtitle});

  final List<Widget> content;
  final Widget button;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              if (subtitle != null) ...[
                Text(subtitle!, style: AppTextStyles.secondary),
                const SizedBox(height: AppSpacing.lg),
              ],
              ...content,
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: button,
        ),
      ],
    );
  }
}
