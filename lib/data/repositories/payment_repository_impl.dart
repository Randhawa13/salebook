import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/payment_config.dart';
import '../../data/models/subscription_payment_model.dart';
import '../../domain/repositories/payment_repository.dart';
import '../../domain/services/payment_session.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final http.Client _httpClient;

  PaymentRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    http.Client? httpClient,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _httpClient = httpClient ?? http.Client();

  String? get _uid => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _paymentDoc(String orderId) {
    final uid = _uid;
    if (uid == null || uid.isEmpty) {
      throw PaymentException('User not authenticated');
    }
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('payments')
        .doc(orderId);
  }

  @override
  String generateOrderId(String planName, double amount) {
    return PaymentConfig.generateOrderId(planName, amount);
  }

  @override
  Future<String> createPaymentAttempt({
    required String planId,
    required String planName,
    required int amount,
  }) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) {
      throw PaymentException('User not authenticated');
    }

    final orderId = generateOrderId(planName, amount.toDouble());
    final now = DateTime.now();
    final payment = SubscriptionPaymentModel(
      walletRef: orderId,
      planId: planId,
      amount: amount,
      status: SubscriptionPaymentStatus.pending,
      createdAt: now,
      updatedAt: now,
      paymentMethod: 'UPI_QR',
    );

    final doc = _paymentDoc(orderId);
    final existing = await doc.get();
    if (existing.exists) {
      throw PaymentException('Duplicate order ID generated');
    }

    await doc.set(payment.toJson());

    PaymentSession.instance.start(
      orderId: orderId,
      planId: planId,
      amount: amount.toDouble(),
    );

    return orderId;
  }

  @override
  Future<SubscriptionPaymentStatus> verifyPayment(String orderId) async {
    if (!PaymentSession.instance.isActiveFor(orderId)) {
      throw PaymentException('Payment session expired or invalid');
    }

    final url = PaymentConfig.buildStatusUrl(orderId);

    try {
      final response = await _httpClient
          .get(url, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw PaymentException(
          'Verification returned status ${response.statusCode}',
        );
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final statusString = body['STATUS'] as String?;

      if (statusString == null) {
        // Fallback to legacy `status` field if Paytm-style field is missing.
        final legacyStatus = body['status'] as String?;
        if (legacyStatus == null) {
          throw PaymentException('Invalid verification response');
        }
        return SubscriptionPaymentStatusX.fromString(legacyStatus);
      }

      final status = SubscriptionPaymentStatusX.fromPaytmStatus(statusString);

      // Persist Paytm metadata on success.
      if (status == SubscriptionPaymentStatus.success) {
        await _paymentDoc(orderId).update({
          'txnId': body['TXNID'] as String?,
          'respMsg': body['RESPMSG'] as String?,
          'respCode': body['RESPCODE'] as String?,
          if (body['TXNDATE'] != null)
            'txnDate': _parseTxnDate(body['TXNDATE']),
          'updatedAt': Timestamp.fromDate(DateTime.now()),
        });
      }

      return status;
    } on FormatException catch (e, s) {
      log('Payment verification parse error: $e', stackTrace: s);
      throw PaymentException('Invalid verification response');
    } on TimeoutException {
      throw PaymentException('Verification timed out');
    } on PaymentException {
      rethrow;
    } catch (e, s) {
      log('Payment verification error: $e', stackTrace: s);
      throw PaymentException('Could not verify payment');
    }
  }

  Timestamp? _parseTxnDate(dynamic value) {
    if (value == null) return null;
    try {
      if (value is Timestamp) return value;
      final date = DateTime.tryParse(value.toString());
      if (date == null) return null;
      return Timestamp.fromDate(date);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> activatePayment({
    required String orderId,
    required String planName,
    required int planDays,
  }) async {
    if (!PaymentSession.instance.isActiveFor(orderId)) {
      throw PaymentException('Payment session expired or invalid');
    }

    final uid = _uid;
    if (uid == null || uid.isEmpty) {
      throw PaymentException('User not authenticated');
    }

    final url = PaymentConfig.buildActivateUrl(
      orderId: orderId,
      uid: uid,
      planName: planName,
      planDays: planDays,
    );

    try {
      final response = await _httpClient
          .get(url, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        final message = response.statusCode == 404
            ? 'Activation endpoint not found. Make sure the /activate route is deployed on your payment backend.'
            : 'Activation returned status ${response.statusCode}';
        throw PaymentException(message);
      }
    } on TimeoutException {
      throw PaymentException('Activation timed out');
    } on PaymentException {
      rethrow;
    } catch (e, s) {
      log('Payment activation error: $e', stackTrace: s);
      throw PaymentException('Could not activate plan');
    }
  }

  @override
  Future<void> updatePaymentStatus(
    String orderId,
    SubscriptionPaymentStatus status,
  ) async {
    await _paymentDoc(orderId).update({
      'status': status.value,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }
}
