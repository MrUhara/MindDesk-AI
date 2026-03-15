/// auth_service.dart
/// Handles all Firebase Authentication operations for MindDesk AI.
/// This service is the single source of truth for authentication state.
///
/// Operations:
///   - Sign up with email & password
///   - Login with email & password
///   - Send password reset email
///   - Sign out
///   - Stream current auth state

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';

class AuthService {
  // Firebase Auth instance — singleton via Firebase SDK
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─── Auth State Stream ────────────────────────────────────────────────
  /// Stream that emits the current Firebase [User] or null when logged out.
  /// Used by the app's root widget to decide which screen to show.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Returns the currently logged-in Firebase user (or null)
  User? get currentUser => _auth.currentUser;

  // ─── Sign Up ──────────────────────────────────────────────────────────
  /// Creates a new user account with Firebase Auth and saves their
  /// profile information to Firestore under the 'users' collection.
  Future<UserModel?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // Step 1: Create account with Firebase Auth
      final UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Step 2: Update display name in Firebase Auth profile
      await credential.user?.updateDisplayName(name);

      // Step 3: Save user data to Firestore
      final UserModel user = UserModel(
        uid: credential.user!.uid,
        name: name,
        email: email.trim(),
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.colUsers)
          .doc(user.uid)
          .set(user.toMap());

      return user;
    } on FirebaseAuthException catch (e) {
      // Re-throw with a human-readable message
      throw _handleAuthException(e);
    }
  }

  // ─── Login ────────────────────────────────────────────────────────────
  /// Signs in an existing user with their email and password.
  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential =
          await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Fetch the user profile from Firestore
      final doc = await _firestore
          .collection(AppConstants.colUsers)
          .doc(credential.user!.uid)
          .get();

      if (doc.exists) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }

      return null;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ─── Get User Profile ─────────────────────────────────────────────────
  /// Fetches the user's profile from Firestore using their UID.
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.colUsers)
          .doc(uid)
          .get();

      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ─── Password Reset ───────────────────────────────────────────────────
  /// Sends a password reset email to the given address.
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ─── Update User Profile ──────────────────────────────────────────────
  /// Updates the user's information in Firestore and Firebase Auth profile.
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection(AppConstants.colUsers)
          .doc(uid)
          .update(data);

      if (data.containsKey('name')) {
        await _auth.currentUser?.updateDisplayName(data['name']);
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Failed to update profile: $e';
    }
  }

  // ─── Update Password ──────────────────────────────────────────────────
  /// Updates the current user's password in Firebase Auth.
  Future<void> updatePassword(String newPassword) async {
    try {
      await _auth.currentUser?.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Failed to update password: $e';
    }
  }

  // ─── Sign Out ─────────────────────────────────────────────────────────
  /// Signs the current user out from Firebase Auth.
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ─── Error Handling ───────────────────────────────────────────────────
  /// Converts Firebase error codes into user-friendly messages.
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return e.message ?? 'An unexpected error occurred.';
    }
  }
}
