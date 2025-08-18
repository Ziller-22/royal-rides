import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/services/auth_service.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';

/// Authentication Provider
/// Manages authentication state and user data throughout the app
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;
  
  User? _user;
  UserModel? _userModel;
  bool _isLoading = false;
  bool _isGuestMode = false;
  String? _error;

  // Getters
  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  bool get isGuestMode => _isGuestMode;
  String? get error => _error;
  bool get isAuthenticated => _user != null && !_isGuestMode;
  bool get isGuest => _isGuestMode;

  AuthProvider() {
    _initializeAuth();
  }

  /// Initialize authentication state
  void _initializeAuth() {
    // Listen to auth state changes
    _authService.authStateChanges.listen((User? user) async {
      _user = user;
      
      if (user != null) {
        // Load user model from Firestore
        _userModel = await _authService.getUserDocument(user.uid);
        _isGuestMode = false;
      } else {
        _userModel = null;
        _isGuestMode = await _authService.isGuestMode;
      }
      
      notifyListeners();
    });
  }

  /// Sign in with email and password
  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _clearError();
      
      await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Create account with email and password
  Future<bool> createAccount({
    required String email,
    required String password,
    required String displayName,
    String? phoneNumber,
  }) async {
    try {
      _setLoading(true);
      _clearError();
      
      await _authService.createUserWithEmailAndPassword(
        email: email,
        password: password,
        displayName: displayName,
        phoneNumber: phoneNumber,
      );
      
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    try {
      _setLoading(true);
      _clearError();
      
      await _authService.signInWithGoogle();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Continue as guest
  Future<void> continueAsGuest() async {
    try {
      _setLoading(true);
      _clearError();
      
      await _authService.continueAsGuest();
      _isGuestMode = true;
      _user = null;
      _userModel = null;
      
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      _setLoading(true);
      _clearError();
      
      await _authService.signOut();
      _user = null;
      _userModel = null;
      _isGuestMode = false;
      
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// Reset password
  Future<bool> resetPassword(String email) async {
    try {
      _setLoading(true);
      _clearError();
      
      await _authService.resetPassword(email);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    String? displayName,
    String? phoneNumber,
    String? photoUrl,
  }) async {
    try {
      _setLoading(true);
      _clearError();
      
      await _authService.updateUserProfile(
        displayName: displayName,
        phoneNumber: phoneNumber,
        photoUrl: photoUrl,
      );
      
      // Reload user model
      if (_user != null) {
        _userModel = await _authService.getUserDocument(_user!.uid);
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete account
  Future<bool> deleteAccount() async {
    try {
      _setLoading(true);
      _clearError();
      
      await _authService.deleteAccount();
      _user = null;
      _userModel = null;
      _isGuestMode = false;
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get user display name
  String get displayName {
    if (_userModel?.displayName?.isNotEmpty == true) {
      return _userModel!.displayName!;
    }
    if (_user?.displayName?.isNotEmpty == true) {
      return _user!.displayName!;
    }
    if (_user?.email?.isNotEmpty == true) {
      return _user!.email!.split('@').first;
    }
    if (_isGuestMode) {
      return 'Guest User';
    }
    return 'User';
  }

  /// Get user email
  String get email {
    return _userModel?.email ?? _user?.email ?? '';
  }

  /// Get user phone number
  String get phoneNumber {
    return _userModel?.phoneNumber ?? _user?.phoneNumber ?? '';
  }

  /// Get user photo URL
  String get photoUrl {
    return _userModel?.photoUrl ?? _user?.photoURL ?? '';
  }

  /// Check if user can access history
  bool get canAccessHistory => isAuthenticated && !isGuest;

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String errorMessage) {
    _error = errorMessage;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear error (public method)
  void clearError() => _clearError();
}