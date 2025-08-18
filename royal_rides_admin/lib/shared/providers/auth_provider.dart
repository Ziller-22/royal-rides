import 'package:flutter/material.dart';

/// Admin Auth Provider - Simple implementation
class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  Future<bool> signIn(String email, String password) async {
    // Simple admin check - in production, use proper Firebase Admin Auth
    if (email == 'admin@royalrides.com' && password == 'admin123') {
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void signOut() {
    _isAuthenticated = false;
    notifyListeners();
  }
}