import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../account/presentation/account_screen.dart';
import '../../auth/data/auth_service.dart';
import '../../explore/presentation/explore_screen.dart';
import '../../profile/data/profile_repository.dart';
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
    required this.profiles,
    required this.authService,
    this.provider,
  });

  final UserProfile profile;

  /// Only for providers: their own work profile.
  final ProviderProfile? provider;
  final ProviderRepository providers;
  final ProfileRepository profiles;
  final AuthService authService;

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
      AccountScreen(
        profile: widget.profile,
        profiles: widget.profiles,
        authService: widget.authService,
      ),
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
          Text(
            AppStrings.requestsWillAppear,
            style: AppTextStyles.secondary,
            textAlign: TextAlign.center,
          ),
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
