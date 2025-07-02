import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/services/auth_services.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  group('AuthService', () {
    test('signInWithEmailAndPassword returns null on error', () async {
      final service = AuthService();
      final result = await service.signInWithEmailAndPassword('bad@email.com', 'wrong');
      expect(result, isNull);
    });
  });
}
