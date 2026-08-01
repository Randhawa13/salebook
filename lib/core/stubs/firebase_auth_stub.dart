// Stub of the bits of `package:firebase_auth` that SaleBook uses, used
// for desktop / Windows builds where the real firebase_auth plugin
// fails to compile on MSVC 14.3x+.
//
// Selected via conditional imports:
//   import 'firebase_auth_stub.dart'
//     if (dart.library.html) 'firebase_auth_mobile.dart'
//     if (dart.library.io)   'firebase_auth_mobile.dart';
//
// The stub returns the same types (`User`, `UserCredential`,
// `FirebaseAuthException`) so callers compile unchanged — they just
// get back nulls / "not available" errors at runtime.

class User {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  const User({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
  });
}

class UserCredential {
  final User? user;
  const UserCredential({this.user});
}

class FirebaseAuthException implements Exception {
  final String code;
  final String? message;
  FirebaseAuthException(this.code, [this.message]);

  @override
  String toString() => 'FirebaseAuthException($code, $message)';
}

class AdditionalUserInfo {
  final bool isNewUser;
  const AdditionalUserInfo({required this.isNewUser});
}

class OAuthCredential {
  final String? accessToken;
  final String? idToken;
  const OAuthCredential({this.accessToken, this.idToken});
}

class FirebaseAuth {
  static FirebaseAuth instance = FirebaseAuth._();
  FirebaseAuth._();

  Stream<User?> authStateChanges() => const Stream.empty();
  Stream<User?> userChanges() => const Stream.empty();
  User? get currentUser => null;

  Future<UserCredential> signInWithCredential(OAuthCredential credential) async {
    throw FirebaseAuthException(
      'not-available',
      'Firebase sign-in is not available in this build.',
    );
  }

  Future<void> signOut() async {}

  Future<UserCredential> signInWithCustomToken(String token) async {
    throw FirebaseAuthException('not-available', 'Not available.');
  }
}

class GoogleAuthProvider {
  static OAuthCredential credential({
    String? accessToken,
    String? idToken,
  }) =>
      OAuthCredential(accessToken: accessToken, idToken: idToken);
}

class EmailAuthProvider {
  static OAuthCredential credential({String? email, String? password}) =>
      const OAuthCredential();
}

class PhoneAuthProvider {
  static Future<void> verifyPhoneNumber({
    String? phoneNumber,
    Duration timeout = const Duration(seconds: 30),
    required Function(String) codeSent,
    required Function(FirebaseAuthException) verificationFailed,
  }) async {
    verificationFailed(
      FirebaseAuthException('not-available', 'Not available.'),
    );
  }
}
