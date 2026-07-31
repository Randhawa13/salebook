import 'dart:async';
import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/payment_config.dart';
import '../../data/models/subscription_payment_model.dart';
import '../../data/repositories/payment_repository_impl.dart';
import '../../data/repositories/subscription_repository_impl.dart';
import '../../domain/providers/subscription_provider.dart';
import '../../domain/repositories/payment_repository.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../../domain/services/payment_session.dart';

/// Overall status of the buy-plan payment flow.
enum PaymentFlowStatus {
  idle,
  creating,
  paymentPageReady,
  verifying,
  success,
  failed,
  cancelled,
  pending,
  error,
}

/// Immutable payment flow state.
class PaymentFlowState {
  final PaymentFlowStatus status;
  final SubscriptionTier? tier;
  final SubscriptionDuration? duration;

  /// The order/wallet reference for this payment attempt.
  final String? walletRef;

  /// Raw `upi://pay` payload used to render the QR code.
  final String? upiQrData;

  /// Launchable UPI URI for opening a payment app directly.
  final Uri? upiUri;

  /// If non-null, the subscription should expire after this many days instead
  /// of using [duration.months]. Used for the trial plan.
  final int? planDays;

  /// Amount in INR charged for this payment attempt.
  final int? amount;

  /// Whether this payment is for the one-time trial plan.
  final bool isTrial;

  final String? errorMessage;

  const PaymentFlowState({
    this.status = PaymentFlowStatus.idle,
    this.tier,
    this.duration,
    this.walletRef,
    this.upiQrData,
    this.upiUri,
    this.planDays,
    this.amount,
    this.isTrial = false,
    this.errorMessage,
  });

