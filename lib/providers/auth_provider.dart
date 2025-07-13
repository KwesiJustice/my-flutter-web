import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:flutter/material.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/firebase_auth_services.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider with ChangeNotifier {

  AuthProvider(this._authService) {
    // Listen to auth state changes to automatically update the UI
    _authStateSubscription = 
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }
  final FirebaseAuthService _authService;
  auth.User? _user;
  List<String> _userRoles = [];
  AuthStatus _authStatus = AuthStatus.unknown;
  late final StreamSubscription<auth.User?> _authStateSubscription;

  // Loading and error state for UI feedback
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  auth.User? get user => _user;
  List<String> get roles => _userRoles;
  AuthStatus get authStatus => _authStatus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  @override
  void dispose() {
    _authStateSubscription.cancel();
    super.dispose();
  }

  Future<void> _onAuthStateChanged(auth.User? user) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (user == null) {
      _user = null;
      _userRoles = [];
      _authStatus = AuthStatus.unauthenticated;
    } else {
      _user = user;
      try {
        final userDoc = await _authService.getUserDocument(user.uid);
        if (userDoc != null && userDoc.exists) {
          final data = userDoc.data();
          if (data != null && data['roles'] is List) {
            _userRoles = List<String>.from(data['roles']);
          } else {
            _userRoles = ['customer'];
          }
        } else {
          _userRoles = ['customer'];
        }
        _authStatus = AuthStatus.authenticated;
      } catch (e) {
        _userRoles = ['customer'];
        _authStatus = AuthStatus.unauthenticated;
        _errorMessage = 'Failed to fetch user roles: $e';
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signIn(BuildContext context, String email,
  String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.signInWithEmailAndPassword(context, email, password);
      // Auth state listener will update the rest
    } catch (e) {
      _errorMessage = 'Sign in failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut(BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.signOut(context);
      // Auth state listener will update the rest
    } catch (e) {
      _errorMessage = 'Sign out failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  bool hasRole(String role) {
    return _userRoles.contains(role);
  }
}