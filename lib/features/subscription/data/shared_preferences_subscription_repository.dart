import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_scrinig/core/storage/preferences_keys.dart';
import 'package:test_scrinig/features/subscription/domain/subscription_repository.dart';

class SharedPreferencesSubscriptionRepository
    implements SubscriptionRepository {
  SharedPreferencesSubscriptionRepository(this._preferences);

  final SharedPreferencesAsync _preferences;

  @override
  Future<bool> isPremium() async {
    return await _preferences.getBool(PreferencesKeys.premium) ?? false;
  }

  @override
  Future<void> purchase() {
    return _preferences.setBool(PreferencesKeys.premium, true);
  }

  @override
  Future<void> reset() {
    return _preferences.remove(PreferencesKeys.premium);
  }
}
