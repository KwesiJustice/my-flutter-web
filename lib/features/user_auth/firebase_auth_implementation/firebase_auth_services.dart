import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:logger/logger.dart';
import 'package:pos/global/toast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseAuthService {

  FirebaseAuthService(
      {FirebaseAuth? auth, FirebaseFirestore? firestore, GoogleSignIn? googleSignIn})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;
  final Logger _logger = Logger();
  /// Stream to listen for authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Method to create a new user account with email and password
  Future<User?> signUpWithEmailAndPassword(
      context, String email, String password, String username, {List<String>? roles}) async {
    try {
      // Step 1: Attempt to create a new user with provided email and password
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Step 2: Get the created user
      final User? user = credential.user;

      // If user is created, update user data in Firestore
      if (user != null) {
        // Set roles array (default to ['customer'] if not provided)
        final userRoles = roles ?? <String>['customer'];
        await _firestore.collection('users').doc(user.uid).set({
          'username': username,
          'email': email,
          'roles': userRoles,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        // Send email verification
        await user.sendEmailVerification();
        showToast(context: context, message: 'Verification email sent. Please check your inbox.');
      }

      // Step 3: Return the created User object
      return user;
    } on FirebaseAuthException catch (e) {
      // Handle Firebase-specific errors during account creation
      if (e.code == 'email-already-in-use') {
        showToast(context: context, message: 'The email address is already in use.');
      } else if (e.code == 'invalid-email') {
        showToast(context: context, message: 'The email address is invalid.');
      } else if (e.code == 'weak-password') {
        showToast(context: context, message: 'The password is too weak.');
      } else {
        showToast(context: context, message: 'An error occurred: ${e.message}');
      }
      _logger.e('Sign-up error', error: e);
    }
    // Step 5: Return null if account creation fails due to any exception
    return null;
  }

  /// Method to sign in an existing user with email and password
  /// Returns a map with user and role if successful, or null if failed.
  Future<Map<String, dynamic>?> signInWithEmailAndPassword(
      context, String email, String password) async {
    try {
      // Step 1: Attempt to sign in with provided email and password
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = credential.user;
      if (user != null) {
        // Fetch user roles from Firestore
        final userDoc = await _firestore.collection('users').doc(user.uid).get();
        List<String> roles = ['customer']; // Default role if not found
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
        showToast(context: context, message: 'Invalid email or password.');
      } else if (e.code == 'too-many-requests') {
        showToast(context: context, message: 'Too many login attempts. Please try again later.');
      } else {
        showToast(context: context, message: 'An error occurred: ${e.message}');
      }
      _logger.e('Sign-in error', error: e);
    }
    return null;
  }

  /// Method to sign in a user with Google
  Future<User?> signInWithGoogle(context) async {
    try {
      final GoogleSignInAccount? googleSignInAccount = await _googleSignIn.signIn();

      if (googleSignInAccount != null) {
        final GoogleSignInAuthentication googleSignInAuthentication =
            await googleSignInAccount.authentication;

        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleSignInAuthentication.accessToken,
          idToken: googleSignInAuthentication.idToken,
        );

        final UserCredential userCredential = await _auth.signInWithCredential(credential);
        final User? user = userCredential.user;

        // If it's a new user, create a document in Firestore
        if (user != null && userCredential.additionalUserInfo?.isNewUser == true) {
          await _firestore.collection('users').doc(user.uid).set({
            'username': user.displayName ?? 'N/A',
            'email': user.email,
            'roles': ['customer'], // Default role
            'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }

        return user;
      }
    } on FirebaseAuthException catch (e) {
      showToast(context: context, message: 'An error occurred: ${e.message}');
      _logger.e('Google Sign-in error', error: e);
    } catch (e) {
      showToast(context: context, message: 'An unexpected error occurred during Google Sign-in.');
      _logger.e('Google Sign-in error', error: e);
    }
    return null;
  }

  /// Admin-only: Add a role to another user
  Future<void> addRoleToUser({required String userId, required String role}) async {
    final userDoc = _firestore.collection('users').doc(userId);
    await userDoc.update({
      'roles': FieldValue.arrayUnion([role])
    });
  }

  /// Admin-only: Remove a role from another user
  Future<void> removeRoleFromUser({required String userId, required String role}) async {
    final userDoc = _firestore.collection('users').doc(userId);
    await userDoc.update({
      'roles': FieldValue.arrayRemove([role])
    });
  }

  /// Method to sign out the current user
  Future<void> signOut(context) async {
    await _auth.signOut();
    showToast(context: context, message: 'Signed out successfully.');
    // Clear remembered email
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('remembered_email');
  }

  /// Method to send a password reset email
  Future<void> sendPasswordResetEmail(context, String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      showToast(context: context, message: 'Password reset email sent.');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        showToast(context: context, message: 'No user found for that email.');
      } else {
        showToast(context: context, message: 'Error: ${e.message}');
      }
      _logger.w('Password reset error', error: e);
    }
  }

  /// Method to delete the current user
  Future<void> deleteAccount(context) async {
    try {
      final User? user = _auth.currentUser;
      if (user != null) {
        await user.delete();
        showToast(context: context, message: 'Account deleted successfully.');
      } else {
        showToast(context: context, message: 'No user is currently signed in.');
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        showToast(context: context, message: 'Please re-authenticate and try again.');
      } else {
        showToast(context: context, message: 'Error deleting account: ${e.message}');
      }
      _logger.w('Account deletion error', error: e);
    }
  }

  /// Method to update the user's display name
  Future<void> updateDisplayName(context, String displayName) async {
    try {
      final User? user = _auth.currentUser;
      if (user != null) {
        await user.updateDisplayName(displayName);
        await user.reload();
        showToast(context: context, message: 'Display name updated.');
      }
    } catch (e) {
      showToast(context: context, message: 'Error updating display name: $e');
      _logger.w('Display name update error', error: e);
    }
  }

  /// Method to fetch the current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Method to fetch a user's document from Firestore.
  Future<DocumentSnapshot<Map<String, dynamic>>?> getUserDocument(String uid) async {
    try {
      return await _firestore.collection('users').doc(uid).get();
    } catch (e) {
      _logger.e('Error fetching user document', error: e);
      return null;
    }
  }
}
