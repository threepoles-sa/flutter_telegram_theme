import 'package:shared_preferences/shared_preferences.dart';

class OnboardingStorageHelper {
  static const String _key = 'is_onboarding_shown';

  static Future<void> setOnboardingShown() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  static Future<bool> isOnboardingShown() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }
}
