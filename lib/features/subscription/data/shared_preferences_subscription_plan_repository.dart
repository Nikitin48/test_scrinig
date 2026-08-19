import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_scrinig/core/storage/preferences_keys.dart';
import 'package:test_scrinig/features/subscription/domain/subscription_period.dart';
import 'package:test_scrinig/features/subscription/domain/subscription_plan_repository.dart';

class SharedPreferencesSubscriptionPlanRepository
    implements SubscriptionPlanRepository {
  SharedPreferencesSubscriptionPlanRepository(this._preferences);

  final SharedPreferencesAsync _preferences;

  @override
  Future<SubscriptionPeriod?> getPlan() async {
    final savedPlan = await _preferences.getString(
      PreferencesKeys.subscriptionPlan,
    );

    return switch (savedPlan) {
      'month' => SubscriptionPeriod.month,
      'year' => SubscriptionPeriod.year,
      _ => null,
    };
  }

  @override
  Future<void> save(SubscriptionPeriod period) {
    return _preferences.setString(
      PreferencesKeys.subscriptionPlan,
      period.name,
    );
  }

  @override
  Future<void> reset() {
    return _preferences.remove(PreferencesKeys.subscriptionPlan);
  }
}
