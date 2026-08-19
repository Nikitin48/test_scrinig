import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_scrinig/core/storage/shared_preferences_provider.dart';
import 'package:test_scrinig/features/subscription/data/shared_preferences_subscription_repository.dart';
import 'package:test_scrinig/features/subscription/data/shared_preferences_subscription_plan_repository.dart';
import 'package:test_scrinig/features/subscription/domain/subscription_period.dart';
import 'package:test_scrinig/features/subscription/domain/subscription_plan_repository.dart';
import 'package:test_scrinig/features/subscription/domain/subscription_repository.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return SharedPreferencesSubscriptionRepository(
    ref.watch(sharedPreferencesProvider),
  );
});

final subscriptionPlanRepositoryProvider = Provider<SubscriptionPlanRepository>(
  (ref) {
    return SharedPreferencesSubscriptionPlanRepository(
      ref.watch(sharedPreferencesProvider),
    );
  },
);

final subscriptionPlanProvider = FutureProvider<SubscriptionPeriod?>((ref) {
  return ref.watch(subscriptionPlanRepositoryProvider).getPlan();
});

final subscriptionControllerProvider =
    AsyncNotifierProvider<SubscriptionController, bool>(
      SubscriptionController.new,
    );

class SubscriptionController extends AsyncNotifier<bool> {
  SubscriptionRepository get _repository =>
      ref.read(subscriptionRepositoryProvider);
  SubscriptionPlanRepository get _planRepository =>
      ref.read(subscriptionPlanRepositoryProvider);

  @override
  Future<bool> build() {
    return _repository.isPremium();
  }

  Future<bool> purchase(SubscriptionPeriod period) async {
    if (state.isLoading) {
      return false;
    }
    if (state case AsyncData<bool>(value: true)) {
      return true;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      try {
        await Future<void>.delayed(const Duration(seconds: 1));
        await _planRepository.save(period);
        await _repository.purchase();
        return true;
      } catch (error, stackTrace) {
        try {
          await _planRepository.reset();
        } catch (_) {
          // Keep the original purchase error.
        }
        Error.throwWithStackTrace(error, stackTrace);
      }
    });
    ref.invalidate(subscriptionPlanProvider);

    return switch (state) {
      AsyncData<bool>(:final value) => value,
      _ => false,
    };
  }

  Future<void> reset() async {
    if (state.isLoading) {
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await Future.wait<void>([
        _repository.reset(),
        _planRepository.reset(),
      ], eagerError: false);
      return false;
    });
    ref.invalidate(subscriptionPlanProvider);
  }
}
