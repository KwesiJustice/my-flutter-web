import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/firebase_auth_services.dart';
import 'package:pos/features/user_auth/presentation/pages/forget_password.dart';
import 'package:pos/features/user_auth/presentation/pages/sign_up_page.dart';
import 'package:pos/features/user_auth/presentation/widgets/form_container_widget.dart';
import 'package:pos/global/toast.dart';
import 'package:pos/features/user_auth/presentation/platform/google_sign_in_cross_platform.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pos/models/user_role.dart';
import 'package:provider/provider.dart';
import 'package:pos/provider/user_provider.dart';

/// LoginPage provides a user interface for user authentication.
/// It includes email/password login, password visibility toggle, error handling, and navigation to sign up/forgot password.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isSigning = false;
  bool _isPasswordVisible = false;
  bool _rememberMe = false;
  final FirebaseAuthService _auth = FirebaseAuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _emailError;
  String? _passwordError;
  String _selectedRole = UserRole.customer.name;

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
        Navigator.pushReplacementNamed(context, "/home");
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
    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}");
    return emailRegex.hasMatch(email);
  }

  bool _validatePassword(String password) {
    return password.length >= 6;
  }

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Login"),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App logo or illustration
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/root.png',
                    height: height / 3,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Login",
                  style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),
                // Email input
                FormContainerWidget(
                  icon: Icons.person,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: "Email",
                    errorText: _emailError,
                  ),
                  controller: _emailController,
                  hintText: "Email",
                  textInputType: TextInputType.emailAddress,
                  suffixIcon: null,
                  isPasswordField: false,
                  obscureText: false,
                ),
                const SizedBox(height: 10),
                // Password input
                FormContainerWidget(
                  icon: Icons.lock,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: "Password",
                    errorText: _passwordError,
                  ),
                  controller: _passwordController,
                  hintText: "Password",
                  textInputType: TextInputType.text,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                  isPasswordField: true,
                  obscureText: !_isPasswordVisible,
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
                    const Text("Login as: ", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 10),
                    DropdownButton<String>(
                      value: _selectedRole,
                      items: [
                        DropdownMenuItem(value: UserRole.admin.name, child: Text('Admin')),
                        DropdownMenuItem(value: UserRole.customer.name, child: Text('Customer')),
                        DropdownMenuItem(value: UserRole.cashier.name, child: Text('Cashier')),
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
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
                            "Login",
                            style: TextStyle(
                              color: Colors.white,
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
                    icon: Image.asset(
                      'assets/images/WhatsApp Image 2025-06-27 at 21.32.17 Medium.png',
                      height: 32,
                      fit: BoxFit.cover,
                    ),
                    label: const Text(
                      'Sign in with Google',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    onPressed: _isSigning ? null : _signInWithGoogle,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Colors.blue),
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
                      child: const Text(
                        "Sign Up",
                        style: TextStyle(
                          color: Colors.blue,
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
    );
  }

  /// Handles the sign-in process, including validation, error handling, and navigation.
  Future<void> _signIn() async {
    setState(() {
      _isSigning = true;
      _emailError = null;
      _passwordError = null;
    });

    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();
    final String role = _selectedRole;

    bool valid = true;
    if (email.isEmpty) {
      setState(() => _emailError = "Please enter your email");
      valid = false;
    } else if (!_validateEmail(email)) {
      setState(() => _emailError = "Please enter a valid email address");
      valid = false;
    }
    if (password.isEmpty) {
      setState(() => _passwordError = "Please enter your password");
      valid = false;
    } else if (!_validatePassword(password)) {
      setState(() => _passwordError = "Password must be at least 6 characters");
      valid = false;
    }
    if (!valid) {
      setState(() {
        _isSigning = false;
      });
      return;
    }

    await _handleRememberMe(email);

    try {
      final result = await _auth.signInWithEmailAndPassword(email, password);
      if (result != null && result['user'] != null) {
        List<String> fetchedRoles = result['roles'] ?? ['customer'];
        // If the selected role is not in the user's roles, show error
        if (!fetchedRoles.contains(role)) {
          showToast(message: "You do not have permission for this role. Please contact an admin.");
          setState(() { _isSigning = false; });
          return;
        }
        showToast(message: "User successfully signed in as $role");
        // Store roles in shared preferences for later use
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('user_roles', fetchedRoles);
        // Update UserProvider with the new roles
        if (mounted) {
          final userProvider = Provider.of<UserProvider>(context, listen: false);
          userProvider.setRoles(fetchedRoles);
          Navigator.pushNamed(context, "/home");
        }
      } else {
        showToast(message: "Invalid credentials, please try again.");
      }
    } on FirebaseAuthException catch (e) {
      showToast(message: _getErrorMessage(e.code));
    } catch (e) {
      showToast(message: "An unexpected error occurred: $e");
    } finally {
      setState(() {
        _isSigning = false;
      });
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isSigning = true;
      _emailError = null;
      _passwordError = null;
    });
    try {
      User? user;
      if (kIsWeb) {
        // Web: Use signInWithPopup
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        final userCredential = await FirebaseAuth.instance.signInWithPopup(googleProvider);
        user = userCredential.user;
      } else {
        final googleSignIn = getGoogleSignInPlatform();
        user = await googleSignIn.signInWithGoogle();
      }
      if (user != null) {
        showToast(message: "Signed in with Google");
        if (mounted) {
          Navigator.pushNamed(context, "/home");
        }
      } else {
        showToast(message: "Google sign-in failed. Please try again.");
      }
    } on UnimplementedError catch (_) {
      showToast(message: "Google sign-in is not supported on this platform.");
    } catch (e) {
      showToast(message: "Google sign-in error: $e");
    } finally {
      setState(() {
        _isSigning = false;
      });
    }
  }

  /// Returns custom error messages based on the FirebaseAuthException error code.
  String _getErrorMessage(String errorCode) {
    switch (errorCode) {
      case "invalid-email":
        return "Invalid email format.";
      case "user-not-found":
        return "No user found with this email.";
      case "wrong-password":
        return "Incorrect password.";
      case "user-disabled":
        return "This account has been disabled.";
      case "too-many-requests":
        return "Too many failed attempts. Try again later.";
      default:
        return "Login failed. Please try again.";
    }
  }
}