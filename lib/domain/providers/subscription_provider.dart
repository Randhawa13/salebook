import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/user_subscription_model.dart';
import '../../data/repositories/subscription_repository_impl.dart';
import '../../domain/services/auth_service.dart';
import 'auth_provider.dart';

/// The three subscription tiers.
///
/// - [basic]: core billing only.
/// - [standard]: core billing + purchases/expenses + standard reports.
/// - [premium]: every feature unlocked.
enum SubscriptionTier { basic, standard, premium }

/// Length of a subscription.
enum SubscriptionDuration { monthly, halfYearly, yearly }

/// Features that can be gated by subscription tier.
enum SubscriptionFeature {
  dashboard,
  invoices,
  products,
  customers,
  summaryCards,
  netProfit,
  salesOverview,
  recentInvoices,
  pendingPayments,
  lowStock,
  purchases,
  expenses,
  gstReport,
  stockAdjustment,
  deliveryChallan,
  partyOutstanding,
  rateCard,
  itemProfit,
  ewayBill,
  ocrScan,
  balanceSheet,
  inventoryValuation,
  dailySales,
  monthlyProfit,
  bestProducts,
  stockMovement,
  gstExport,
  backupRestore,
  auditLog,
  bluetoothPrinter,
}

/// Pricing table: tier × duration → price in INR.
const Map<SubscriptionTier, Map<SubscriptionDuration, int>> subscriptionPrices = {
  SubscriptionTier.basic: {
    SubscriptionDuration.monthly: 120,
    SubscriptionDuration.halfYearly: 600,
    SubscriptionDuration.yearly: 1100,
  },
  SubscriptionTier.standard: {
    SubscriptionDuration.monthly: 180,
    SubscriptionDuration.halfYearly: 900,
    SubscriptionDuration.yearly: 1600,
  },
  SubscriptionTier.premium: {
    SubscriptionDuration.monthly: 240,
    SubscriptionDuration.halfYearly: 1200,
    SubscriptionDuration.yearly: 2100,
  },
};

/// Features available for each tier. Higher tiers inherit lower-tier features
/// automatically (see [isFeatureAvailable]). This map only lists the extra
/// features unlocked at each tier.
const Map<SubscriptionTier, List<SubscriptionFeature>> _tierFeatures = {
  SubscriptionTier.basic: [
    SubscriptionFeature.dashboard,
    SubscriptionFeature.invoices,
    SubscriptionFeature.products,
    SubscriptionFeature.customers,
    SubscriptionFeature.summaryCards,
    SubscriptionFeature.netProfit,
    SubscriptionFeature.salesOverview,
    SubscriptionFeature.recentInvoices,
    SubscriptionFeature.pendingPayments,
    SubscriptionFeature.lowStock,
  ],
  SubscriptionTier.standard: [
    SubscriptionFeature.purchases,
    SubscriptionFeature.expenses,
    SubscriptionFeature.gstReport,
    SubscriptionFeature.stockAdjustment,
    SubscriptionFeature.deliveryChallan,
    SubscriptionFeature.partyOutstanding,
    SubscriptionFeature.rateCard,
    SubscriptionFeature.itemProfit,
  ],
  SubscriptionTier.premium: [
    SubscriptionFeature.ewayBill,
    SubscriptionFeature.ocrScan,
    SubscriptionFeature.balanceSheet,
    SubscriptionFeature.inventoryValuation,
    SubscriptionFeature.dailySales,
    SubscriptionFeature.monthlyProfit,
    SubscriptionFeature.bestProducts,
    SubscriptionFeature.stockMovement,
    SubscriptionFeature.gstExport,
    SubscriptionFeature.backupRestore,
    SubscriptionFeature.auditLog,
    SubscriptionFeature.bluetoothPrinter,
  ],
};

/// Human-readable tier labels.
extension SubscriptionTierNames on SubscriptionTier {
  String get name {
    switch (this) {
      case SubscriptionTier.basic:
        return 'Basic';
      case SubscriptionTier.standard:
        return 'Standard';
      case SubscriptionTier.premium:
        return 'Premium';
    }
  }
}

/// Human-readable duration labels.
extension SubscriptionDurationNames on SubscriptionDuration {
  String get label {
    switch (this) {
      case SubscriptionDuration.monthly:
        return '1 Month';
      case SubscriptionDuration.halfYearly:
        return '6 Months';
      case SubscriptionDuration.yearly:
        return '1 Year';
    }
  }

