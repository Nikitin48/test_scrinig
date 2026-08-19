abstract interface class SubscriptionRepository {
  Future<bool> isPremium();

  Future<void> purchase();

  Future<void> reset();
}
