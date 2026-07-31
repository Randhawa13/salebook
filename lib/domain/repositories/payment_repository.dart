import '../../data/models/subscription_payment_model.dart';

/// Exception thrown when a payment operation fails.
class PaymentException implements Exception {
  final String message;
  PaymentException(this.message);

  @override
  String toString() => 'PaymentException: $message';
}

/// Repository for creating and verifying subscription payments.
abstract class PaymentRepository {
  /// Generates a unique order ID for a payment attempt.
  String generateOrderId(String planName, double amount);

  /// Creates a pending payment document in Firestore before showing the
  /// payment QR. Returns the generated [orderId].
  Future<String> createPaymentAttempt({
    required String planId,
    required String planName,
    required int amount,
  });

  /// Calls the configured status endpoint and returns the current payment status.
  Future<SubscriptionPaymentStatus> verifyPayment(String orderId);

  /// Calls the activation endpoint to activate the user's plan.
  Future<void> activatePayment({
    required String orderId,
    required String planName,
    required int planDays,
  });

  /// Updates the payment status in Firestore.
  Future<void> updatePaymentStatus(
    String orderId,
    SubscriptionPaymentStatus status,
  );
}
