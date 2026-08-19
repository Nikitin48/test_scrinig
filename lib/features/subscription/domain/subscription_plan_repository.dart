import 'package:test_scrinig/features/subscription/domain/subscription_period.dart';

abstract interface class SubscriptionPlanRepository {
  Future<SubscriptionPeriod?> getPlan();

  Future<void> save(SubscriptionPeriod period);

  Future<void> reset();
}
