import 'package:test_scrinig/features/subscription/domain/subscription_period.dart';

enum SubscriptionPlan {
  month(
    title: 'Месяц',
    price: '499 ₽',
    periodLabel: 'в месяц',
    period: SubscriptionPeriod.month,
  ),
  year(
    title: 'Год',
    price: '3 593 ₽',
    periodLabel: 'в год',
    period: SubscriptionPeriod.year,
    oldPrice: '5 988 ₽',
  );

  const SubscriptionPlan({
    required this.title,
    required this.price,
    required this.periodLabel,
    required this.period,
    this.oldPrice,
  });

  final String title;
  final String price;
  final String periodLabel;
  final SubscriptionPeriod period;
  final String? oldPrice;
}
