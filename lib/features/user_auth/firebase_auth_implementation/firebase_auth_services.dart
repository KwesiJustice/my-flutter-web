import 'package:firebase_auth/firebase_auth.dart';
// import 'package:pos/database/db_helper.dart';
import 'package:pos/global/toast.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:get_it/get_it.dart';
// import 'package:pos/services/auth_services.dart';

class FirebaseAuthService {
  /// Admin-only: Remove a role from another user
  Future<void> removeRoleFromUser({required String userId, required String role}) async {
    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
    await userDoc.set({
      'roles': FieldValue.arrayRemove([role])
    }, SetOptions(merge: true));
  }
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // final AuthService _authService = GetIt.instance<AuthService>();



  /// Stream to listen for authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Method to create a new user account with email and password
  Future<User?> signUpWithEmailAndPassword(
      String email, String password, String username, {List<String>? roles}) async {
    try {
      // Step 1: Attempt to create a new user with provided email and password
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Step 2: Get the created user
      User? user = credential.user;

      // If user is created, update user data in Firestore
      if (user != null) {
        // Set roles array (default to ['customer'] if not provided)
        final userRoles = roles ?? ['customer'];
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'username': username,
          'email': email,
          'roles': userRoles,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        // Send email verification
        await user.sendEmailVerification();
        showToast(message: 'Verification email sent. Please check your inbox.');
      }

      // Step 3: Return the created User object
      return user;
    } on FirebaseAuthException catch (e) {
      // Handle Firebase-specific errors during account creation
      if (e.code == 'email-already-in-use') {
        showToast(message: 'The email address is already in use.');
      } else if (e.code == 'invalid-email') {
        showToast(message: 'The email address is invalid.');
      } else if (e.code == 'weak-password') {
        showToast(message: 'The password is too weak.');
      } else {
        showToast(message: 'An error occurred: ${e.message}');
      }
    }
    // Step 5: Return null if account creation fails due to any exception
    return null;
  }

  /// Method to sign in an existing user with email and password
  /// Returns a map with user and role if successful, or null if failed.
  Future<Map<String, dynamic>?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      // Step 1: Attempt to sign in with provided email and password
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = credential.user;
      if (user != null) {
        // Fetch user roles from Firestore
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        List<String> roles = ['customer'];
        if (userDoc.exists && userDoc.data() != null && userDoc.data()!.containsKey('roles')) {
          final docRoles = userDoc['roles'];
          if (docRoles is List) {
            roles = List<String>.from(docRoles);
          }
        }
        return {'user': user, 'roles': roles};
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'wrong-password') {
        showToast(message: 'Invalid email or password.');
      } else if (e.code == 'too-many-requests') {
        showToast(message: 'Too many login attempts. Please try again later.');
      } else {
        showToast(message: 'An error occurred: ${e.message}');
      }
    }
    return null;
  }

  /// Admin-only: Add a role to another user
  Future<void> addRoleToUser({required String userId, required String role}) async {
    final userDoc = FirebaseFirestore.instance.collection('users').doc(userId);
    await userDoc.set({
      'roles': FieldValue.arrayUnion([role])
    }, SetOptions(merge: true));
  }

  /// Method to sign out the current user
  Future<void> signOut() async {
    await _auth.signOut();
    showToast(message: 'Signed out successfully.');
    // Clear remembered email
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('remembered_email');
  }

  /// Method to send a password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      showToast(message: 'Password reset email sent.');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        showToast(message: 'No user found for that email.');
      } else {
        showToast(message: 'Error: ${e.message}');
      }
    }
  }

  /// Method to delete the current user
  Future<void> deleteAccount() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        await user.delete();
        showToast(message: 'Account deleted successfully.');
      } else {
        showToast(message: 'No user is currently signed in.');
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        showToast(message: 'Please re-authenticate and try again.');
      } else {
        showToast(message: 'Error deleting account: ${e.message}');
      }
    }
  }

  /// Method to update the user's display name
  Future<void> updateDisplayName(String displayName) async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        await user.updateDisplayName(displayName);
        await user.reload();
        showToast(message: 'Display name updated.');
      }
    } catch (e) {
      showToast(message: 'Error updating display name: $e');
    }
  }

  /// Method to fetch the current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }
}
