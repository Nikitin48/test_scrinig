import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_scrinig/features/home/domain/news_item.dart';
import 'package:test_scrinig/features/onboarding/application/onboarding_controller.dart';
import 'package:test_scrinig/features/subscription/application/subscription_controller.dart';
import 'package:test_scrinig/features/subscription/domain/subscription_period.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _itemsCount = 20;
  static const _textLength = 256;
  static const _characters =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ';
  static const _imagePaths = [
    'assets/img/sample-clouds-400x300.jpg',
    'assets/img/sample-birch-400x300.jpg',
    'assets/img/sample-city-park-400x300.jpg',
  ];

  late final List<NewsItem> _newsItems;

  @override
  void initState() {
    super.initState();

    final random = Random();
    _newsItems = List.generate(
      _itemsCount,
      (index) => NewsItem(
        imagePath: _imagePaths[index % _imagePaths.length],
        text: _generateRandomText(random),
      ),
      growable: false,
    );
  }

  String _generateRandomText(Random random) {
    return List.generate(
      _textLength,
      (_) => _characters[random.nextInt(_characters.length)],
      growable: false,
    ).join();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новости')),
      body: SafeArea(
        child: Column(
          children: [
            const _SubscriptionPanel(),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _newsItems.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return _NewsCard(item: _newsItems[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionPanel extends ConsumerWidget {
  const _SubscriptionPanel();

  String _statusText(
    AsyncValue<bool> subscription,
    AsyncValue<SubscriptionPeriod?> subscriptionPlan,
  ) {
    if (subscription.isLoading || subscriptionPlan.isLoading) {
      return 'Загрузка подписки…';
    }

    final isPremium = switch (subscription) {
      AsyncData<bool>(:final value) => value,
      _ => false,
    };

    if (!isPremium) {
      return 'Подписка неактивна';
    }

    final plan = switch (subscriptionPlan) {
      AsyncData<SubscriptionPeriod?>(:final value) => value,
      _ => null,
    };
    final planLabel = switch (plan) {
      SubscriptionPeriod.month => 'месяц',
      SubscriptionPeriod.year => 'год',
      null => 'тариф не указан',
    };

    return 'Подписка активна · $planLabel';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription = ref.watch(subscriptionControllerProvider);
    final subscriptionPlan = ref.watch(subscriptionPlanProvider);
    final isOnboardingResetting = ref.watch(
      onboardingControllerProvider.select((state) => state.isLoading),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.workspace_premium_outlined),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _statusText(subscription, subscriptionPlan),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isOnboardingResetting
                      ? null
                      : () {
                          ref
                              .read(onboardingControllerProvider.notifier)
                              .reset();
                        },
                  child: const Text('Reset onboarding'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: subscription.isLoading
                      ? null
                      : () {
                          ref
                              .read(subscriptionControllerProvider.notifier)
                              .reset();
                        },
                  child: const Text('Reset subscription'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.item});

  final NewsItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.asset(
                item.imagePath,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(item.text, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
