import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/selection_tile.dart';
import '../../auth/presentation/choose_role_screen.dart';
import '../../legal/data/legal_texts.dart';
import '../../location/data/gaza_locations.dart';
import '../data/profile_repository.dart';
import '../domain/user_profile.dart';

/// Steps of the first-time setup after sign-in.
///
/// Only 3 steps: we ask for the minimum needed to show nearby providers.
/// The exact neighborhood is asked later, when the user sends a request
/// ("collect only what you need, when you need it").
enum _Step { roleAndName, governorate, area }

/// Collects role, name, governorate and area, then creates the profile.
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
  _Step _step = _Step.roleAndName;

  UserRole? _role;
  String _name = '';
  String? _governorateId;
  String? _areaId;

  void _goTo(_Step step) => setState(() => _step = step);

  void _back() => _goTo(_Step.values[_step.index - 1]);

  void _finish() {
    widget.repository.createProfile(
      UserProfile(
        uid: widget.uid,
        phone: widget.phone,
        name: _name,
        role: _role!,
        governorateId: _governorateId!,
        areaId: _areaId!,
        termsVersion: LegalTexts.version,
      ),
    );
    // No navigation here: AuthGate is listening to the profile and will
    // show the home screen as soon as the profile exists.
  }

  @override
  Widget build(BuildContext context) {
    if (_step == _Step.roleAndName) {
      return ChooseRoleScreen(
        initialName: _name, // keep the name if the user comes back
        onContinue: (role, name) {
          _role = role;
          _name = name;
          _goTo(_Step.governorate);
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
          title: Text(_step == _Step.governorate ? AppStrings.governorateTitle : AppStrings.areaTitle),
          leading: BackButton(onPressed: _back),
        ),
        body: SafeArea(child: _step == _Step.governorate ? _governoratePage() : _areaPage()),
      ),
    );
  }

  Widget _governoratePage() {
    return _Page(
      subtitle: AppStrings.governorateSubtitle,
      button: AppButton(
        label: AppStrings.continueLabel,
        onPressed: _governorateId == null ? null : () => _goTo(_Step.area),
      ),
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
    );
  }

  Widget _areaPage() {
    final governorate = GazaLocations.governorateById(_governorateId)!;
    return _Page(
      subtitle: governorate.name,
      button: AppButton(
        label: AppStrings.finishSetup,
        onPressed: _areaId == null ? null : _finish,
      ),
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
    );
  }
}

/// Common page layout: optional subtitle, scrolling content, bottom button.
class _Page extends StatelessWidget {
  const _Page({required this.button, required this.content, this.subtitle});

  final Widget button;
  final List<Widget> content;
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
