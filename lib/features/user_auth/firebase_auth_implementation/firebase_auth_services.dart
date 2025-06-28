import 'package:firebase_auth/firebase_auth.dart';
import 'package:pos/database/db_helper.dart';
import 'package:pos/global/toast.dart';
import 'dart:async';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Stream to listen for authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Method to create a new user account with email and password
  Future<User?> signUpWithEmailAndPassword(
      String email, String password, String username) async {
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
        // Assuming DatabaseService has been implemented to handle Firestore interactions
        try {
          await DatabaseService(uid: user.uid)
              .updateProductData(username, 0, 100);
        } catch (e) {
          showToast(message: 'Failed to update user data: $e');
        }
        // Send email verification
        await user.sendEmailVerification();
        showToast(message: 'Verification email sent. Please check your inbox.');
      }

      // Step 3: Return the created User object
      return user;
    } on FirebaseAuthException catch (e) {
      // Handle Firebase-specific errors during account creation

      // Step 4: Check if the email is already in use
      if (e.code == 'email-already-in-use') {
        showToast(message: 'The email address is already in use.');
      } else if (e.code == 'invalid-email') {
        showToast(message: 'The email address is invalid.');
      } else if (e.code == 'weak-password') {
        showToast(message: 'The password is too weak.');
      } else {
        showToast(message: 'An error occurred: ${e.message}');
      }
    }

    // Step 5: Return null if account creation fails due to any exception
    return null;
  }

  /// Method to sign in an existing user with email and password
  Future<User?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      // Step 1: Attempt to sign in with provided email and password
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Step 2: Return the signed-in User object if successful
      User? user = credential.user;
      if (user != null && !user.emailVerified) {
        showToast(message: 'Please verify your email before signing in.');
        await user.sendEmailVerification();
        await _auth.signOut();
        return null;
      }
      return user;
    } on FirebaseAuthException catch (e) {
      // Handle Firebase-specific errors during sign-in

      // Step 3: Check for specific errors like user-not-found or wrong-password
      if (e.code == 'user-not-found' || e.code == 'wrong-password') {
        showToast(message: 'Invalid email or password.');
      } else if (e.code == 'too-many-requests') {
        showToast(message: 'Too many login attempts. Please try again later.');
      } else {
        showToast(message: 'An error occurred: ${e.message}');
      }
    }

    // Step 4: Return null if sign-in fails due to any exception
    return null;
  }

  /// Method to sign out the current user
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      showToast(message: 'Signed out successfully.');
    } catch (e) {
      showToast(message: 'Error signing out: $e');
    }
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
