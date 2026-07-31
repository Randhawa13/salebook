import 'dart:math' as math;

/// Payment configuration for the UPI QR + Paytm merchant verification flow.
///
/// The app generates a dynamic `upi://pay` QR code locally, the user pays via
/// any UPI app, and then we poll the Vercel backend to verify and activate the
/// subscription.
class PaymentConfig {
  PaymentConfig._();

  /// Merchant ID supplied by Paytm.
  static const String merchantId = 'BoHVia46187432193624';

  /// Paytm UPI Virtual Payment Address (VPA) where payments are received.
  static const String merchantVpa = 'paytm.s1h6pq4@pty';

  /// Name shown to the payer inside the UPI app.
  static const String merchantName = 'SaleBook';

  /// Merchant category code (software / digital services).
  static const String merchantCategoryCode = '5732';

  /// Base URL for the payment/verification backend hosted on Vercel.
  static const String _baseUrl = 'https://payment-info-api.vercel.app';

  /// Polling configuration for payment verification.
  static const int verificationMaxAttempts = 12;
  static const Duration verificationInterval = Duration(seconds: 5);
  static const Duration verificationTimeout = Duration(minutes: 2);

  /// Builds the status-check URL for a given order id.
  static Uri buildStatusUrl(String orderId) => Uri.parse(
        '$_baseUrl/?MID=$merchantId&ORDERID=$orderId',
      );

  /// Builds the plan-activation URL.
  static Uri buildActivateUrl({
    required String orderId,
    required String uid,
    required String planName,
    required int planDays,
  }) =>
      Uri.parse(
        '$_baseUrl/activate?'
        'MID=$merchantId'
        '&ORDERID=$orderId'
        '&UID=$uid'
        '&PLAN_NAME=${Uri.encodeComponent(planName)}'
        '&PLAN_DAYS=$planDays',
      );

  /// Generates a unique order ID.
  ///
  /// Format: `PT<3-char plan code><base36 timestamp><4-digit random>`.
  static String generateOrderId(String planName, double amount) {
    final timestamp =
        DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase();
    final random = (1000 + math.Random().nextInt(9000)).toString();
    final sanitizedPlan = planName
        .replaceAll(' ', '')
        .substring(0, planName.replaceAll(' ', '').length.clamp(0, 3))
        .toUpperCase();
    return 'PT$sanitizedPlan$timestamp$random';
  }

  /// Builds the UPI QR payload (`upi://pay`) for the given order.
  static String buildUpiQrData(String orderId, double amount) {
    final params = {
      'pa': merchantVpa,
      'pn': merchantName,
      'am': amount.toStringAsFixed(2),
      'cu': 'INR',
      'tn': orderId,
      'tr': orderId,
      'mc': merchantCategoryCode,
    };

    final query = params.entries
        .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');

    return 'upi://pay?$query';
  }
}