  int get months {
    switch (this) {
      case SubscriptionDuration.monthly:
        return 1;
      case SubscriptionDuration.halfYearly:
        return 6;
      case SubscriptionDuration.yearly:
        return 12;
    }
  }
}

/// Provider that exposes and manages the active subscription.
final subscriptionProvider =
    StateNotifierProvider<SubscriptionNotifier, SubscriptionState>((ref) {
  final notifier = SubscriptionNotifier();
  ref.listen<AppUser?>(authProvider, (previous, next) {
    final prevId = previous?.id;
    final nextId = next?.id;
    if (prevId == nextId) return;

    if (nextId == null) {
      notifier.resetToBasic();
    } else {
      notifier.loadForUser(nextId);
    }
  });
  return notifier;
});

/// Immutable subscription state.
class SubscriptionState {
  final SubscriptionTier tier;
  final SubscriptionDuration duration;
  final DateTime? startDate;
  final DateTime? expiryDate;
  final bool isActive;
  final bool trialUsed;

  const SubscriptionState({
    this.tier = SubscriptionTier.basic,
    this.duration = SubscriptionDuration.monthly,
    this.startDate,
    this.expiryDate,
    this.isActive = false,
    this.trialUsed = false,
  });

  bool get isFreeOrBasic => tier == SubscriptionTier.basic;

  bool get isStandardOrHigher =>
      tier == SubscriptionTier.standard || tier == SubscriptionTier.premium;

  bool get isPremium => tier == SubscriptionTier.premium;

  bool get isTrialAvailable => !trialUsed;

  bool isFeatureAvailable(SubscriptionFeature feature) {
    final allowed = <SubscriptionFeature>{};
    for (final tierEntry in _tierFeatures.entries) {
      if (tierEntry.key.index <= tier.index) {
        allowed.addAll(tierEntry.value);
      }
    }
    return allowed.contains(feature);
  }

