import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:logger/logger.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/firebase_auth_services.dart';
// import 'package:google_sign_in/google_sign_in.dart';
import 'package:pos/features/user_auth/presentation/pages/login_page.dart';
import 'package:pos/global/app_routes.dart';
import 'package:pos/global/toast.dart';
import 'package:pos/models/user_role.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FirebaseAuthService _authService = FirebaseAuthService();
  final Logger _logger = Logger();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  // Role-based registration state
  String _selectedRole = UserRole.customer.name;
  final TextEditingController _adminCodeController = TextEditingController();
  bool isSigningUp = false;
  bool _rememberMe = false;
  // Password visibility toggle
  bool _isPasswordVisible = false;
  // Debounce for sign-up button
  bool _debouncing = false;
  // Cache for admin code
  late String _cachedAdminCode = 'changeme';

  Future<void> _fetchAndCacheAdminCode() async {
    final remoteConfig = FirebaseRemoteConfig.instance;
    await remoteConfig.setDefaults({'admin_invite_code': 'changeme'});
    await remoteConfig.fetchAndActivate();
    _cachedAdminCode = remoteConfig.getString('admin_invite_code');
  }

  Future<void> _showAccountExistsDialog(String email, List<String> methods) async {
    // Build list of available actions based on sign-in methods
    final canUseGoogle = methods.contains('google.com');
    final canUsePassword = methods.contains('password');

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Account already exists'),
        content: Text(
          canUseGoogle
              ? 'An account with this email exists and was created via Google Sign-In.'
              : canUsePassword
                  ? 'An account with this email already exists. You can login or reset your password.'
                  : 'An account with this email already exists.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          if (canUsePassword)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
              child: const Text('Login'),
            ),
          if (canUseGoogle)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _signUpWithGoogle();
              },
              child: const Text('Sign in with Google'),
            ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Trigger password reset flow
              showToast(context: context, message: 'Password reset email will be sent.');
              // We just call the auth service to send reset email
              _authService.sendPasswordResetEmail(context, email);
            },
            child: const Text('Reset Password'),
          ),
        ],
      ),
    );
  }

  // Map common FirebaseAuthException codes to user-friendly messages.
  String _friendlyErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is badly formatted.';
      case 'email-already-in-use':
        return 'The email is already associated with an account. Try logging in.';
      case 'weak-password':
        return 'The password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ?? 'An error occurred. Please try again.';
    }
  }

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
    _fetchAndCacheAdminCode();
    _passwordController.addListener(() => setState(() {}));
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

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _adminCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal, // Friendly & modern base color
        ),
        primaryColor: Colors.teal,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.teal),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.tealAccent),
          ),
          labelStyle: TextStyle(color: Colors.teal),
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Sign Up'),
          centerTitle: true,
          elevation: 0,
        ),
        body: Stack(
          children: [
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Main illustration (network image)
                    Image.network(
                      'https://images.unsplash.com/photo-1519125323398-675f0ddb6308?auto=format&fit=crop&w=800&q=80',
                      height: height / 3,
                      width: MediaQuery.of(context).size.width,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Sign Up',
                      style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 30),
                    _buildTextField(
                      controller: _usernameController,
                      hintText: 'Username',
                      icon: Icons.person,
                      isPasswordField: false,
                      validator: FormBuilderValidators.required(),
                      inputType: TextInputType.text,
                    ),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: _emailController,
                      hintText: 'Email',
                      icon: Icons.email,
                      isPasswordField: false,
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.email()]),
                      inputType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: _passwordController,
                      hintText: 'Password',
                      icon: Icons.lock,
                      isPasswordField: true,
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.minLength(6)]),
                      inputType: TextInputType.text,
                      // Password visibility toggle and suffix icon
                      suffixIcon: IconButton(
                        icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                        onPressed: () {
                          setState(() => _isPasswordVisible = !_isPasswordVisible);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildTextField(
                      controller: _confirmPasswordController,
                      hintText: 'Confirm Password',
                      icon: Icons.lock_outline,
                      isPasswordField: true,
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Confirm your password';
                        if (val != _passwordController.text) return 'Passwords do not match';
                        return null;
                      },
                      inputType: TextInputType.text,
                      suffixIcon: IconButton(
                        icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                        onPressed: () {
                          setState(() => _isPasswordVisible = !_isPasswordVisible);
                        },
                      ),
                    ),
                    // Password strength indicator
                    if (_passwordController.text.isNotEmpty)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _passwordController.text.length >= 8
                              ? 'Strong password 💪'
                              : 'Weak password ❌',
                          style: TextStyle(
                            color: _passwordController.text.length >= 8 ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text('Register as: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF0B0B12),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.cyanAccent.withOpacity(0.6),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedRole,
                                dropdownColor: const Color(0xFF0B0B12),
                                style: const TextStyle(
                                    color: Colors.cyanAccent, fontWeight: FontWeight.bold),
                                iconEnabledColor: Colors.cyanAccent,
                                borderRadius: BorderRadius.circular(12),
                                items: [
                                  DropdownMenuItem(
                                    value: UserRole.admin.name,
                                    child: Text(
                                      'Admin (Authority: ${UserRole.admin.authorityLevel})',
                                      style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: UserRole.customer.name,
                                    child: Text(
                                      'Customer (Authority: ${UserRole.customer.authorityLevel})',
                                      style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: UserRole.cashier.name,
                                    child: Text(
                                      'Cashier (Authority: ${UserRole.cashier.authorityLevel})',
                                      style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedRole = value ?? UserRole.customer.name;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_selectedRole == UserRole.admin.name)
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: TextFormField(
                          controller: _adminCodeController,
                          obscureText: true,
                          style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFF0B0B12),
                            labelText: 'Admin Invite Code',
                            labelStyle: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold),
                            prefixIcon: const Icon(Icons.lock_outline, color: Colors.cyanAccent),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.cyanAccent),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.cyanAccent, width: 2),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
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
                    const SizedBox(height: 30),
                    GestureDetector(
                      onTap: (isSigningUp || _debouncing)
                          ? null
                          : () async {
                              setState(() => _debouncing = true);
                              await _signUp();
                              await Future.delayed(const Duration(seconds: 2));
                              if (mounted) setState(() => _debouncing = false);
                            },
                      child: Container(
                        width: double.infinity,
                        height: 45,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0B0B12),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.cyanAccent.withOpacity(0.8),
                              blurRadius: 16,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: isSigningUp
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.cyanAccent,
                                ),
                              )
                            : const Center(
                                child: Text(
                                  'Sign Up',
                                  style: TextStyle(
                                    color: Colors.cyanAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Google sign-in button (neon style)
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: isSigningUp ? null : _signUpWithGoogle,
                        child: Container(
                          height: 45,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B0B12),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blueAccent.withOpacity(0.8),
                                blurRadius: 16,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                          child: isSigningUp
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.blueAccent,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Google Logo with fallback
                                    Builder(
                                      builder: (context) {
                                        return Image.network(
                                          'https://upload.wikimedia.org/wikipedia/commons/thumb/5/53/Google_%22G%22_Logo.svg/512px-Google_%22G%22_Logo.svg.png',
                                          height: 24,
                                          width: 24,
                                          fit: BoxFit.contain,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Image.asset(
                                              'assets/images/lolo.png',
                                              height: 24,
                                              width: 24,
                                              fit: BoxFit.contain,
                                            );
                                          },
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 10),
                                    const Text(
                                      'Sign up with Google',
                                      style: TextStyle(
                                        color: Colors.blueAccent,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Already have an account?'),
                        const SizedBox(width: 5),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const LoginPage()),
                            );
                          },
                          child: const Text(
                            'Login',
                            style: TextStyle(
                                color: Colors.blue, fontWeight: FontWeight.bold),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Phone authentication row removed
                  ],
                ), // Column
              ), // Form
            ), // SingleChildScrollView
          ), // Center
        ), // SafeArea

        // Full-screen loading overlay while signing up
        if (isSigningUp)
          Positioned.fill(
            child: AbsorbPointer(
              child: Container(
                color: Colors.black.withOpacity(0.45),
                alignment: Alignment.center,
                child: const CircularProgressIndicator(
                  color: Colors.cyanAccent,
                ),
              ),
            ),
          ),
      ],
    ), // Stack
  ), // Scaffold
); // Theme
  }

  // A method to build reusable form input fields
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required bool isPasswordField,
    String? Function(String?)? validator,
    TextInputType? inputType,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: inputType ?? (isPasswordField ? TextInputType.text : TextInputType.text),
      obscureText: isPasswordField && !_isPasswordVisible,
      validator: validator,
      style: const TextStyle(
        color: Colors.cyanAccent,
        fontWeight: FontWeight.bold,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF0B0B12),
        labelText: hintText,
        labelStyle: const TextStyle(
          color: Colors.cyanAccent,
          fontWeight: FontWeight.bold,
        ),
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Colors.cyanAccent,
          fontWeight: FontWeight.bold,
        ),
        prefixIcon: Icon(icon, color: Colors.cyanAccent),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.cyanAccent, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.cyanAccent, width: 2),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        suffixIcon: suffixIcon,
      ),
    );
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSigningUp = true;
    });

    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    final String username = _usernameController.text.trim();
    final String role = _selectedRole;

    // If registering as admin, require invite code
    if (role == UserRole.admin.name) {
      if (_adminCodeController.text.trim() != _cachedAdminCode) {
        showToast(context: context, message: 'Invalid admin invite code');
        setState(() { isSigningUp = false; });
        return;
      }
    }

    await _handleRememberMe(email);

    try {
      _logger.i('signUp:attempt email=$email role=$role username=$username');
      // Check if an account already exists for this email and provide a helpful message
      final existingMethods = await _authService.getSignInMethodsForEmail(email);
      _logger.i('signUp:existingMethods=${existingMethods.join(',')}');
      if (existingMethods.isNotEmpty) {
  // Show a dialog with next steps instead of a simple toast
  await _showAccountExistsDialog(email, existingMethods);
  setState(() { isSigningUp = false; });
  return;
      }

      _logger.i('signUp:calling auth service for $email');
      final user = await _authService.signUpWithEmailAndPassword(
        context, email, password, username, roles: [role],
      );
      _logger.i('signUp:service returned user=${user?.uid}');
  if (user != null) {
        _logger.i('signUp:created uid=${user.uid} — navigating to home for role=$role');
        // Save roles in shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('user_roles', [role]);
        // Update UserProvider
        if (mounted) {
          final userProvider = Provider.of<UserProvider>(context, listen: false);
          userProvider.setRoles([role]);
        }
  showToast(context: context, message: 'User successfully created as $role');
        // Centralized navigation: go to AppRoutes.home and let the home
        // route decide which role-specific screen to show.
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
        }
      }
    } catch (e) {
      if (mounted) {
        if (e is FirebaseAuthException) {
          showToast(context: context, message: _friendlyErrorMessage(e));
        } else {
          showToast(context: context, message: 'An error occurred after signup: $e');
        }
      }
    } finally {
      setState(() {
        isSigningUp = false;
      });
    }
  }

  Future<void> _signUpWithGoogle() async {
    setState(() {
      isSigningUp = true;
    });
    try {
      final user = await _authService.signInWithGoogle(context);
      if (user != null) {
        // Check if user exists in Firestore and get roles
        final userDoc = await _authService.getUserDocument(user.uid);
        List<String> roles = ['customer'];
        if (userDoc != null && userDoc.exists && userDoc.data() != null && userDoc.data()!.containsKey('roles')) {
          final docRoles = userDoc.data()!['roles'];
          if (docRoles is List) {
            roles = List<String>.from(docRoles);
          }
        }
        // Update UserProvider and navigate
        if (mounted) {
          Provider.of<UserProvider>(context, listen: false).setRoles(roles);
          showToast(context: context, message: 'Signed up with Google');
          // Centralized navigation: go to AppRoutes.home and let the app decide
          // which role-specific screen to show.
          if (mounted) {
            Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
          }
        }
      } else {
        showToast(context: context, message: 'Google sign-in failed. Please try again.');
      }
    } catch (e) {
      if (e is FirebaseAuthException) {
        showToast(context: context, message: _friendlyErrorMessage(e));
      } else {
        showToast(context: context, message: 'Google sign-in error: $e');
      }
    } finally {
      setState(() {
        isSigningUp = false;
      });
    }
  }
}