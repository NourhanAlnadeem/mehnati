import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../account/presentation/account_screen.dart';
import '../../auth/data/auth_service.dart';
import '../../explore/presentation/explore_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/provider_repository.dart';
import '../../providers/domain/provider_profile.dart';
import '../../providers/presentation/provider_card.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/requests_list_screen.dart';

/// The main screen after setup, with the bottom bar (Figma DS 07).
///
/// Customer: Explore · My requests · Notifications · Account
/// Provider: Requests · My work profile · Notifications · Account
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
  late final _unread = AppServices.notifications.watchUnreadCount(
    widget.profile.uid,
  );
  late final _myRequests = AppServices.requests.watchMine(
    widget.profile.uid,
    asProvider: widget.profile.role == UserRole.provider,
  );
  late final _openForMe = widget.provider == null
      ? Stream.value(const <ServiceRequest>[])
      : AppServices.requests.watchOpenFor(
          specializationId: widget.provider!.specializationId,
          areaIds: widget.provider!.coverageAreaIds,
        );

  @override
  Widget build(BuildContext context) {
    final isProvider = widget.profile.role == UserRole.provider;

    final requestsTab = RequestsListScreen(
      viewer: widget.profile,
      asProvider: isProvider,
      provider: widget.provider,
      requests: AppServices.requests,
      notifications: AppServices.notifications,
    );

    final pages = [
      if (isProvider)
        requestsTab
      else
        ExploreScreen(profile: widget.profile, providers: widget.providers),
      if (isProvider)
        _WorkProfileTab(provider: widget.provider!)
      else
        requestsTab,
      NotificationsScreen(
        viewer: widget.profile,
        notifications: AppServices.notifications,
        requests: AppServices.requests,
      ),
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
      bottomNavigationBar: StreamBuilder<int>(
        stream: _unread,
        builder: (context, unreadSnap) => StreamBuilder<List<ServiceRequest>>(
          stream: _openForMe,
          builder: (context, openSnap) => StreamBuilder<List<ServiceRequest>>(
            stream: _myRequests,
            builder: (context, reqSnap) {
              final unread = unreadSnap.data ?? 0;
              final mine = reqSnap.data ?? const <ServiceRequest>[];
              final mineIds = {for (final r in mine) r.id};
              // Provider: requests waiting for my offer.
              // Customer: finished work waiting for my confirmation.
              final newRequests = isProvider
                  ? mine.where((r) => r.isWaitingForOffers).length +
                        (openSnap.data ?? const <ServiceRequest>[])
                            .where((r) => !mineIds.contains(r.id))
                            .length
                  : mine.where((r) => r.status == RequestStatus.done).length;
              return NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() => _tab = i),
                backgroundColor: AppColors.surface,
                indicatorColor: AppColors.surfaceMuted,
                destinations: [
                  if (isProvider)
                    _destination(
                      Icons.inbox_outlined,
                      Icons.inbox,
                      AppStrings.providerRequestsTitle,
                      badge: newRequests,
                    )
                  else
                    _destination(
                      Icons.explore_outlined,
                      Icons.explore,
                      AppStrings.tabExplore,
                    ),
                  if (isProvider)
                    _destination(
                      Icons.work_outline,
                      Icons.work,
                      AppStrings.myWorkProfile,
                    )
                  else
                    _destination(
                      Icons.list_alt_outlined,
                      Icons.list_alt,
                      AppStrings.tabRequests,
                      badge: newRequests,
                    ),
                  _destination(
                    Icons.notifications_none,
                    Icons.notifications,
                    AppStrings.tabNotifications,
                    badge: unread,
                  ),
                  _destination(
                    Icons.person_outline,
                    Icons.person,
                    AppStrings.tabAccount,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// A tab icon with an optional red count badge (Figma DS 07).
  NavigationDestination _destination(
    IconData icon,
    IconData selected,
    String label, {
    int badge = 0,
  }) {
    Widget wrap(Widget child) => badge == 0
        ? child
        : Badge(
            label: Text('$badge'),
            backgroundColor: AppColors.error,
            child: child,
          );
    return NavigationDestination(
      icon: wrap(Icon(icon)),
      selectedIcon: wrap(Icon(selected, color: AppColors.primary)),
      label: label,
    );
  }
}

/// Provider's own public card, as customers see it.
class _WorkProfileTab extends StatelessWidget {
  const _WorkProfileTab({required this.provider});

  final ProviderProfile provider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.myWorkProfile)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [ProviderCard(provider: provider)],
      ),
    );
  }
}
