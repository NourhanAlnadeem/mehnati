import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../profile/domain/user_profile.dart';

/// "Choose your starting point" (Figma Common 5): two large cards.
///
/// One tap on a card is the choice: no extra "Continue" button,
/// as in Figma (fewer taps for a single, clear decision).
class ChooseRoleScreen extends StatelessWidget {
  const ChooseRoleScreen({super.key, required this.onContinue, this.selected});

  final ValueChanged<UserRole> onContinue;

  /// Highlights the previous choice when the user comes back.
  final UserRole? selected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.roleTitle),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text(AppStrings.roleSubtitle, style: AppTextStyles.secondary),
          const SizedBox(height: AppSpacing.lg),
          _RoleCard(
            icon: Icons.search,
            sideIcons: const [
              Icons.location_on_outlined,
              Icons.star_outline,
              Icons.chat_bubble_outline,
            ],
            title: AppStrings.roleCustomer,
            description: AppStrings.roleCustomerDesc,
            selected: selected == UserRole.customer,
            onTap: () => onContinue(UserRole.customer),
          ),
          const SizedBox(height: AppSpacing.lg),
          _RoleCard(
            icon: Icons.handyman_outlined,
            sideIcons: const [
              Icons.verified_user_outlined,
              Icons.work_outline,
              Icons.calendar_today_outlined,
            ],
            title: AppStrings.roleProvider,
            description: AppStrings.roleProviderDesc,
            selected: selected == UserRole.provider,
            onTap: () => onContinue(UserRole.provider),
          ),
        ],
      ),
    );
  }
}

/// Large card: illustration area on top, title and description below.
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.sideIcons,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final List<IconData> sideIcons;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.inputBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Illustration area.
              Container(
                height: 110,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: AppColors.onPrimary),
                    ),
                    PositionedDirectional(
                      top: 14,
                      end: 60,
                      child: _Dot(sideIcons[0]),
                    ),
                    PositionedDirectional(
                      top: 18,
                      start: 60,
                      child: _Dot(sideIcons[1]),
                    ),
                    PositionedDirectional(
                      bottom: 14,
                      start: 100,
                      child: _Dot(sideIcons[2]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.display),
                    Text(description, style: AppTextStyles.secondary),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 16, color: AppColors.primary),
    );
  }
}
