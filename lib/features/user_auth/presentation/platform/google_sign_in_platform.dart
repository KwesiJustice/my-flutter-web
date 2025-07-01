import 'package:firebase_auth/firebase_auth.dart';

abstract class GoogleSignInPlatform {
  Future<User?> signInWithGoogle();
}
