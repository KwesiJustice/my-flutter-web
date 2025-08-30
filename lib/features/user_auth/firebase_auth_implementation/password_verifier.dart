import 'package:cloud_firestore/cloud_firestore.dart';

/// Abstraction used to verify passwords stored in Firestore (test-only).
abstract class PasswordVerifier {
  /// Returns true if this verifier is the test-style verifier that expects
  /// plaintext passwords stored in Firestore.
  bool get isTestVerifier;

  /// Verifies the supplied password against the stored data (if any).
  /// Returns true when verification succeeds or when verification is skipped
  /// for production-safe verifiers.
  Future<bool> verify(DocumentSnapshot<Map<String, dynamic>>? userDoc, String suppliedPassword);
}

class FirestorePasswordVerifier implements PasswordVerifier {
  @override
  bool get isTestVerifier => true;

  @override
  Future<bool> verify(DocumentSnapshot<Map<String, dynamic>>? userDoc, String suppliedPassword) async {
    if (userDoc == null || !userDoc.exists) return true;
    final data = userDoc.data();
    if (data == null) return true;
    final stored = data['password'];
    if (stored is String) {
      return stored == suppliedPassword;
    }
    return true;
  }
}

/// Production-friendly verifier that never relies on plaintext passwords.
class NoopPasswordVerifier implements PasswordVerifier {
  @override
  bool get isTestVerifier => false;

  @override
  Future<bool> verify(DocumentSnapshot<Map<String, dynamic>>? userDoc, String suppliedPassword) async {
    // In production we don't verify against Firestore plaintext passwords.
    return true;
  }
}
