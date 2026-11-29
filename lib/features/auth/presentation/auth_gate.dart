import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../home/presentation/home_shell.dart';
import '../../onboarding/data/onboarding_store.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../profile/presentation/onboarding_flow.dart';
import '../../providers/data/provider_repository.dart';
import '../../providers/domain/provider_profile.dart';
import '../../providers/presentation/provider_setup_flow.dart';
import '../data/auth_service.dart';
import 'phone_screen.dart';
import 'splash_screen.dart';

/// Decides the first screen from the sign-in state and saved data:
/// - still checking                      -> Splash
/// - not signed in                       -> Phone screen
/// - signed in, no profile               -> Onboarding (role, name, location)
/// - provider without a work profile     -> Provider setup
/// - otherwise                           -> Home
///
/// Nested StreamBuilders: Auth -> users/{uid} -> (providers only) providers/{uid}.
/// Each listens for changes, so saving data moves the user forward by itself.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authService = AuthService();
  final _profiles = ProfileRepository();
  final _providers = ProviderRepository();
  final _onboardingStore = OnboardingStore();

  /// null = still reading the flag from the phone.
  bool? _onboardingSeen;

  /// The splash stays at least this long when the app opens, so the
  /// brand is seen (Figma Common 1) instead of a flash.
  static const _minSplash = Duration(milliseconds: 1500);
  bool _splashTimeDone = false;

  @override
  void initState() {
    super.initState();
    _onboardingStore.hasSeen().then((seen) {
      if (mounted) setState(() => _onboardingSeen = seen);
    });
    Future.delayed(_minSplash, () {
      if (mounted) setState(() => _splashTimeDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_splashTimeDone) return const SplashScreen();
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }
        final user = authSnapshot.data;
        if (user == null) {
          if (_onboardingSeen == null) return const SplashScreen();
          if (_onboardingSeen == false) {
            // First launch only: the three intro pages.
            return OnboardingScreen(
              onDone: () {
                _onboardingStore.markSeen();
                setState(() => _onboardingSeen = true);
              },
            );
          }
          return PhoneScreen(authService: _authService);
        }

        return StreamBuilder<UserProfile?>(
          // The key makes Flutter start a new listener if another user signs in.
          key: ValueKey(user.uid),
          stream: _profiles.watchProfile(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const SplashScreen();
            }
            final profile = profileSnapshot.data;
            if (profile == null) {
              return OnboardingFlow(
                uid: user.uid,
                phone: user.phoneNumber ?? '',
                repository: _profiles,
              );
            }

            if (profile.role == UserRole.customer) {
              return HomeShell(
                profile: profile,
                providers: _providers,
                profiles: _profiles,
                authService: _authService,
              );
            }

            // Providers also need their public work profile.
            return StreamBuilder<ProviderProfile?>(
              key: ValueKey('provider-${user.uid}'),
              stream: _providers.watchProvider(user.uid),
              builder: (context, providerSnapshot) {
                if (providerSnapshot.connectionState == ConnectionState.waiting) {
                  return const SplashScreen();
                }
                final provider = providerSnapshot.data;
                if (provider == null) {
                  return ProviderSetupFlow(profile: profile, repository: _providers);
                }
                return HomeShell(
                  profile: profile,
                  provider: provider,
                  providers: _providers,
                  profiles: _profiles,
                  authService: _authService,
                );
              },
            );
          },
        );
      },
    );
  }
}
