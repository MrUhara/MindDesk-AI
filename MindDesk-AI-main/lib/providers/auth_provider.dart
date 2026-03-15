/// auth_provider.dart
/// State management for the authentication flow using Provider.
/// Manages the current user state, loading indicators, and auth errors.

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

/// Possible states of the authentication process
enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  // ─── State Variables ──────────────────────────────────────────────────
  UserModel? _user;           // The currently logged-in user (null if not logged in)
  AuthStatus _status = AuthStatus.unknown;
  bool _isLoading = false;    // True while waiting for Firebase response
  String? _errorMessage;      // Holds the last error message or null

  // ─── Getters ──────────────────────────────────────────────────────────
  UserModel? get user => _user;
  AuthStatus get status => _status;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  // ─── Constructor: Listen to Firebase auth state changes ───────────────
  AuthProvider() {
    // Check for an existing session immediately at startup
    final firebaseUser = _authService.currentUser;
    if (firebaseUser != null) {
      _status = AuthStatus.authenticated;
      // Fetch profile in the background
      _fetchProfile(firebaseUser.uid);
    } else {
      _status = AuthStatus.unauthenticated;
    }
    _listenToAuthChanges();
  }

  /// Subscribes to Firebase's auth stream.
  void _listenToAuthChanges() {
    _authService.authStateChanges.listen((User? firebaseUser) async {
      if (firebaseUser != null) {
        await _fetchProfile(firebaseUser.uid);
      } else {
        _user = null;
        _status = AuthStatus.unauthenticated;
        notifyListeners();
      }
    });
  }

  Future<void> _fetchProfile(String uid) async {
    final profile = await _authService.getUserProfile(uid);
    if (profile != null) {
      _user = profile;
    } else {
      // Create a fallback model if Firestore profile is missing
      final firebaseUser = _authService.currentUser;
      _user = UserModel(
        uid: uid,
        name: firebaseUser?.displayName ?? 'Student',
        email: firebaseUser?.email ?? '',
        createdAt: DateTime.now(),
      );
    }
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  // ─── Sign Up ──────────────────────────────────────────────────────────
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      _user = await _authService.signUp(
        name: name,
        email: email,
        password: password,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Login ────────────────────────────────────────────────────────────
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      _user = await _authService.login(email: email, password: password);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Password Reset ───────────────────────────────────────────────────
  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.sendPasswordReset(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Update Password ──────────────────────────────────────────────────
  Future<bool> changePassword(String newPassword) async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.updatePassword(newPassword);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Update Profile ───────────────────────────────────────────────────
  Future<bool> updateProfile({String? name, String? university}) async {
    if (_user == null) return false;
    _setLoading(true);
    _clearError();
    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (university != null) updates['university'] = university;

      await _authService.updateUserProfile(_user!.uid, updates);

      // Fetch fresh profile data
      _user = await _authService.getUserProfile(_user!.uid);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ─── Sign Out ─────────────────────────────────────────────────────────
  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // ─── Helpers ──────────────────────────────────────────────────────────
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  /// Clears the error message (called after error is displayed)
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
