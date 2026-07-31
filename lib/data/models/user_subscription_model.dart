import 'package:cloud_firestore/cloud_firestore.dart';

/// Active subscription document stored under `users/{uid}`.
class UserSubscriptionModel {
  final String plan;
  final String billingCycle;
  final DateTime startDate;
  final DateTime expiryDate;
  final String paymentStatus;
  final String walletRef;
  final bool trialUsed;

  const UserSubscriptionModel({
    required this.plan,
    required this.billingCycle,
    required this.startDate,
    required this.expiryDate,
    this.paymentStatus = 'active',
    required this.walletRef,
    this.trialUsed = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'plan': plan,
      'billingCycle': billingCycle,
      'startDate': Timestamp.fromDate(startDate),
      'expiryDate': Timestamp.fromDate(expiryDate),
      'paymentStatus': paymentStatus,
      'walletRef': walletRef,
      'trialUsed': trialUsed,
    };
  }

  factory UserSubscriptionModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDateTime(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.parse(value);
      return DateTime.now();
    }

    return UserSubscriptionModel(
      plan: json['plan'] as String? ?? '',
      billingCycle: json['billingCycle'] as String? ?? '',
      startDate: parseDateTime(json['startDate']),
      expiryDate: parseDateTime(json['expiryDate']),
      paymentStatus: json['paymentStatus'] as String? ?? 'active',
      walletRef: json['walletRef'] as String? ?? '',
      trialUsed: json['trialUsed'] as bool? ?? false,
    );
  }
}
