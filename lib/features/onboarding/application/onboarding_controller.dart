import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_scrinig/core/storage/shared_preferences_provider.dart';
import 'package:test_scrinig/features/onboarding/data/shared_preferences_onboarding_repository.dart';
import 'package:test_scrinig/features/onboarding/domain/onboarding_repository.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return SharedPreferencesOnboardingRepository(
    ref.watch(sharedPreferencesProvider),
  );
});

final onboardingControllerProvider =
    AsyncNotifierProvider<OnboardingController, bool>(OnboardingController.new);

class OnboardingController extends AsyncNotifier<bool> {
  OnboardingRepository get _repository =>
      ref.read(onboardingRepositoryProvider);

  @override
  Future<bool> build() {
    return _repository.isCompleted();
  }

  Future<bool> complete() async {
    if (state.isLoading) {
      return false;
    }
    if (state case AsyncData<bool>(value: true)) {
      return true;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repository.complete();
      return true;
    });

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
      await _repository.reset();
      return false;
    });
  }
}
