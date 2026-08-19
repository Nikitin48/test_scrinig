import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:test_scrinig/features/home/presentation/home_screen.dart';
import 'package:test_scrinig/features/onboarding/application/onboarding_controller.dart';
import 'package:test_scrinig/features/onboarding/presentation/onboarding_screen.dart';
import 'package:test_scrinig/features/paywall/presentation/paywall_screen.dart';
import 'package:test_scrinig/features/subscription/application/subscription_controller.dart';

abstract final class AppRoutes {
  static const loading = '/';
  static const startupError = '/startup-error';
  static const onboarding = '/onboarding';
  static const paywall = '/paywall';
  static const home = '/home';
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();

  ref.listen(subscriptionControllerProvider, (_, _) {
    refreshNotifier.refresh();
  });
  ref.listen(onboardingControllerProvider, (_, _) {
    refreshNotifier.refresh();
  });

  final router = GoRouter(
    initialLocation: AppRoutes.loading,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final subscription = ref.read(subscriptionControllerProvider);
      final onboarding = ref.read(onboardingControllerProvider);
      final location = state.matchedLocation;
      final isStartupRoute =
          location == AppRoutes.loading || location == AppRoutes.startupError;

      if (isStartupRoute) {
        if (subscription.isLoading || onboarding.isLoading) {
          return location == AppRoutes.loading ? null : AppRoutes.loading;
        }

        if (subscription.hasError || onboarding.hasError) {
          return location == AppRoutes.startupError
              ? null
              : AppRoutes.startupError;
        }
      }

      final isPremium = switch (subscription) {
        AsyncData<bool>(:final value) => value,
        _ => false,
      };
      final isOnboardingCompleted = switch (onboarding) {
        AsyncData<bool>(:final value) => value,
        _ => false,
      };
      if (isStartupRoute) {
        if (isPremium) {
          return AppRoutes.home;
        }
        return isOnboardingCompleted ? AppRoutes.paywall : AppRoutes.onboarding;
      }

      if (isPremium && location != AppRoutes.home) {
        return AppRoutes.home;
      }

      if (isOnboardingCompleted && location == AppRoutes.onboarding) {
        return AppRoutes.paywall;
      }

      if (!isOnboardingCompleted && location == AppRoutes.paywall) {
        return AppRoutes.onboarding;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const _LoadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.startupError,
        builder: (context, state) => const _StartupErrorScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.paywall,
        builder: (context, state) => const PaywallScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
    ],
    errorBuilder: (context, state) => const HomeScreen(),
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });

  return router;
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() {
    notifyListeners();
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _StartupErrorScreen extends ConsumerWidget {
  const _StartupErrorScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Не удалось загрузить данные',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  ref.invalidate(subscriptionControllerProvider);
                  ref.invalidate(onboardingControllerProvider);
                  context.go(AppRoutes.loading);
                },
                child: const Text('Повторить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
