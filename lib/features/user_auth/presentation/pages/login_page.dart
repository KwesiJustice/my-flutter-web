import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/firebase_auth_services.dart';
import 'package:pos/features/user_auth/presentation/pages/forget_password.dart';
import 'package:pos/features/user_auth/presentation/pages/sign_up_page.dart';
import 'package:pos/features/user_auth/presentation/widgets/form_container_widget.dart';
import 'package:pos/global/toast.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pos/models/user_role.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:local_auth/local_auth.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// LoginPage provides a user interface for user authentication.
/// It includes email/password login, password visibility toggle, error handling, and navigation to sign up/forgot password.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isSigning = false;
  // Removed unused _isPasswordVisible
  bool _rememberMe = false;
  final FirebaseAuthService _auth = FirebaseAuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  // Removed unused _emailError and _passwordError
  String _selectedRole = UserRole.customer.name;

  final LocalAuthentication _localAuth = LocalAuthentication();

  Future<void> _authenticateWithBiometrics() async {
    try {
      final bool canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final bool isAuthenticated = canCheckBiometrics
          ? await _localAuth.authenticate(
              localizedReason: 'Scan your fingerprint or face to login',
              options: const AuthenticationOptions(biometricOnly: true),
            )
          : false;
      if (isAuthenticated) {
        showToast(context: context, message: 'Biometric authentication successful');
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        showToast(context: context, message: 'Biometric authentication failed. You can login with email and password.');
      }
    } catch (e) {
      showToast(context: context, message: 'Biometric error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
    _checkIfLoggedIn();
  }

  Future<void> _loadRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberedEmail = prefs.getString('remembered_email');
    if (rememberedEmail != null) {
      setState(() {
        _emailController.text = rememberedEmail;
        _rememberMe = true;
      });
    }
  }

  Future<void> _handleRememberMe(String email) async {
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setString('remembered_email', email);
    } else {
      await prefs.remove('remembered_email');
    }
  }

  /// Checks if the user is already logged in and navigates to home if so.
  void _checkIfLoggedIn() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/home');
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _validateEmail(String email) {
    final emailRegex = RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,}$');
    return emailRegex.hasMatch(email);
  }

  bool _validatePassword(String password) {
    return password.length >= 6;
  }

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        primaryColor: Colors.indigo,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.indigo,
            side: const BorderSide(color: Colors.indigo),
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: MaterialStateProperty.all(Colors.indigo),
        ),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Login'),
          centerTitle: true,
          elevation: 0,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App logo or illustration (fallback to asset if network fails)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: FadeInImage.assetNetwork(
                      placeholder: 'assets/images/loading_placeholder.gif',
                      image: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=800&q=80',
                      height: height / 3,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      imageErrorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          'assets/images/login_placeholder.png',
                          height: height / 3,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.fingerprint, size: 32),
                      label: const Text(
                        'Login with Biometrics',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      onPressed: _isSigning ? null : _authenticateWithBiometrics,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Theme.of(context).colorScheme.secondary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Login',
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold,),
                  ),
                  const SizedBox(height: 30),
                  // Email input
                  FormContainerWidget(
                    icon: Icons.person,
                    controller: _emailController,
                    hintText: 'Email',
                    inputType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 10),
                  // Password input
                  FormContainerWidget(
                    icon: Icons.lock,
                    controller: _passwordController,
                    hintText: 'Password',
                    inputType: TextInputType.text,
                    isPasswordField: true,
                  ),
                  const SizedBox(height: 10),
                  // Forgot password link
                  const ForgotPassword(),
                  const SizedBox(height: 10),
                  // Remember Me checkbox
                  Row(
                    children: [
                      Checkbox(
                        value: _rememberMe,
                        onChanged: (val) {
                          setState(() {
                            _rememberMe = val ?? false;
                          });
                        },
                      ),
                      const Text('Remember Me'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Role selection
                  Row(
                    children: [
                      const Text('Login as: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 10),
                      DropdownButton<String>(
                        value: _selectedRole,
                        items: [
                          DropdownMenuItem(
                            value: UserRole.admin.name,
                            child: Text('Admin (Authority: ${UserRole.admin.authorityLevel})'),
                          ),
                          DropdownMenuItem(
                            value: UserRole.customer.name,
                            child: Text('Customer (Authority: ${UserRole.customer.authorityLevel})'),
                          ),
                          DropdownMenuItem(
                            value: UserRole.cashier.name,
                            child: Text('Cashier (Authority: ${UserRole.cashier.authorityLevel})'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedRole = value ?? UserRole.customer.name;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  // Login button
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: _isSigning ? null : _signIn,
                      child: _isSigning
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              'Login',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Social sign-in button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: Builder(
                        builder: (context) {
                          return Image.network(
                            'https://upload.wikimedia.org/wikipedia/commons/thumb/5/53/Google_%22G%22_Logo.svg/512px-Google_%22G%22_Logo.svg.png',
                            width: 40,
                            height: 40,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              // Fallback to a local asset if network fails
                              return Image.asset(
                                'assets/images/lolo.png', // Use a reliable local logo asset
                                width: 40,
                                height: 40,
                                fit: BoxFit.contain,
                              );
                            },
                          );
                        },
                      ),
                      label: const Text(
                        'Sign in with Google',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      onPressed: _isSigning ? null : _signInWithGoogle,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Theme.of(context).colorScheme.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Sign up navigation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account?"),
                      const SizedBox(width: 5),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const SignUpPage()),
                            (route) => false,
                          );
                        },
                        child: Text(
                          'Sign Up',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Handles the sign-in process, including validation, error handling, and navigation.
  Future<void> _signIn() async {
    // Connectivity check
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      showToast(context: context, message: 'No internet connection');
      return;
    }
    if (_isSigning) return;
    setState(() {
      _isSigning = true;
    });

    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();
    final String role = _selectedRole;

    if (email.isEmpty) {
      showToast(context: context, message: 'Please enter your email');
      setState(() { _isSigning = false; });
      return;
    } else if (!_validateEmail(email)) {
      showToast(context: context, message: 'Please enter a valid email address');
      setState(() { _isSigning = false; });
      return;
    }
    if (password.isEmpty) {
      showToast(context: context, message: 'Please enter your password');
      setState(() { _isSigning = false; });
      return;
    } else if (!_validatePassword(password)) {
      showToast(context: context, message: 'Password must be at least 6 characters');
      setState(() { _isSigning = false; });
      return;
    }

    await _handleRememberMe(email);

    try {
      final result = await _auth.signInWithEmailAndPassword(context, email, password);
      if (result != null && result['user'] != null) {
        // Email verification check removed for now
        final List<String> fetchedRoles = result['roles'] ?? ['customer'];
        if (!fetchedRoles.contains(role)) {
          showToast(context: context, message: 'You do not have permission for this role. Please contact an admin.');
          setState(() { _isSigning = false; });
          return;
        }
        showToast(context: context, message: 'User successfully signed in as $role');
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('user_roles', fetchedRoles);
        if (mounted) {
          final userProvider = Provider.of<UserProvider>(context, listen: false);
          userProvider.setRoles(fetchedRoles);
          // Navigate to role-based home
          if (fetchedRoles.contains('admin')) {
            Navigator.pushReplacementNamed(context, '/admin_home');
          } else if (fetchedRoles.contains('cashier')) {
            Navigator.pushReplacementNamed(context, '/cashier_home');
          } else {
            Navigator.pushReplacementNamed(context, '/customer_home');
          }
        }
      } else {
        showToast(context: context, message: 'Invalid credentials, please try again.');
      }
    } catch (e) {
      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'wrong-password':
            showToast(context: context, message: 'Incorrect password.');
            break;
          case 'user-not-found':
            showToast(context: context, message: 'No user found for that email.');
            break;
          default:
            showToast(context: context, message: 'Login failed: ${e.message}');
        }
      } else {
        showToast(context: context, message: 'An unexpected error occurred: $e');
      }
    } finally {
      setState(() {
        _isSigning = false;
      });
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isSigning = true;
    });
    try {
      final user = await _auth.signInWithGoogle(context);
      if (user != null) {
        // Get roles from Firestore
        final userDoc = await _auth.getUserDocument(user.uid);
        List<String> roles = ['customer'];
        if (userDoc != null && userDoc.exists && userDoc.data() != null && userDoc.data()!.containsKey('roles')) {
          final docRoles = userDoc.data()!['roles'];
          if (docRoles is List) {
            roles = List<String>.from(docRoles);
          }
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('user_roles', roles);
        if (mounted) {
          final userProvider = Provider.of<UserProvider>(context, listen: false);
          userProvider.setRoles(roles);
          showToast(context: context, message: 'Signed in with Google');
          // Navigate to role-based home
          if (roles.contains('admin')) {
            Navigator.pushReplacementNamed(context, '/admin_home');
          } else if (roles.contains('cashier')) {
            Navigator.pushReplacementNamed(context, '/cashier_home');
          } else {
            Navigator.pushReplacementNamed(context, '/customer_home');
          }
        }
      } else {
        showToast(context: context, message: 'Google sign-in failed. Please try again.');
      }
    } catch (e) {
      if (e is FirebaseAuthException && e.code == 'network-request-failed') {
        showToast(context: context, message: 'No internet connection. Please check your network.');
      } else {
        showToast(context: context, message: 'Google sign-in failed: $e');
      }
    } finally {
      setState(() {
        _isSigning = false;
      });
    }
  }

  /// Returns custom error messages based on the FirebaseAuthException error code.
}