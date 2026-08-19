import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:test_scrinig/app/router.dart';
import 'package:test_scrinig/core/widgets/primary_button.dart';
import 'package:test_scrinig/features/paywall/domain/subscription_plan.dart';
import 'package:test_scrinig/features/subscription/application/subscription_controller.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  SubscriptionPlan _selectedPlan = SubscriptionPlan.year;

  Future<void> _purchase() async {
    final purchased = await ref
        .read(subscriptionControllerProvider.notifier)
        .purchase(_selectedPlan.period);

    if (!mounted) {
      return;
    }

    if (purchased) {
      return;
    }

    final subscription = ref.read(subscriptionControllerProvider);
    if (subscription.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось оформить подписку')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final subscription = ref.watch(subscriptionControllerProvider);
    final isLoading = subscription.isLoading;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: Text(
                'Подписка',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: SizedBox(
                            height: 200,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: SubscriptionPlan.values
                                  .map((plan) {
                                    return Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right: plan == SubscriptionPlan.month
                                              ? 6
                                              : 0,
                                          left: plan == SubscriptionPlan.year
                                              ? 6
                                              : 0,
                                        ),
                                        child: _PlanOption(
                                          plan: plan,
                                          isSelected: plan == _selectedPlan,
                                          isEnabled: !isLoading,
                                          onTap: () {
                                            setState(
                                              () => _selectedPlan = plan,
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  })
                                  .toList(growable: false),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () => context.go(AppRoutes.home),
                    style: TextButton.styleFrom(foregroundColor: Colors.grey),
                    child: const Text('Пропустить'),
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: 'Продолжить',
                    onPressed: _purchase,
                    isLoading: isLoading,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanOption extends StatelessWidget {
  const _PlanOption({
    required this.plan,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
  });

  final SubscriptionPlan plan;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: isSelected ? colorScheme.primaryContainer : colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? colorScheme.primary : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                plan.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              if (plan.oldPrice case final oldPrice?)
                Text(
                  oldPrice,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 16,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              if (plan.oldPrice == null) const SizedBox(height: 19),
              const SizedBox(height: 4),
              Text(
                plan.price,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                plan.periodLabel,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
