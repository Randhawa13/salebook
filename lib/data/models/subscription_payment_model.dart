import 'package:cloud_firestore/cloud_firestore.dart';

/// Status of a subscription payment attempt.
enum SubscriptionPaymentStatus {
  pending,
  success,
  failed,
  cancelled,
}

extension SubscriptionPaymentStatusX on SubscriptionPaymentStatus {
  String get value => name;

  static SubscriptionPaymentStatus fromString(String? value) {
    return SubscriptionPaymentStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SubscriptionPaymentStatus.pending,
    );
  }

  /// Maps Paytm-style status strings to our enum.
  static SubscriptionPaymentStatus fromPaytmStatus(String? status) {
    switch (status?.toUpperCase()) {
      case 'TXN_SUCCESS':
        return SubscriptionPaymentStatus.success;
      case 'TXN_FAILURE':
        return SubscriptionPaymentStatus.failed;
      case 'PENDING':
      default:
        return SubscriptionPaymentStatus.pending;
    }
  }
}

/// Firestore document stored under `users/{uid}/payments/{orderId}`.
class SubscriptionPaymentModel {
  final String walletRef;
  final String planId;
  final int amount;
  final SubscriptionPaymentStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String paymentMethod;

  /// Paytm transaction ID returned after a successful payment.
  final String? txnId;

  /// Paytm response message.
  final String? respMsg;

  /// Paytm response code.
  final String? respCode;

  /// Paytm transaction date/time.
  final DateTime? txnDate;

  const SubscriptionPaymentModel({
    required this.walletRef,
    required this.planId,
    required this.amount,
    this.status = SubscriptionPaymentStatus.pending,
    required this.createdAt,
    required this.updatedAt,
    this.paymentMethod = 'UPI_QR',
    this.txnId,
    this.respMsg,
    this.respCode,
    this.txnDate,
  });

  SubscriptionPaymentModel copyWith({
    SubscriptionPaymentStatus? status,
    DateTime? updatedAt,
    String? txnId,
    String? respMsg,
    String? respCode,
    DateTime? txnDate,
  }) {
    return SubscriptionPaymentModel(
      walletRef: walletRef,
      planId: planId,
      amount: amount,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      paymentMethod: paymentMethod,
      txnId: txnId ?? this.txnId,
      respMsg: respMsg ?? this.respMsg,
      respCode: respCode ?? this.respCode,
      txnDate: txnDate ?? this.txnDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'walletRef': walletRef,
      'planId': planId,
      'amount': amount,
      'status': status.value,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'paymentMethod': paymentMethod,
      if (txnId != null) 'txnId': txnId,
      if (respMsg != null) 'respMsg': respMsg,
      if (respCode != null) 'respCode': respCode,
      if (txnDate != null) 'txnDate': Timestamp.fromDate(txnDate!),
    };
  }

  factory SubscriptionPaymentModel.fromJson(Map<String, dynamic> json) {
    DateTime _dateTime(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.parse(value);
      return DateTime.now();
    }

    return SubscriptionPaymentModel(
      walletRef: json['walletRef'] as String? ?? '',
      planId: json['planId'] as String? ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      status: SubscriptionPaymentStatusX.fromString(json['status'] as String?),
      createdAt: _dateTime(json['createdAt']),
      updatedAt: _dateTime(json['updatedAt']),
      paymentMethod: json['paymentMethod'] as String? ?? 'UPI_QR',
      txnId: json['txnId'] as String?,
      respMsg: json['respMsg'] as String?,
      respCode: json['respCode'] as String?,
      txnDate: json['txnDate'] != null ? _dateTime(json['txnDate']) : null,
    );
  }
}
