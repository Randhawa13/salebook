import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/stubs/firebase_auth_stub.dart';

/// Lightweight signed-in user details backed by Firebase Authentication.
class AppUser {
  final String id;
  final String? displayName;
  final String? email;
  final String? photoUrl;

  const AppUser({
    required this.id,
    this.displayName,
    this.email,
    this.photoUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'displayName': displayName,
    'email': email,
    'photoUrl': photoUrl,
  };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    displayName: json['displayName'] as String?,
    email: json['email'] as String?,
    photoUrl: json['photoUrl'] as String?,
  );

  AppUser copyWith({
    String? id,
    String? displayName,
    String? email,
    String? photoUrl,
  }) => AppUser(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    email: email ?? this.email,
    photoUrl: photoUrl ?? this.photoUrl,
  );
}

/// Manages Firebase Authentication via Google Sign-In.
///
/// IMPORTANT:
/// - Add your Firebase configuration values to `lib/firebase_options.dart`.
/// - For Android, set `default_web_client_id` in
///   `android/app/src/main/res/values/strings.xml` to your Firebase Web client
///   ID.
/// - For iOS, set `GIDClientID` and the reversed client ID URL scheme in
///   `ios/Runner/Info.plist` to your Firebase iOS client ID.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  /// Returns the currently signed-in Firebase user, if any.
  AppUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    return user == null ? null : _mapFirebaseUser(user);
  }

  /// Loads the current Firebase session.
  ///
  /// Firebase Auth persists the session automatically, so this simply returns
  /// the cached current user.
  Future<AppUser?> loadUser() async => currentUser;

  /// Returns true if a Firebase user is currently signed in.
  Future<bool> isSignedIn() async => _firebaseAuth.currentUser != null;

  /// Signs the user in with Google and authenticates with Firebase.
  ///
  /// The returned [AppUser.id] is the Firebase UID, so every user has a stable
  /// unique identifier.
  Future<AppUser?> signInWithGoogle() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return null;

      final auth = await account.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: auth.idToken,
        accessToken: auth.accessToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw Exception('Firebase sign-in did not return a user.');
      }

      return _mapFirebaseUser(firebaseUser);
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase auth error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      rethrow;
    }
  }

  /// Signs the user out of Firebase and Google.
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Google sign-out error: $e');
    }
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      debugPrint('Firebase sign-out error: $e');
    }
  }

  AppUser _mapFirebaseUser(User user) => AppUser(
    id: user.uid,
    displayName: user.displayName,
    email: user.email,
    photoUrl: user.photoUrl,
  );
}
