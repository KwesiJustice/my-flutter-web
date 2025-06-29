/*
 import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:logger/logger.dart'; // Add this package to your project

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final Logger _logger = Logger(); // Create a logger instance

  // Sign in with email and password
  // NOTE: Always show user feedback in the UI after calling this method.
  Future<UserCredential?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
          email: email, password: password);
    } catch (e) {
      _logger.e("Error signing in: $e"); // Log the error
      return null;
    }
  }

  // Sign up with email and password
  // NOTE: Always show user feedback in the UI after calling this method.
  Future<UserCredential?> signUpWithEmailAndPassword(
      String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
    } catch (e) {
      _logger.e("Error signing up: $e"); // Log the error
      return null;
    }
  }

  // Sign in with Google (If enabled)
  // NOTE: Always show user feedback in the UI after calling this method.
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      final GoogleSignInAuthentication? googleAuth =
          await googleUser?.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth?.idToken,
        accessToken: googleAuth?.accessToken,
      );
      return await _auth.signInWithCredential(credential);
    } catch (e) {
      _logger.e("Error signing in with Google: $e"); // Log the error
      return null;
    }
  }

  // Sign out
  // NOTE: Always show user feedback in the UI after calling this method.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _googleSignIn.signOut();
    } catch (e) {
      _logger.e("Error signing out: $e"); // Log the error
    }
  }
} */