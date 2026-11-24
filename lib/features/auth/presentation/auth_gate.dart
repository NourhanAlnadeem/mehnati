import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/phone_number.dart';
import '../../../core/widgets/app_button.dart';
import '../../location/data/gaza_locations.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../profile/presentation/onboarding_flow.dart';
import '../data/auth_service.dart';
import 'phone_screen.dart';
import 'splash_screen.dart';

/// Decides the first screen from the sign-in state and the profile:
/// - still checking         -> Splash
/// - not signed in          -> Phone screen
/// - signed in, no profile  -> Onboarding (role, name, location)
/// - signed in with profile -> Home (temporary until Day 4)
///
/// Two StreamBuilders are nested: the outer one listens to Firebase Auth,
/// the inner one listens to the user's document in Firestore.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authService = AuthService();
  final _profiles = ProfileRepository();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }
        final user = authSnapshot.data;
        if (user == null) {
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
            return _TemporaryHome(profile: profile, onSignOut: _authService.signOut);
          },
        );
      },
    );
  }
}

/// Placeholder after onboarding. Replaced by the real home on Day 4.
class _TemporaryHome extends StatelessWidget {
  const _TemporaryHome({required this.profile, required this.onSignOut});

  final UserProfile profile;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final roleText =
        profile.role == UserRole.customer ? AppStrings.roleCustomer : AppStrings.roleProvider;
    final governorate = GazaLocations.governorateById(profile.governorateId)?.name ?? '';
    final area = GazaLocations.areaById(profile.governorateId, profile.areaId)?.name ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appName)),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${AppStrings.welcome}، ${profile.name}', style: AppTextStyles.headline),
            const SizedBox(height: AppSpacing.sm),
            Text(roleText, style: AppTextStyles.secondary),
            Text('$governorate · $area · ${profile.neighborhood}', style: AppTextStyles.body),
            Text(
              PhoneNumber.format(profile.phone),
              style: AppTextStyles.secondary,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
            ),
            const Spacer(),
            AppButton(
              label: AppStrings.signOut,
              variant: AppButtonVariant.secondary,
              onPressed: onSignOut,
            ),
          ],
        ),
      ),
    );
  }
}
