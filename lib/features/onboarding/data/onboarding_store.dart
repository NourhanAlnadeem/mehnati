import 'package:shared_preferences/shared_preferences.dart';

/// Remembers on the phone that the user already saw the onboarding,
/// so it is shown only on the first launch.
///
/// SharedPreferences keeps small key/value data on the device. It is
/// fine for simple flags like this one, not for important data.
class OnboardingStore {
  static const _key = 'onboarding_seen';

  Future<bool> hasSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  Future<void> markSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }
}
