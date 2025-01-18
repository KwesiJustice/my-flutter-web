import 'package:firebase_auth/firebase_auth.dart';
import 'package:pos/database/db_helper.dart';
import 'package:pos/global/toast.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Method to create a new user account with email and password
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
      }

      // Step 3: Return the created User object
      return user;
    } on FirebaseAuthException catch (e) {
      // Handle Firebase-specific errors during account creation

      // Step 4: Check if the email is already in use
      if (e.code == 'email-already-in-use') {
        showToast(message: 'The email address is already in use.');
      } else {
        showToast(message: 'An error occurred: ${e.message}');
      }
    }

    // Step 5: Return null if account creation fails due to any exception
    return null;
  }

  // Method to sign in an existing user with email and password
  Future<User?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      // Step 1: Attempt to sign in with provided email and password
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Step 2: Return the signed-in User object if successful
      return credential.user;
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
}
