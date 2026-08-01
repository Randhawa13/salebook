import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/stubs/firebase_auth_stub.dart';
import '../../data/models/user_subscription_model.dart';
import '../../domain/providers/subscription_provider.dart';
import '../../domain/repositories/subscription_repository.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  SubscriptionRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _subscriptionDoc(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  @override
  Future<UserSubscriptionModel?> getSubscription(String uid) async {
    final doc = await _subscriptionDoc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserSubscriptionModel.fromJson(doc.data()!);
  }

  @override
  Future<void> activateSubscription({
    required SubscriptionTier tier,
    required SubscriptionDuration duration,
    required String walletRef,
    int? days,
  }) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) {
      throw Exception('User not authenticated');
    }

    final now = DateTime.now();
    final expiry = days != null
        ? now.add(Duration(days: days))
        : DateTime(now.year, now.month + duration.months, now.day);

    final subscription = UserSubscriptionModel(
      plan: tier.name,
      billingCycle: duration.name,
      startDate: now,
      expiryDate: expiry,
      paymentStatus: 'active',
      walletRef: walletRef,
    );

    await _subscriptionDoc(uid).set(
      subscription.toJson(),
      SetOptions(merge: true),
    );
  }

  @override
  Future<bool> hasUsedTrial(String uid) async {
    final doc = await _subscriptionDoc(uid).get();
    if (!doc.exists || doc.data() == null) return false;
    return doc.data()?['trialUsed'] as bool? ?? false;
  }

  @override
  Future<void> markTrialUsed(String uid) async {
    await _subscriptionDoc(uid).set(
      {'trialUsed': true},
      SetOptions(merge: true),
    );
  }

}
