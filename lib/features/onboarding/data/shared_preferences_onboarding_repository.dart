import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_scrinig/core/storage/preferences_keys.dart';
import 'package:test_scrinig/features/onboarding/domain/onboarding_repository.dart';

class SharedPreferencesOnboardingRepository implements OnboardingRepository {
  SharedPreferencesOnboardingRepository(this._preferences);

  final SharedPreferencesAsync _preferences;

  @override
  Future<bool> isCompleted() async {
    return await _preferences.getBool(PreferencesKeys.onboardingCompleted) ??
        false;
  }

  @override
  Future<void> complete() {
    return _preferences.setBool(PreferencesKeys.onboardingCompleted, true);
  }

  @override
  Future<void> reset() {
    return _preferences.remove(PreferencesKeys.onboardingCompleted);
  }
}
