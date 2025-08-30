import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/services/auth_services.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Some test environments can't initialize native Firebase; tests
    // depending on Firebase should handle this gracefully.
  }
  group('AuthService', () {
    test('signInWithEmailAndPassword returns null on error', () async {
      // Instantiate AuthService after test setup to avoid touching
      // Firebase before initializeApp completes in some environments.
      final service = AuthService();
      final result = await service.signInWithEmailAndPassword(
        'bad@email.com',
        'wrong',
      );
      expect(result, isNull);
    });
  });
}
