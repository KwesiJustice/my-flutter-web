import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_mocks/google_sign_in_mocks.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/firebase_auth_services.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/password_verifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Mocks and fakes setup
  late MockFirebaseAuth mockAuth;
  late FakeFirebaseFirestore fakeFirestore;
  late MockGoogleSignIn mockGoogleSignIn;
  late FirebaseAuthService authService;

  // Test user data
  const String testEmail = 'test@example.com';
  const String testPassword = 'password123';
  const String testUsername = 'testuser';
  const String testUid = 'some_uid';

  final mockUser = MockUser(
    uid: testUid,
    email: testEmail,
    displayName: testUsername,
  );

  // This setup function runs before each test, ensuring a clean state.
  setUp(() async {
    // We use special mock packages that can fake the static `instance`
    // getters on Firebase services.
  mockAuth = MockFirebaseAuth(mockUser: mockUser);
    fakeFirestore = FakeFirebaseFirestore();
    mockGoogleSignIn = MockGoogleSignIn();

    // Inject the mock dependencies into the service.
  authService = FirebaseAuthService(
    auth: mockAuth,
    firestore: fakeFirestore,
    googleSignIn: mockGoogleSignIn,
    passwordVerifier: FirestorePasswordVerifier(),
  );

    // Set up a mock for SharedPreferences
    SharedPreferences.setMockInitialValues({});
  });

  // ...existing code...

  group('FirebaseAuthService Unit Tests', () {
    group('signUpWithEmailAndPassword', () {
      test('should create user and firestore document on successful sign up', () async {
        // Act
        final auth.User? user = await authService.signUpWithEmailAndPassword(
            null, testEmail, testPassword, testUsername);

        // Assert
        expect(user, isNotNull);
        expect(user!.email, testEmail);

        // Verify that a corresponding document was created in Firestore
        final doc = await fakeFirestore.collection('users').doc(user.uid).get();
        expect(doc.exists, isTrue);
        final Map<String, dynamic>? docData = doc.data();
        expect(docData?['username'], testUsername);
        expect(docData?['email'], testEmail);
        expect(docData?['roles'], ['customer']);
      });

      test('should return null if email is already in use', () async {
        // Arrange: Sign up a user to occupy the email address
        await authService.signUpWithEmailAndPassword(
            null, testEmail, testPassword, testUsername);

        // Act: Attempt to sign up again with the same email
        final auth.User? result = await authService.signUpWithEmailAndPassword(
            null, testEmail, 'anotherPassword', 'anotherUser');

        // Assert
        expect(result, isNull);
      });
    });

    group('signInWithEmailAndPassword', () {
      test('should sign in and return user with roles on success', () async {
        // Arrange
        // 1. Create the user and their document in Firestore
        final createdUser = await authService.signUpWithEmailAndPassword(
            null, testEmail, testPassword, testUsername);
        expect(createdUser, isNotNull, reason: 'User should not be null after sign up');
        // 2. Add a specific role to test role fetching
        await fakeFirestore.collection('users').doc(createdUser!.uid).update({
          'roles': ['admin', 'customer']
        });
        // 3. Sign out to ensure we are testing the sign-in flow
        await authService.signOut(null);

        // Act
        final result = await authService.signInWithEmailAndPassword(null, testEmail, testPassword);

        // Assert
        expect(result, isNotNull, reason: 'Result should not be null after sign in');
        expect(result!['user'], isA<auth.User>(), reason: 'Returned user should be of type auth.User');
        expect(result['user'].email, testEmail, reason: 'Signed in user email should match test email');
        expect(result['roles'], containsAll(['admin', 'customer']), reason: 'Roles should include admin and customer');
      });

      test('should return null for invalid credentials', () async {
        // Arrange
        await authService.signUpWithEmailAndPassword(
            null, testEmail, testPassword, testUsername);
        await authService.signOut(null);

        // Act
        final result = await authService.signInWithEmailAndPassword(null, testEmail, 'wrongpassword');

        // Assert
        expect(result, isNull);
      });
    });

    group('Role Management', () {
      test('addRoleToUser should correctly add a role', () async {
        // Arrange
        await fakeFirestore.collection('users').doc(testUid).set({
          'roles': ['customer'],
        });

        // Act
        await authService.addRoleToUser(userId: testUid, role: 'manager');

        // Assert
        final doc = await fakeFirestore.collection('users').doc(testUid).get();
        final Map<String, dynamic>? docData = doc.data();
        final roles = List<String>.from(docData?['roles'] ?? []);
        expect(roles, containsAll(['customer', 'manager']));
      });

      test('removeRoleFromUser should correctly remove a role', () async {
        // Arrange
        await fakeFirestore.collection('users').doc(testUid).set({
          'roles': ['customer', 'manager'],
        });

        // Act
        await authService.removeRoleFromUser(userId: testUid, role: 'manager');

        // Assert
        final doc = await fakeFirestore.collection('users').doc(testUid).get();
        final Map<String, dynamic>? docData = doc.data();
        final roles = List<String>.from(docData?['roles'] ?? []);
        expect(roles, ['customer']);
        expect(roles, isNot(contains('manager')));
      });
    });

    group('signOut', () {
      test('should sign out the user and clear remembered email from SharedPreferences', () async {
        // Arrange
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('remembered_email', testEmail);
        // Sign in the mock user
        mockAuth.signInWithEmailAndPassword(email: testEmail, password: testPassword);
        expect(mockAuth.currentUser, isNotNull);

        // Act
        await authService.signOut(null);

        // Assert
        expect(mockAuth.currentUser, isNull);
        final rememberedEmail = prefs.getString('remembered_email');
        expect(rememberedEmail, isNull);
      });
    });

    group('getCurrentUser', () {
      test('should return the current user if signed in', () {
        // Arrange
        mockAuth.signInWithEmailAndPassword(email: testEmail, password: testPassword);

        // Act
        final user = authService.getCurrentUser();

        // Assert
        expect(user, isNotNull);
        expect(user!.uid, testUid);
      });

      test('should return null if not signed in', () {
        // Act
        final user = authService.getCurrentUser();

        // Assert
        expect(user, isNull);
      });
    });
  });
}