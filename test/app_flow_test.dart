import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_scrinig/features/onboarding/application/onboarding_controller.dart';
import 'package:test_scrinig/features/onboarding/domain/onboarding_repository.dart';
import 'package:test_scrinig/features/subscription/application/subscription_controller.dart';
import 'package:test_scrinig/features/subscription/domain/subscription_period.dart';
import 'package:test_scrinig/features/subscription/domain/subscription_plan_repository.dart';
import 'package:test_scrinig/features/subscription/domain/subscription_repository.dart';
import 'package:test_scrinig/main.dart';

void main() {
  group('startup flow', () {
    testWidgets('shows onboarding on the first launch', (tester) async {
      await _pumpApp(tester, isPremium: false, isOnboardingCompleted: false);

      expect(find.text('Добро пожаловать!'), findsOneWidget);
    });

    testWidgets('shows paywall after onboarding', (tester) async {
      await _pumpApp(tester, isPremium: false, isOnboardingCompleted: true);

      expect(find.text('Подписка'), findsOneWidget);
    });

    testWidgets('shows home for premium user', (tester) async {
      await _pumpApp(tester, isPremium: true, isOnboardingCompleted: true);

      expect(find.text('Новости'), findsOneWidget);
      expect(find.textContaining('Подписка активна'), findsOneWidget);
    });

    testWidgets('shows retry screen when preferences read fails', (
      tester,
    ) async {
      final subscriptionRepository = _FakeSubscriptionRepository(
        isPremium: false,
        readError: StateError('read failed'),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            subscriptionRepositoryProvider.overrideWithValue(
              subscriptionRepository,
            ),
            subscriptionPlanRepositoryProvider.overrideWithValue(
              _FakeSubscriptionPlanRepository(),
            ),
            onboardingRepositoryProvider.overrideWithValue(
              _FakeOnboardingRepository(isCompleted: true),
            ),
          ],
          child: const MainApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Не удалось загрузить данные'), findsOneWidget);
      expect(find.text('Повторить'), findsOneWidget);
    });
  });

  test('purchase is not executed twice', () async {
    final subscriptionRepository = _FakeSubscriptionRepository(
      isPremium: false,
    );
    final planRepository = _FakeSubscriptionPlanRepository();
    final container = ProviderContainer(
      overrides: [
        subscriptionRepositoryProvider.overrideWithValue(
          subscriptionRepository,
        ),
        subscriptionPlanRepositoryProvider.overrideWithValue(planRepository),
      ],
    );
    addTearDown(container.dispose);

    await container.read(subscriptionControllerProvider.future);
    final controller = container.read(subscriptionControllerProvider.notifier);

    final firstPurchase = controller.purchase(SubscriptionPeriod.month);
    final secondPurchase = controller.purchase(SubscriptionPeriod.year);

    expect(await secondPurchase, isFalse);
    expect(await firstPurchase, isTrue);
    expect(subscriptionRepository.purchaseCalls, 1);
    expect(planRepository.saveCalls, 1);
    expect(planRepository.savedPlan, SubscriptionPeriod.month);

    expect(await controller.purchase(SubscriptionPeriod.year), isTrue);
    expect(subscriptionRepository.purchaseCalls, 1);
    expect(planRepository.saveCalls, 1);
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required bool isPremium,
  required bool isOnboardingCompleted,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        subscriptionRepositoryProvider.overrideWithValue(
          _FakeSubscriptionRepository(isPremium: isPremium),
        ),
        subscriptionPlanRepositoryProvider.overrideWithValue(
          _FakeSubscriptionPlanRepository(
            savedPlan: isPremium ? SubscriptionPeriod.year : null,
          ),
        ),
        onboardingRepositoryProvider.overrideWithValue(
          _FakeOnboardingRepository(isCompleted: isOnboardingCompleted),
        ),
      ],
      child: const MainApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeSubscriptionRepository implements SubscriptionRepository {
  _FakeSubscriptionRepository({required bool isPremium, this.readError})
    : _isPremium = isPremium;

  bool _isPremium;
  final Object? readError;
  int purchaseCalls = 0;
  int resetCalls = 0;

  @override
  Future<bool> isPremium() async {
    if (readError case final error?) {
      throw error;
    }
    return _isPremium;
  }

  @override
  Future<void> purchase() async {
    purchaseCalls += 1;
    _isPremium = true;
  }

  @override
  Future<void> reset() async {
    resetCalls += 1;
    _isPremium = false;
  }
}

class _FakeSubscriptionPlanRepository implements SubscriptionPlanRepository {
  _FakeSubscriptionPlanRepository({this.savedPlan});

  SubscriptionPeriod? savedPlan;
  int saveCalls = 0;
  int resetCalls = 0;

  @override
  Future<SubscriptionPeriod?> getPlan() async => savedPlan;

  @override
  Future<void> save(SubscriptionPeriod period) async {
    saveCalls += 1;
    savedPlan = period;
  }

  @override
  Future<void> reset() async {
    resetCalls += 1;
    savedPlan = null;
  }
}

class _FakeOnboardingRepository implements OnboardingRepository {
  _FakeOnboardingRepository({required bool isCompleted})
    : _isCompleted = isCompleted;

  bool _isCompleted;

  @override
  Future<bool> isCompleted() async => _isCompleted;

  @override
  Future<void> complete() async {
    _isCompleted = true;
  }

  @override
  Future<void> reset() async {
    _isCompleted = false;
  }
}
