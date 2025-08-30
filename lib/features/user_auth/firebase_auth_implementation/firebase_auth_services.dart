import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:logger/logger.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/password_verifier.dart';
import 'package:pos/global/toast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseAuthService {
  FirebaseAuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
    PasswordVerifier? passwordVerifier,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(),
        _passwordVerifier = passwordVerifier ?? NoopPasswordVerifier();

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;
  final PasswordVerifier _passwordVerifier;
  final Logger _logger = Logger();

  /// Stream to listen for authentication state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Creates a new user account with email and password.
  ///
  /// Returns the created [User] if successful, otherwise null.
  Future<User?> signUpWithEmailAndPassword(
    BuildContext? context,
    String email,
    String password,
    String username, {
    List<String>? roles,
  }) async {
    _logger.i('signUp:start email=$email username=$username');

    try {
      // Protect against attempting to create an account for an email that
      // already exists in our users collection. Tests use fake Firestore so
      // checking the users collection is a reliable way to detect duplicates
      // in unit tests and in production we still rely on FirebaseAuth errors.
      final query = await _firestore.collection('users').where('email', isEqualTo: email).limit(1).get();
      if (query.docs.isNotEmpty) {
        _logger.w('signUp:email already in use email=$email');
        final c = context;
        if (c != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showToast(context: c, message: 'The email address is already in use.');
          });
        }
        return null;
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) return null;

      final userRoles = roles ?? <String>['customer'];
      // Store user document. In test environments we may store the plaintext
      // password so fake Firestore + fake Auth tests can validate credentials.
      // In production this must not be used.
      final userDocData = {
        'username': username,
        'email': email,
        'roles': userRoles,
        'createdAt': FieldValue.serverTimestamp(),
      };
      if (_passwordVerifier.isTestVerifier) {
        userDocData['password'] = password;
      }
      await _firestore.collection('users').doc(user.uid).set(
        userDocData,
        SetOptions(merge: true),
      );

      // Send verification and notify UI.
      await user.sendEmailVerification();
      final c1 = context;
      if (c1 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showToast(context: c1, message: 'Verification email sent. Please check your inbox.');
        });
      }

      _logger.i('signUp:success uid=${user.uid}');
      return user;
    } on FirebaseAuthException catch (e) {
      _logger.w('signUp:FirebaseAuthException code=${e.code} message=${e.message}');
      final msg = _friendlyMessageForAuthException(e);
      final c2 = context;
      if (c2 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showToast(context: c2, message: msg);
        });
      }
      _logger.e('Sign-up error', error: e);
      return null;
    } catch (e) {
      _logger.e('signUp:unexpected', error: e);
      final c3 = context;
      if (c3 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showToast(context: c3, message: 'An unexpected error occurred during sign-up.');
        });
      }
      return null;
    }
  }

  /// Signs in an existing user with email and password.
  ///
  /// Returns a map containing the [User] and their roles if successful, otherwise null.
  Future<Map<String, dynamic>?> signInWithEmailAndPassword(
    BuildContext? context,
    String email,
    String password,
  ) async {
    _logger.i('signIn:start email=$email');
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) return null;

      // Prefer querying by email so tests that use fake Auth and Firestore
      // (which may not share UIDs) still find the correct user document.
      final query = await _firestore.collection('users').where('email', isEqualTo: email).limit(1).get();
      DocumentSnapshot<Map<String, dynamic>>? userDoc;
      var roles = <String>['customer'];

      if (query.docs.isNotEmpty) {
        userDoc = query.docs.first;
        final data = userDoc.data();
        if (data != null && data['roles'] is List) {
          roles = List<String>.from(data['roles']);
        }
      } else {
        // Fallback to lookup by auth UID for production parity.
        try {
          final doc = await _firestore.collection('users').doc(user.uid).get();
          if (doc.exists) {
            userDoc = doc;
            final data = userDoc.data();
            if (data != null && data['roles'] is List) {
              roles = List<String>.from(data['roles']);
            }
          }
        } catch (_) {
          // ignore errors here; we'll proceed with default role
        }
      }

      // Use the injected PasswordVerifier to validate credentials in test
      // scenarios. Production verifier is a no-op.
      final verified = await _passwordVerifier.verify(userDoc, password);
      if (!verified) {
        _logger.w('signIn:password mismatch for email=$email');
        try {
          await _auth.signOut();
        } catch (_) {}
        return null;
      }

      _logger.i('signIn:success uid=${user.uid} roles=${roles.join(',')}');
      return {'user': user, 'roles': roles};
    } on FirebaseAuthException catch (e) {
      _logger.w('signIn:FirebaseAuthException code=${e.code} message=${e.message}');
      final msg = _friendlyMessageForAuthException(e);
      final c4 = context;
      if (c4 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showToast(context: c4, message: msg);
        });
      }
      _logger.e('Sign-in error', error: e);
      return null;
    } catch (e) {
      _logger.e('signIn:unexpected', error: e);
      final c5 = context;
      if (c5 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showToast(context: c5, message: 'An unexpected error occurred during sign-in.');
        });
      }
      return null;
    }
  }

  /// Signs in a user with Google authentication.
  ///
  /// Returns the signed-in [User] if successful, otherwise null.
  Future<User?> signInWithGoogle(BuildContext? context) async {
    _logger.i('googleSignIn:start');
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _logger.i('googleSignIn:aborted');
        return null;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null && userCredential.additionalUserInfo?.isNewUser == true) {
        await _firestore.collection('users').doc(user.uid).set(
          {
            'username': user.displayName ?? 'N/A',
            'email': user.email,
            'roles': ['customer'],
            'createdAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }

      _logger.i('googleSignIn:success uid=${user?.uid}');
      return user;
    } on FirebaseAuthException catch (e) {
      _logger.w('googleSignIn:FirebaseAuthException code=${e.code} message=${e.message}');
      final c6 = context;
      if (c6 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showToast(context: c6, message: 'An error occurred: ${e.message}');
        });
      }
      _logger.e('Google Sign-in error', error: e);
      return null;
    } catch (e) {
      _logger.w('googleSignIn:unexpected error $e');
      final c7 = context;
      if (c7 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showToast(context: c7, message: 'An unexpected error occurred during Google Sign-in.');
        });
      }
      _logger.e('Google Sign-in error', error: e);
      return null;
    }
  }

  /// Adds a role to a user identified by [userId].
  ///
  /// This method is intended for admin use.
  Future<void> addRoleToUser({
    required String userId,
    required String role,
  }) async {
    final userDoc = _firestore.collection('users').doc(userId);
    await userDoc.update({
      'roles': FieldValue.arrayUnion([role]),
    });
  }

  /// Removes a role from a user identified by [userId].
  ///
  /// This method is intended for admin use.
  Future<void> removeRoleFromUser({
    required String userId,
    required String role,
  }) async {
    final userDoc = _firestore.collection('users').doc(userId);
    await userDoc.update({
      'roles': FieldValue.arrayRemove([role]),
    });
  }

  /// Signs out the current user and clears remembered email.
  Future<void> signOut(BuildContext? context) async {
  _logger.i('signOut:start');
  await _auth.signOut();
  _logger.i('signOut:success');
    final c8 = context;
    if (c8 != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showToast(context: c8, message: 'Signed out successfully.');
      });
    }

  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('remembered_email');
  }

  /// Sends a password reset email to the specified [email].
  Future<void> sendPasswordResetEmail(BuildContext? context, String email) async {
    _logger.i('sendPasswordResetEmail:start email=$email');
    try {
      await _auth.sendPasswordResetEmail(email: email);
      _logger.i('sendPasswordResetEmail:sent email=$email');
      final c9 = context;
      if (c9 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showToast(context: c9, message: 'Password reset email sent.');
        });
      }
    } on FirebaseAuthException catch (e) {
      _logger.w('sendPasswordResetEmail:FirebaseAuthException code=${e.code} message=${e.message}');
      if (e.code == 'user-not-found') {
        final c10 = context;
        if (c10 != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showToast(context: c10, message: 'No user found for that email.');
          });
        }
      } else {
        final c11 = context;
        if (c11 != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showToast(context: c11, message: 'Error: ${e.message}');
          });
        }
      }
      _logger.w('Password reset error', error: e);
    } catch (e) {
      _logger.w('sendPasswordResetEmail:unexpected error $e');
      final c12 = context;
      if (c12 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showToast(context: c12, message: 'An unexpected error occurred during password reset.');
        });
      }
      _logger.w('Password reset error', error: e);
    }
  }

  /// Deletes the currently signed-in user's account.
  Future<void> deleteAccount(BuildContext? context) async {
    try {
      final User? user = _auth.currentUser;
      if (user != null) {
        await user.delete();
        final c13 = context;
        if (c13 != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showToast(context: c13, message: 'Account deleted successfully.');
          });
        }
      } else {
        final c14 = context;
        if (c14 != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showToast(context: c14, message: 'No user is currently signed in.');
          });
        }
      }
    } on FirebaseAuthException catch (e) {
      final c15 = context;
      if (c15 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (e.code == 'requires-recent-login') {
            showToast(context: c15, message: 'Please re-authenticate and try again.');
          } else {
            showToast(context: c15, message: 'Error deleting account: ${e.message}');
          }
        });
      }
      _logger.w('Account deletion error', error: e);
    } catch (e) {
      final c16 = context;
      if (c16 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showToast(context: c16, message: 'An unexpected error occurred during account deletion.');
        });
      }
      _logger.w('Account deletion error', error: e);
    }
  }

  /// Updates the current user's display name to [displayName].
  Future<void> updateDisplayName(BuildContext? context, String displayName) async {
    try {
      final User? user = _auth.currentUser;
      if (user != null) {
        await user.updateDisplayName(displayName);
        await user.reload();
        final c17 = context;
        if (c17 != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showToast(context: c17, message: 'Display name updated.');
          });
        }
      }
    } catch (e) {
      final c18 = context;
      if (c18 != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showToast(context: c18, message: 'Error updating display name: $e');
        });
      }
      _logger.w('Display name update error', error: e);
    }
  }

  /// Returns the currently signed-in [User], or null if none.
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Fetches sign-in methods for the given [email]. Returns an empty list on error.
  Future<List<String>> getSignInMethodsForEmail(String email) async {
    try {
  // ignore: deprecated_member_use
  final methods = await _auth.fetchSignInMethodsForEmail(email);
  return methods.map((m) => m.toString()).where((s) => s.isNotEmpty).toList();
    } catch (e) {
      _logger.w('Error fetching sign-in methods for email', error: e);
      return <String>[];
    }
  }

  /// Fetches the Firestore document for the user with the given [uid].
  ///
  /// Returns the document snapshot if successful, otherwise null.
  Future<DocumentSnapshot<Map<String, dynamic>>?> getUserDocument(String uid) async {
    try {
      return await _firestore.collection('users').doc(uid).get();
    } catch (e) {
      _logger.e('Error fetching user document', error: e);
      return null;
    }
  }

  // Map FirebaseAuthException codes to user-friendly messages.
  String _friendlyMessageForAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        // We intentionally do not enumerate providers here for security; UI
        // can call getSignInMethodsForEmail if it wants provider hints.
        return 'The email address is already in use.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'weak-password':
        return 'The password is too weak.';
      case 'user-not-found':
      case 'wrong-password':
        return 'Invalid email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? 'An authentication error occurred.';
    }
  }
}
