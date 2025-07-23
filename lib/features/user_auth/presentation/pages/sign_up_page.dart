import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/firebase_auth_services.dart';
// import 'package:google_sign_in/google_sign_in.dart';
import 'package:pos/features/user_auth/presentation/pages/login_page.dart';
import 'package:pos/features/user_auth/presentation/pages/phone_auth.dart';
import 'package:pos/features/user_auth/presentation/widgets/form_container_widget.dart';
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
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool isSigningUp = false;
  bool _rememberMe = false;
  String _selectedRole = UserRole.customer.name;
  final TextEditingController _adminCodeController = TextEditingController();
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
          brightness: Brightness.light,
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
        body: SafeArea(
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
                        const Text('Register as: ', style:
                        TextStyle(fontWeight: FontWeight.bold)),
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
                    if (_selectedRole == UserRole.admin.name)
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: TextField(
                          controller: _adminCodeController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Admin Invite Code',
                            prefixIcon: Icon(Icons.lock_outline),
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
                          color: (isSigningUp || _debouncing)
                              ? Theme.of(context).disabledColor
                              : Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: isSigningUp
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  'Sign Up',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Google sign-in button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: Builder(
                          builder: (context) {
                            return Image.network(
                              'https://upload.wikimedia.org/wikipedia/commons/thumb/5/53/Google_%22G%22_Logo.svg/512px-Google_%22G%22_Logo.svg.png',
                              height: 24,
                              width: 24,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                // Fallback to a local asset if network fails
                                return Image.asset(
                                  'assets/images/lolo.png', // Use a reliable local logo asset
                                  height: 24,
                                  width: 24,
                                  fit: BoxFit.contain,
                                );
                              },
                            );
                          },
                        ),
                        label: const Text(
                          'Sign up with Google',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        onPressed: isSigningUp ? null : _signUpWithGoogle,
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Sign in with phone number '),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const PhoneAuthentication()),
                            );
                          },
                          child: const Text(
                            'Phone Authentication',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.blue),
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
      ),
    );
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
    return FormContainerWidget(
      icon: icon,
      controller: controller,
      hintText: hintText,
      inputType: inputType ?? (isPasswordField ? TextInputType.text : TextInputType.text),
      isPasswordField: isPasswordField,
      validator: validator,
      suffixIcon: suffixIcon,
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
      final user = await _authService.signUpWithEmailAndPassword(
        context, email, password, username, roles: [role],
      );
      if (user != null) {
        // Save roles in shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('user_roles', [role]);
        // Update UserProvider
        if (mounted) {
          final userProvider = Provider.of<UserProvider>(context, listen: false);
          userProvider.setRoles([role]);
        }
        showToast(context: context, message: 'User successfully created as $role');
        await user.sendEmailVerification();
        showToast(context: context, message: 'Verification email sent. Please check your inbox.');
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      if (mounted) {
        showToast(context: context, message: 'An error occurred after signup: $e');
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
        showToast(context: context, message: 'Google sign-in error: $e');
      }
    } finally {
      setState(() {
        isSigningUp = false;
      });
    }
  }
}