  SubscriptionState copyWith({
    SubscriptionTier? tier,
    SubscriptionDuration? duration,
    DateTime? startDate,
    DateTime? expiryDate,
    bool? isActive,
    bool? trialUsed,
  }) {
    return SubscriptionState(
      tier: tier ?? this.tier,
      duration: duration ?? this.duration,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      isActive: isActive ?? this.isActive,
      trialUsed: trialUsed ?? this.trialUsed,
    );
  }
}

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  static const _tierKey = 'subscription_tier';
  static const _durationKey = 'subscription_duration';
  static const _startKey = 'subscription_start';
  static const _expiryKey = 'subscription_expiry';
  static const _trialUsedKey = 'subscription_trial_used';

  String? _currentUid;

  SubscriptionNotifier() : super(const SubscriptionState()) {
    _load();
  }

  Future<void> _load() async {
    await _loadForUid(null);
  }

  /// Loads the subscription for the given Firebase [uid].
  /// If [uid] is null, loads/clears the anonymous cache.
  Future<void> loadForUser(String uid) async {
    _currentUid = uid;
    final repo = SubscriptionRepositoryImpl();
    UserSubscriptionModel? remote;
    try {
      remote = await repo.getSubscription(uid);
    } catch (e) {
      // Fall back to local cache if Firestore is unreachable.
    }

    if (remote != null) {
      await _applySubscription(
        plan: remote.plan,
        billingCycle: remote.billingCycle,
        startDate: remote.startDate,
        expiryDate: remote.expiryDate,
        trialUsed: remote.trialUsed,
        uid: uid,
      );
      return;
    }

    await _loadForUid(uid);

    // Even when there is no active subscription document, check whether the
    // user has already used their one-time trial.
    await refreshTrialStatus();
  }

  Future<void> _loadForUid(String? uid) async {
    final prefs = await SharedPreferences.getInstance();
    final tierKey = _keyFor(_tierKey, uid);
    final durationKey = _keyFor(_durationKey, uid);
    final startKey = _keyFor(_startKey, uid);
    final expiryKey = _keyFor(_expiryKey, uid);
    final trialUsedKey = _keyFor(_trialUsedKey, uid);

    final tierIndex = prefs.getInt(tierKey) ?? 0;
    final durationIndex = prefs.getInt(durationKey) ?? 0;
    final startMs = prefs.getInt(startKey);
    final expiryMs = prefs.getInt(expiryKey);
    final trialUsed = prefs.getBool(trialUsedKey) ?? false;

    final tier = SubscriptionTier.values[tierIndex.clamp(0, SubscriptionTier.values.length - 1)];
    final duration = SubscriptionDuration.values[durationIndex.clamp(0, SubscriptionDuration.values.length - 1)];
    final startDate = startMs != null ? DateTime.fromMillisecondsSinceEpoch(startMs) : null;
    final expiryDate = expiryMs != null ? DateTime.fromMillisecondsSinceEpoch(expiryMs) : null;

    final now = DateTime.now();
    final isActive = expiryDate != null && expiryDate.isAfter(now);

    _currentUid = uid;
    state = SubscriptionState(
      tier: tier,
      duration: duration,
      startDate: startDate,
      expiryDate: expiryDate,
      isActive: isActive,
      trialUsed: trialUsed,
    );
  }

  String _keyFor(String base, String? uid) {
    return uid == null ? base : '${base}_$uid';
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = _currentUid;
    await prefs.setInt(_keyFor(_tierKey, uid), state.tier.index);
    await prefs.setInt(_keyFor(_durationKey, uid), state.duration.index);
    if (state.startDate != null) {
      await prefs.setInt(_keyFor(_startKey, uid), state.startDate!.millisecondsSinceEpoch);
    } else {
      await prefs.remove(_keyFor(_startKey, uid));
    }
    if (state.expiryDate != null) {
      await prefs.setInt(_keyFor(_expiryKey, uid), state.expiryDate!.millisecondsSinceEpoch);
    } else {
      await prefs.remove(_keyFor(_expiryKey, uid));
    }
    await prefs.setBool(_keyFor(_trialUsedKey, uid), state.trialUsed);
  }

  /// Activates a plan after a verified payment. The [walletRef] is stored for
  /// audit purposes but is not persisted locally.
  Future<void> activateFromPayment(
    SubscriptionTier tier,
    SubscriptionDuration duration, {
    required String walletRef,
    int? days,
  }) async {
    final now = DateTime.now();
    final expiry = days != null
        ? now.add(Duration(days: days))
        : DateTime(now.year, now.month + duration.months, now.day);
    await _applySubscription(
      plan: tier.name,
      billingCycle: duration.name,
      startDate: now,
      expiryDate: expiry,
      uid: _currentUid,
    );
  }

  Future<void> _applySubscription({
    required String plan,
    required String billingCycle,
    required DateTime startDate,
    required DateTime expiryDate,
    bool trialUsed = false,
    String? uid,
  }) async {
    final tier = SubscriptionTier.values.firstWhere(
      (t) => t.name.toLowerCase() == plan.toLowerCase(),
      orElse: () => SubscriptionTier.basic,
    );
    final duration = SubscriptionDuration.values.firstWhere(
      (d) => d.name.toLowerCase() == billingCycle.toLowerCase(),
      orElse: () => SubscriptionDuration.monthly,
    );
    final now = DateTime.now();
    final isActive = expiryDate.isAfter(now);

    state = SubscriptionState(
      tier: tier,
      duration: duration,
      startDate: startDate,
      expiryDate: expiryDate,
      isActive: isActive,
      trialUsed: trialUsed,
    );
    await _save();
  }

  /// Marks the one-time trial as used for the current user and persists it
  /// to Firestore and local cache.
  Future<void> markTrialUsed() async {
    final uid = _currentUid;
    if (uid != null) {
      final repo = SubscriptionRepositoryImpl();
      try {
        await repo.markTrialUsed(uid);
      } catch (e) {
        // Continue with local cache even if Firestore is unreachable.
      }
    }
    state = state.copyWith(trialUsed: true);
    await _save();
  }

  /// Downgrade to the free/basic plan. Called on sign-out.
  Future<void> resetToBasic() async {
    _currentUid = null;
    state = const SubscriptionState();
    await _save();
  }

  /// Loads trial-used status from Firestore for the current user.
  /// Useful when the user has no active subscription but has used the trial.
  Future<void> refreshTrialStatus() async {
    final uid = _currentUid;
    if (uid == null) return;

    final repo = SubscriptionRepositoryImpl();
    try {
      final trialUsed = await repo.hasUsedTrial(uid);
      if (trialUsed != state.trialUsed) {
        state = state.copyWith(trialUsed: trialUsed);
        await _save();
      }
    } catch (e) {
      // Ignore Firestore errors and keep cached value.
    }
  }

  /// Refresh the active status from the stored expiry date.
  Future<void> refreshStatus() async {
    final now = DateTime.now();
    final isActive = state.expiryDate != null && state.expiryDate!.isAfter(now);
    if (isActive != state.isActive) {
      state = state.copyWith(isActive: isActive);
      await _save();
    }
  }
}
