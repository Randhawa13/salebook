import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/account_switch_service.dart';
import '../services/auth_service.dart';
import 'company_provider.dart';
import 'customer_provider.dart';
import 'product_provider.dart';
import 'invoice_provider.dart';
import 'purchase_provider.dart';
import 'expense_provider.dart';
import 'credit_note_provider.dart';
import 'debit_note_provider.dart';
import 'stock_adjustment_provider.dart';
import 'delivery_challan_provider.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AppUser?>((ref) {
  return AuthNotifier(ref: ref);
});

class AuthNotifier extends StateNotifier<AppUser?> {
  final AuthService _authService = AuthService.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final Ref _ref;
  StreamSubscription<User?>? _authStateSubscription;

  AuthNotifier({required Ref ref})
      : _ref = ref,
        super(AuthService.instance.currentUser) {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _authStateSubscription = _firebaseAuth.authStateChanges().listen(
      (user) {
        state = user == null ? null : _authService.currentUser;
      },
      onError: (Object error) {
        state = null;
      },
    );
  }

  Future<bool> isSignedIn() async => _authService.isSignedIn();

  Future<AppUser?> signInWithGoogle() async {
    final user = await _authService.signInWithGoogle();
    if (user != null) {
      await AccountSwitchService.instance.restoreAccountData(user.id);
      _invalidateDataProviders();
    }
    state = user;
    return user;
  }

  Future<void> signOut() async {
    await AccountSwitchService.instance.clearLocalAccountData();
    _invalidateDataProviders();
    await _authService.signOut();
    state = null;
  }

  /// Invalidates all local-data providers so the UI rebuilds from the
  /// database after an account switch. These providers do not depend on
  /// [authProvider], so this is safe.
  void _invalidateDataProviders() {
    _ref.invalidate(companyProvider);
    _ref.invalidate(customerProvider);
    _ref.invalidate(productProvider);
    _ref.invalidate(invoiceProvider);
    _ref.invalidate(purchaseProvider);
    _ref.invalidate(expenseProvider);
    _ref.invalidate(creditNoteProvider);
    _ref.invalidate(debitNoteProvider);
    _ref.invalidate(stockAdjustmentProvider);
    _ref.invalidate(deliveryChallanProvider);
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }
}
