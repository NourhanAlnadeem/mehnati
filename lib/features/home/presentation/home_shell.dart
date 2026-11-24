import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/phone_number.dart';
import '../../../core/widgets/app_button.dart';
import '../../explore/presentation/explore_screen.dart';
import '../../legal/data/legal_texts.dart';
import '../../legal/presentation/legal_page_screen.dart';
import '../../location/data/gaza_locations.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/provider_repository.dart';
import '../../providers/domain/provider_profile.dart';
import '../../providers/presentation/provider_card.dart';

/// The main screen after setup, with the bottom bar (Figma DS 07):
/// Explore / My requests / Notifications / Account.
/// («الرسائل» is left out in version 1 because chat is postponed.)
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.profile,
    required this.providers,
    required this.onSignOut,
    this.provider,
  });

  final UserProfile profile;

  /// Only for providers: their own work profile.
  final ProviderProfile? provider;
  final ProviderRepository providers;
  final VoidCallback onSignOut;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final isProvider = widget.profile.role == UserRole.provider;

    final pages = [
      isProvider
          ? _ProviderHome(provider: widget.provider!)
          : ExploreScreen(profile: widget.profile, providers: widget.providers),
      const _ComingSoon(title: AppStrings.tabRequests),
      const _ComingSoon(title: AppStrings.tabNotifications),
      _AccountScreen(profile: widget.profile, onSignOut: widget.onSignOut),
    ];

    return Scaffold(
      // IndexedStack keeps every tab alive, so switching tabs does not
      // reload data (important with a slow connection).
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.surfaceMuted,
        destinations: [
          NavigationDestination(
            icon: Icon(isProvider ? Icons.work_outline : Icons.explore_outlined),
            selectedIcon: Icon(isProvider ? Icons.work : Icons.explore, color: AppColors.primary),
            label: isProvider ? AppStrings.myWorkProfile : AppStrings.tabExplore,
          ),
          const NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt, color: AppColors.primary),
            label: AppStrings.tabRequests,
          ),
          const NavigationDestination(
            icon: Icon(Icons.notifications_none),
            selectedIcon: Icon(Icons.notifications, color: AppColors.primary),
            label: AppStrings.tabNotifications,
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.primary),
            label: AppStrings.tabAccount,
          ),
        ],
      ),
    );
  }
}

class _ProviderHome extends StatelessWidget {
  const _ProviderHome({required this.provider});

  final ProviderProfile provider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.myWorkProfile)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          ProviderCard(provider: provider),
          const SizedBox(height: AppSpacing.xl),
          Text(AppStrings.requestsWillAppear,
              style: AppTextStyles.secondary, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(AppStrings.comingSoon, style: AppTextStyles.secondary)),
    );
  }
}

class _AccountScreen extends StatelessWidget {
  const _AccountScreen({required this.profile, required this.onSignOut});

  final UserProfile profile;
  final VoidCallback onSignOut;

  void _open(BuildContext context, LegalDocument document) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LegalPageScreen(document: document)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roleText =
        profile.role == UserRole.customer ? AppStrings.roleCustomer : AppStrings.roleProvider;
    final governorate = GazaLocations.governorateById(profile.governorateId)?.name ?? '';
    final area = GazaLocations.areaById(profile.governorateId, profile.areaId)?.name ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabAccount)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text(profile.name, style: AppTextStyles.headline),
          Text(roleText, style: AppTextStyles.secondary),
          const SizedBox(height: AppSpacing.sm),
          Text('$governorate · $area', style: AppTextStyles.body),
          Text(
            PhoneNumber.format(profile.phone),
            style: AppTextStyles.body,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: AppSpacing.xl),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(LegalTexts.terms.title, style: AppTextStyles.body),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => _open(context, LegalTexts.terms),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(LegalTexts.privacy.title, style: AppTextStyles.body),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => _open(context, LegalTexts.privacy),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: AppStrings.signOut,
            variant: AppButtonVariant.danger,
            onPressed: onSignOut,
          ),
        ],
      ),
    );
  }
}
