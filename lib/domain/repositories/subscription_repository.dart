import '../../data/models/user_subscription_model.dart';
import '../providers/subscription_provider.dart';

/// Repository for activating and storing a user's subscription.
abstract class SubscriptionRepository {
  /// Fetches the active subscription for [uid] from Firestore.
  Future<UserSubscriptionModel?> getSubscription(String uid);

  /// Activates a subscription locally and in Firestore.
  ///
  /// [planId] is a string like `standard_monthly` or `premium_yearly`.
  /// If [days] is provided, the expiry is calculated from today plus [days]
  /// instead of using [duration.months].
  Future<void> activateSubscription({
    required SubscriptionTier tier,
    required SubscriptionDuration duration,
    required String walletRef,
    int? days,
  });

  /// Returns `true` if the user has already used their one-time trial.
  Future<bool> hasUsedTrial(String uid);

  /// Marks the trial as used for the given user.
  Future<void> markTrialUsed(String uid);
}
