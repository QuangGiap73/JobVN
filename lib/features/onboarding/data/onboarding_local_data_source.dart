import 'package:shared_preferences/shared_preferences.dart';

abstract interface class OnboardingLocalDataSource {
  Future<bool?> getIntroSeen();
  Future<void> setIntroSeen();
}

class SharedPreferencesOnboardingLocalDataSource
    implements OnboardingLocalDataSource {
  SharedPreferencesOnboardingLocalDataSource(this._preferences);

  static const _introSeenKey = 'onboarding_intro_seen_v1';

  final SharedPreferencesAsync _preferences;

  @override
  Future<bool?> getIntroSeen() => _preferences.getBool(_introSeenKey);

  @override
  Future<void> setIntroSeen() => _preferences.setBool(_introSeenKey, true);
}
