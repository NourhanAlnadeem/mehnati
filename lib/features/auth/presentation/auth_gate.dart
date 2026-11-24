import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/phone_number.dart';
import '../../../core/widgets/app_button.dart';
import '../data/auth_service.dart';
import 'choose_role_screen.dart';
import 'phone_screen.dart';
import 'splash_screen.dart';

/// Decides the first screen from the sign-in state:
/// - still checking  -> Splash
/// - not signed in   -> Phone screen
/// - signed in       -> Choose role (Day 3: profile / home)
///
/// [StreamBuilder] rebuilds automatically every time Firebase reports a
/// change, so after sign-in or sign-out the right screen appears by itself.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authService = AuthService();

  // Day 2 only: remember the chosen role in memory to show the next screen.
  UserRole? _role;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        final user = snapshot.data;
        if (user == null) {
          _role = null;
          return PhoneScreen(authService: _authService);
        }

        if (_role == null) {
          return ChooseRoleScreen(onContinue: (role) => setState(() => _role = role));
        }

        return _TemporaryHome(
          phone: user.phoneNumber ?? '',
          role: _role!,
          onSignOut: _authService.signOut,
        );
      },
    );
  }
}

/// Day 2 placeholder after sign-in. Replaced by the real home on Day 3–4.
class _TemporaryHome extends StatelessWidget {
  const _TemporaryHome({required this.phone, required this.role, required this.onSignOut});

  final String phone;
  final UserRole role;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final roleText = role == UserRole.customer ? AppStrings.roleCustomer : AppStrings.roleProvider;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appName)),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.welcome, style: AppTextStyles.headline),
            const SizedBox(height: AppSpacing.sm),
            Text(PhoneNumber.format(phone), style: AppTextStyles.body, textDirection: TextDirection.ltr, textAlign: TextAlign.right),
            Text(roleText, style: AppTextStyles.secondary),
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
