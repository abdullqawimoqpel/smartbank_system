import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Thin wrapper around Firebase Authentication.
///
/// Provides cloud identity management alongside the existing local
/// authentication (salted SHA-256 via SecurityService). Firebase Auth
/// runs in parallel — local login continues to work offline.
class FirebaseAuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Currently signed-in Firebase user (null if not signed in).
  User? get currentUser => _auth.currentUser;

  /// Whether a user is currently signed into Firebase.
  bool get isSignedIn => _auth.currentUser != null;

  /// Stream of authentication state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Create a new Firebase Auth account with email & password.
  /// Returns the Firebase UID on success.
  Future<String?> signUp(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user?.uid;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthService.signUp error: ${e.code} - ${e.message}');
      return null;
    } catch (e) {
      debugPrint('FirebaseAuthService.signUp unexpected error: $e');
      return null;
    }
  }

  /// Sign in with email & password.
  /// Returns the Firebase UID on success.
  Future<String?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user?.uid;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthService.signIn error: ${e.code} - ${e.message}');
      return null;
    } catch (e) {
      debugPrint('FirebaseAuthService.signIn unexpected error: $e');
      return null;
    }
  }

  /// Sign out of Firebase Auth.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('FirebaseAuthService.signOut error: $e');
    }
  }

  /// Send password reset email.
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } catch (e) {
      debugPrint('FirebaseAuthService.sendPasswordResetEmail error: $e');
      return false;
    }
  }

  /// Delete the currently signed-in user's Firebase Auth account.
  Future<bool> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
      return true;
    } catch (e) {
      debugPrint('FirebaseAuthService.deleteAccount error: $e');
      return false;
    }
  }
}