  PaymentFlowState copyWith({
    PaymentFlowStatus? status,
    SubscriptionTier? tier,
    SubscriptionDuration? duration,
    String? walletRef,
    String? upiQrData,
    Uri? upiUri,
    int? planDays,
    int? amount,
    bool? isTrial,
    String? errorMessage,
  }) {
    return PaymentFlowState(
      status: status ?? this.status,
      tier: tier ?? this.tier,
      duration: duration ?? this.duration,
      walletRef: walletRef ?? this.walletRef,
      upiQrData: upiQrData ?? this.upiQrData,
      upiUri: upiUri ?? this.upiUri,
      planDays: planDays ?? this.planDays,
      amount: amount ?? this.amount,
      isTrial: isTrial ?? this.isTrial,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// Provider for the payment flow.
final paymentProvider =
    StateNotifierProvider<PaymentNotifier, PaymentFlowState>((ref) {
  return PaymentNotifier(
    paymentRepository: PaymentRepositoryImpl(),
    subscriptionRepository: SubscriptionRepositoryImpl(),
    onActivate: (tier, duration, walletRef, {int? days}) {
      ref.read(subscriptionProvider.notifier).activateFromPayment(
            tier,
            duration,
            walletRef: walletRef,
            days: days,
          );
    },
    isTrialUsed: () {
      return ref.read(subscriptionProvider).trialUsed;
    },
    markTrialUsed: () async {
      await ref.read(subscriptionProvider.notifier).markTrialUsed();
    },
  );
});

class PaymentNotifier extends StateNotifier<PaymentFlowState> {
  final PaymentRepository _paymentRepository;
  final SubscriptionRepository _subscriptionRepository;
  final void Function(
    SubscriptionTier tier,
    SubscriptionDuration duration,
    String walletRef, {
    int? days,
  }) onActivate;
  final bool Function() isTrialUsed;
  final Future<void> Function() markTrialUsed;

  PaymentNotifier({
    required PaymentRepository paymentRepository,
    required SubscriptionRepository subscriptionRepository,
    required this.onActivate,
    required this.isTrialUsed,
    required this.markTrialUsed,
  })  : _paymentRepository = paymentRepository,
        _subscriptionRepository = subscriptionRepository,
        super(const PaymentFlowState());

  void reset() {
    PaymentSession.instance.clear();
    state = const PaymentFlowState();
  }

  /// Starts the standard subscription payment flow.
  Future<void> startPayment(
    SubscriptionTier tier,
    SubscriptionDuration duration,
  ) async {
    await _startPurchase(
      tier: tier,
      duration: duration,
      planId: '${tier.name}_${duration.name}',
      planName: tier.name,
      amount: subscriptionPrices[tier]![duration]!,
    );
  }

  /// Starts the ₹1 trial plan: full Premium features for 1 week.
  /// Each user can only use this trial once.
  Future<void> startTrialPayment() async {
    if (isTrialUsed()) {
      state = state.copyWith(
        status: PaymentFlowStatus.error,
        errorMessage: 'You have already used your free trial.',
      );
      return;
    }

    await _startPurchase(
      tier: SubscriptionTier.premium,
      duration: SubscriptionDuration.monthly,
      planId: 'premium_trial_1week',
      planName: 'Trial',
      amount: 1,
      planDays: 7,
      isTrial: true,
    );
  }

  Future<void> _startPurchase({
    required SubscriptionTier tier,
    required SubscriptionDuration duration,
    required String planId,
    required String planName,
    required int amount,
    int? planDays,
    bool isTrial = false,
  }) async {
    try {
      state = PaymentFlowState(
        status: PaymentFlowStatus.creating,
        tier: tier,
        duration: duration,
        planDays: planDays,
        amount: amount,
        isTrial: isTrial,
      );

      final orderId = await _paymentRepository.createPaymentAttempt(
        planId: planId,
        planName: planName,
        amount: amount,
      );

      final upiQrData = PaymentConfig.buildUpiQrData(orderId, amount.toDouble());
      final upiUri = Uri.parse(upiQrData);

      state = state.copyWith(
        status: PaymentFlowStatus.paymentPageReady,
        walletRef: orderId,
        upiQrData: upiQrData,
        upiUri: upiUri,
        amount: amount,
        errorMessage: null,
      );
    } on PaymentException catch (e) {
      state = state.copyWith(
        status: PaymentFlowStatus.error,
        errorMessage: e.message,
      );
    } catch (e, s) {
      log('startPayment error: $e', stackTrace: s);
      state = state.copyWith(
        status: PaymentFlowStatus.error,
        errorMessage: 'Could not start payment. Please try again.',
      );
    }
  }

  /// Polls the status endpoint and activates the plan on confirmed success.
  Future<void> checkPaymentStatus() async {
    final orderId = state.walletRef;
    final tier = state.tier;
    final duration = state.duration;

    if (orderId == null || tier == null || duration == null) {
      state = state.copyWith(
        status: PaymentFlowStatus.error,
        errorMessage: 'Invalid payment state',
      );
      return;
    }

    if (!PaymentSession.instance.isActiveFor(orderId)) {
      state = state.copyWith(
        status: PaymentFlowStatus.error,
        errorMessage: 'Payment session expired. Please start a new payment.',
      );
      return;
    }

    state = state.copyWith(status: PaymentFlowStatus.verifying);

    const maxAttempts = PaymentConfig.verificationMaxAttempts;
    const interval = PaymentConfig.verificationInterval;

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (!PaymentSession.instance.isActiveFor(orderId)) {
        state = state.copyWith(
          status: PaymentFlowStatus.error,
          errorMessage: 'Payment session expired during verification.',
        );
        return;
      }

      try {
        final paymentStatus = await _paymentRepository.verifyPayment(orderId);

        await _paymentRepository.updatePaymentStatus(orderId, paymentStatus);

        switch (paymentStatus) {
          case SubscriptionPaymentStatus.success:
            await _activatePlan(orderId, tier, duration);
            return;
          case SubscriptionPaymentStatus.failed:
            state = state.copyWith(status: PaymentFlowStatus.failed);
            return;
          case SubscriptionPaymentStatus.cancelled:
            state = state.copyWith(status: PaymentFlowStatus.cancelled);
            return;
          case SubscriptionPaymentStatus.pending:
            if (attempt == maxAttempts - 1) {
              state = state.copyWith(status: PaymentFlowStatus.pending);
              return;
            }
            break;
        }
      } on PaymentException catch (e) {
        log('verifyPayment attempt ${attempt + 1} failed: ${e.message}');
        if (attempt == maxAttempts - 1) {
          state = state.copyWith(
            status: PaymentFlowStatus.pending,
            errorMessage: e.message,
          );
          return;
        }
      } catch (e, s) {
        log('verifyPayment attempt ${attempt + 1} error: $e', stackTrace: s);
        if (attempt == maxAttempts - 1) {
          state = state.copyWith(
            status: PaymentFlowStatus.pending,
            errorMessage: 'Verification is taking longer than expected.',
          );
          return;
        }
      }

      await Future.delayed(interval);
    }

    state = state.copyWith(status: PaymentFlowStatus.pending);
  }

  Future<void> _activatePlan(
    String orderId,
    SubscriptionTier tier,
    SubscriptionDuration duration,
  ) async {
    try {
      final planDays = state.planDays;

      // Attempt server-side activation first. This is the secure path because
      // activation happens from a trusted backend.
      try {
        await _paymentRepository.activatePayment(
          orderId: orderId,
          planName: tier.name,
          planDays: planDays ?? duration.months * 30,
        );
      } on PaymentException catch (e) {
        // TEMPORARY FALLBACK: If the backend /activate endpoint is not deployed
        // (404 / "endpoint not found"), activate directly from the client so
        // the payment flow works without a deployed backend.
        //
        // ⚠️ SECURITY WARNING: This lets users write their own subscription
        // document. Use this only for development/testing. For production,
        // deploy the backend in backend/vercel/ and remove this fallback.
        final isMissingEndpoint = e.message.contains('404') ||
            e.message.toLowerCase().contains('endpoint not found');

        if (isMissingEndpoint) {
          log('WARNING: Backend /activate endpoint not found. Activating '
              'subscription directly from client. This is insecure for '
              'production.');
        } else {
          rethrow;
        }
      }

      await _subscriptionRepository.activateSubscription(
        tier: tier,
        duration: duration,
        walletRef: orderId,
        days: planDays,
      );

      if (state.isTrial) {
        await markTrialUsed();
      }

      onActivate(tier, duration, orderId, days: planDays);
      state = state.copyWith(status: PaymentFlowStatus.success);
    } on PaymentException catch (e) {
      log('activatePlan error: ${e.message}');
      state = state.copyWith(
        status: PaymentFlowStatus.error,
        errorMessage: 'Payment verified but plan activation failed: ${e.message}',
      );
    } catch (e, s) {
      log('activatePlan error: $e', stackTrace: s);
      state = state.copyWith(
        status: PaymentFlowStatus.error,
        errorMessage: 'Payment verified but plan activation failed.',
      );
    }
  }

  /// Retries verification for a pending payment.
  Future<void> retryVerification() async {
    if (state.status == PaymentFlowStatus.pending ||
        state.status == PaymentFlowStatus.error) {
      await checkPaymentStatus();
    }
  }

  /// Marks the payment as cancelled.
  Future<void> cancelPayment() async {
    final orderId = state.walletRef;
    if (orderId != null) {
      try {
        await _paymentRepository.updatePaymentStatus(
          orderId,
          SubscriptionPaymentStatus.cancelled,
        );
      } catch (e, s) {
        log('cancelPayment error: $e', stackTrace: s);
      }
    }
    PaymentSession.instance.clear();
    state = state.copyWith(status: PaymentFlowStatus.cancelled);
  }
}
