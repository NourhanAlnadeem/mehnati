import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../account/presentation/account_screen.dart';
import '../../auth/data/auth_service.dart';
import '../../chat/presentation/conversations_screen.dart';
import '../../explore/presentation/explore_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../provider_home/presentation/provider_home_screen.dart';
import '../../provider_home/presentation/schedule_screen.dart';
import '../../providers/data/provider_repository.dart';
import '../../providers/domain/provider_profile.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/requests_list_screen.dart';

/// The main screen after setup, with the bottom bar (Figma DS 07).
///
/// Customer: Explore · My requests · Messages · Notifications · Account
/// Provider: Requests (home) · Schedule · Messages · Notifications · Account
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
  bool get _isProvider => widget.profile.role == UserRole.provider;

  late final _unread = AppServices.notifications.watchUnreadCount(widget.profile.uid);

  /// Each screen gets its own stream of the same query. Firestore notices
  /// identical queries and reads the data only once for all of them.
  Stream<List<ServiceRequest>> _mine() =>
      AppServices.requests.watchMine(widget.profile.uid, asProvider: _isProvider);
  Stream<List<ServiceRequest>> _open() => widget.provider == null
      ? Stream.value(const <ServiceRequest>[])
      : AppServices.requests.watchOpenFor(
          specializationId: widget.provider!.specializationId,
          areaIds: widget.provider!.coverageAreaIds,
        );

  late final _mineForBar = _mine();
  late final _openForBar = _open();
  late final _mineForHome = _mine();
  late final _openForHome = _open();
  late final _mineForSchedule = _mine();
  late final _mineForChats = _mine();

  @override
  Widget build(BuildContext context) {
    final pages = [
      if (_isProvider)
        ProviderHomeScreen(
          viewer: widget.profile,
          provider: widget.provider!,
          myRequests: _mineForHome,
          openForMe: _openForHome,
          onOpenSchedule: () => setState(() => _tab = 1),
        )
      else
        ExploreScreen(profile: widget.profile, providers: widget.providers),
      if (_isProvider)
        ScheduleScreen(viewer: widget.profile, myRequests: _mineForSchedule)
      else
        RequestsListScreen(
          viewer: widget.profile,
          asProvider: false,
          requests: AppServices.requests,
          notifications: AppServices.notifications,
        ),
      ConversationsScreen(viewer: widget.profile, myRequests: _mineForChats),
      NotificationsScreen(
        viewer: widget.profile,
        notifications: AppServices.notifications,
        requests: AppServices.requests,
      ),
      AccountScreen(
        profile: widget.profile,
        provider: widget.provider,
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
          stream: _openForBar,
          builder: (context, openSnap) => StreamBuilder<List<ServiceRequest>>(
            stream: _mineForBar,
            builder: (context, reqSnap) => ValueListenableBuilder(
              // Redraw the messages badge when a chat is opened.
              valueListenable: AppServices.chatSeen,
              builder: (context, _, _) {
                final mine = reqSnap.data ?? const <ServiceRequest>[];
                final mineIds = {for (final r in mine) r.id};
                // Provider: requests waiting for my offer.
                // Customer: finished work waiting for my confirmation.
                final requestsBadge = _isProvider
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
                    if (_isProvider)
                      _destination(
                        Icons.inbox_outlined,
                        Icons.inbox,
                        AppStrings.providerRequestsTitle,
                        badge: requestsBadge,
                      )
                    else
                      _destination(Icons.explore_outlined, Icons.explore, AppStrings.tabExplore),
                    if (_isProvider)
                      _destination(
                        Icons.calendar_today_outlined,
                        Icons.calendar_today,
                        AppStrings.tabSchedule,
                      )
                    else
                      _destination(
                        Icons.list_alt_outlined,
                        Icons.list_alt,
                        AppStrings.tabRequests,
                        badge: requestsBadge,
                      ),
                    _destination(
                      Icons.chat_bubble_outline,
                      Icons.chat_bubble,
                      AppStrings.tabMessages,
                      badge: unreadChats(mine, widget.profile.uid),
                    ),
                    _destination(
                      Icons.notifications_none,
                      Icons.notifications,
                      AppStrings.tabNotifications,
                      badge: unreadSnap.data ?? 0,
                    ),
                    _destination(Icons.person_outline, Icons.person, AppStrings.tabAccount),
                  ],
                );
              },
            ),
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
        : Badge(label: Text('$badge'), backgroundColor: AppColors.error, child: child);
    return NavigationDestination(
      icon: wrap(Icon(icon)),
      selectedIcon: wrap(Icon(selected, color: AppColors.primary)),
      label: label,
    );
  }
}
