/// In-memory manager for an active UPI payment attempt.
///
/// A session is valid for [validDuration] (5 minutes) from creation. It is used
/// to prevent stale or reused order IDs from being verified/activated.
class PaymentSession {
  PaymentSession._();

  static final PaymentSession _instance = PaymentSession._();
  static PaymentSession get instance => _instance;

  static const Duration validDuration = Duration(minutes: 5);

  String? _orderId;
  String? _planId;
  double? _amount;
  DateTime? _createdAt;

  /// Starts a new payment session.
  void start({
    required String orderId,
    required String planId,
    required double amount,
  }) {
    _orderId = orderId;
    _planId = planId;
    _amount = amount;
    _createdAt = DateTime.now();
  }

  /// Clears the current session.
  void clear() {
    _orderId = null;
    _planId = null;
    _amount = null;
    _createdAt = null;
  }

  /// Whether a non-expired session exists for [orderId].
  bool isActiveFor(String orderId) {
    return _orderId == orderId && isValid;
  }

  /// Whether the current session exists and has not expired.
  bool get isValid {
    final createdAt = _createdAt;
    if (createdAt == null) return false;
    return DateTime.now().difference(createdAt) < validDuration;
  }

  /// The currently tracked order ID.
  String? get orderId => _orderId;

  /// The currently tracked plan ID.
  String? get planId => _planId;

  /// The amount associated with the current session.
  double? get amount => _amount;

  /// When the current session was created.
  DateTime? get createdAt => _createdAt;

  /// Remaining validity time, or [Duration.zero] if expired/missing.
  Duration get timeRemaining {
    final createdAt = _createdAt;
    if (createdAt == null) return Duration.zero;
    final remaining = validDuration - DateTime.now().difference(createdAt);
    return remaining.isNegative ? Duration.zero : remaining;
  }
}
