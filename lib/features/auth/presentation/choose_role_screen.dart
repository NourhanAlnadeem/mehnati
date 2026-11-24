import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../profile/domain/user_profile.dart';

/// "Choose your starting point" (Figma Common 5) + the user's name.
///
/// The name was a separate screen; it is merged here so sign-up has
/// fewer steps (fewer steps = fewer people giving up).
class ChooseRoleScreen extends StatefulWidget {
  const ChooseRoleScreen({super.key, required this.onContinue, this.initialName = ''});

  final void Function(UserRole role, String name) onContinue;
  final String initialName;

  @override
  State<ChooseRoleScreen> createState() => _ChooseRoleScreenState();
}

class _ChooseRoleScreenState extends State<ChooseRoleScreen> {
  UserRole? _selected;
  late final _nameController = TextEditingController(text: widget.initialName);
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _continue() {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      setState(() => _nameError = AppStrings.nameInvalid);
      return;
    }
    widget.onContinue(_selected!, name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            const SizedBox(height: AppSpacing.xl),
            Text(AppStrings.roleTitle, style: AppTextStyles.headline),
            const SizedBox(height: AppSpacing.xs),
            Text(AppStrings.roleSubtitle, style: AppTextStyles.secondary),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              label: AppStrings.nameLabel,
              controller: _nameController,
              hint: AppStrings.nameHint,
              errorText: _nameError,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            _RoleCard(
              icon: Icons.search,
              title: AppStrings.roleCustomer,
              description: AppStrings.roleCustomerDesc,
              selected: _selected == UserRole.customer,
              onTap: () => setState(() => _selected = UserRole.customer),
            ),
            const SizedBox(height: AppSpacing.betweenCards),
            _RoleCard(
              icon: Icons.handyman_outlined,
              title: AppStrings.roleProvider,
              description: AppStrings.roleProviderDesc,
              selected: _selected == UserRole.provider,
              onTap: () => setState(() => _selected = UserRole.provider),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: AppStrings.continueLabel,
              // Disabled until the user picks a role.
              onPressed: _selected == null ? null : _continue,
            ),
          ],
        ),
      ),
    );
  }
}

/// A selectable card: teal 2px border when selected (Figma DS 06).
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceMuted : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.surfaceMuted,
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.title),
                  Text(description, style: AppTextStyles.secondary),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.primary : AppColors.inputBorder,
            ),
          ],
        ),
      ),
    );
  }
}
