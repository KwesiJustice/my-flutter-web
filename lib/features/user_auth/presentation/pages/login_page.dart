import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/firebase_auth_services.dart';
import 'package:pos/features/user_auth/presentation/pages/forget_password.dart';
import 'package:pos/features/user_auth/presentation/pages/sign_up_page.dart';
import 'package:pos/global/app_routes.dart';
import 'package:pos/global/toast.dart';
import 'package:pos/models/user_role.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // ----- state & services (reused) -----
  bool _isSigning = false;
  bool _rememberMe = false;
  final FirebaseAuthService _auth = FirebaseAuthService();
  final Logger _logger = Logger();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String _selectedRole = UserRole.customer.name;

  // ----- lifecycle -----
  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ----- helpers (reused) -----
  Future<void> _loadRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberedEmail = prefs.getString('remembered_email');
    if (!mounted) return;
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

  // Login state is now handled globally via a StreamBuilder in `main.dart`.

  bool _validateEmail(String email) {
    final emailRegex = RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,}$');
    return emailRegex.hasMatch(email);
  }

  bool _validatePassword(String password) => password.length >= 6;

  // Convert common FirebaseAuthException codes to friendly messages.
  String _friendlyErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address is badly formatted.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'This email is already in use. Try signing in instead.';
      case 'weak-password':
        return 'The password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return e.message ?? 'Authentication error. Please try again.';
    }
  }

  // ----- UI theme tokens -----
  static const _bgTop = Color(0xFF0B2A33);
  static const _bgBottom = Color(0xFF2B0A3D);
  static const _neon = Color(0xFF00F0FF);
  static const _neonSoft = Color(0xFF64E9FF);
  static const _cardFill = Color(0xB30F1722); // 70%
  static const _stroke = Color(0x664A5B66);   // 40%
  static const _hint = Color(0xFF8FA6B3);
  static const _text = Color(0xFFE6F3F9);


  // ----- build -----
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height = media.size.height;

    final textTheme = TextTheme(
      bodyMedium: GoogleFonts.plusJakartaSans(color: _text, fontSize: 14),
    );

    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _neon,
          brightness: Brightness.dark,
        ),
        textTheme: textTheme,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xE6101B26), // ~90%
          hintStyle: GoogleFonts.plusJakartaSans(color: _hint, fontSize: 14),
          labelStyle: GoogleFonts.plusJakartaSans(color: _hint),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.transparent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _neonSoft),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _neon,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            shadowColor: _neon.withOpacity(0.45),
            elevation: 8,
            textStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_bgTop, _bgBottom],
                ),
              ),
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                    // --- logo with glow ---
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.04),
                        border: Border.all(color: _neon.withOpacity(0.55), width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: _neon.withOpacity(0.30),
                            blurRadius: 28,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(Icons.all_inclusive_rounded, size: 40, color: _neon.withOpacity(0.95)),
                      ),
                    ),
                    const SizedBox(height: 18),
                    // --- brand ---
                    Text(
                      'INVSYS',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.orbitron(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 6,
                        color: _text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Next Generation Inventory',
                      style: GoogleFonts.plusJakartaSans(
                        color: _neonSoft,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- card ---
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: _cardFill,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: _stroke),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 40,
                            offset: Offset(0, 20),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onPrimary,
                                  fontSize: 15,
                                ),
                            decoration: InputDecoration(
                              filled: true,
                              hintText: 'Email Address',
                              prefixIcon: Icon(Icons.email_outlined, color: Theme.of(context).inputDecorationTheme.hintStyle?.color ?? Colors.grey),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _PasswordField(controller: _passwordController),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ForgotPassword())),
                              style: TextButton.styleFrom(padding: EdgeInsets.zero),
                              child: Text(
                                'Forgot Password?',
                                style: GoogleFonts.plusJakartaSans(
                                  color: _neonSoft,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Remember row
                          Row(
                            children: [
                              Checkbox.adaptive(
                                value: _rememberMe,
                                onChanged: (v) => setState(() => _rememberMe = v ?? false),
                                activeColor: _neon,
                                side: const BorderSide(color: _neonSoft),
                              ),
                              TextButton(
                                onPressed: () => setState(() => _rememberMe = !_rememberMe),
                                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                                child: Text(
                                  'Remember Me',
                                  style: GoogleFonts.plusJakartaSans(color: _hint),
                                ),
                              ),
                              const Spacer(),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // --- CTA ---
                          FilledButton(
                            onPressed: _isSigning ? null : _signIn,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              textStyle: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2,
                              ),
                            ),
                            child: _isSigning
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator.adaptive(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                    ),
                                  )
                                : const Text('SIGN IN'),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    // --- Sign up ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Don’t have an account?  ',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: _hint,
                                  fontSize: 14,
                                )),
                        TextButton(
                          onPressed: () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const SignUpPage()),
                              (route) => false,
                            );
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                          ),
                          child: Text(
                            'Sign up',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: _neonSoft,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // --- Role selector (modernized) ---
                    Opacity(
                      opacity: 0.85,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Login as:  ',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: _hint,
                                    fontWeight: FontWeight.w600,
                                  )),
                          DropdownMenu<String>(
                            width: 230,
                            initialSelection: _selectedRole,
                            textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: _text),
                            menuStyle: MenuStyle(
                              backgroundColor: WidgetStateProperty.all(const Color(0xFF0E1A23)),
                            ),
                            onSelected: (value) {
                              setState(() {
                                _selectedRole = value ?? UserRole.customer.name;
                              });
                            },
                            dropdownMenuEntries: [
                              DropdownMenuEntry<String>(
                                value: UserRole.admin.name,
                                label: 'Admin (Authority: ${UserRole.admin.authorityLevel})',
                              ),
                              DropdownMenuEntry<String>(
                                value: UserRole.customer.name,
                                label: 'Customer (Authority: ${UserRole.customer.authorityLevel})',
                              ),
                              DropdownMenuEntry<String>(
                                value: UserRole.cashier.name,
                                label: 'Cashier (Authority: ${UserRole.cashier.authorityLevel})',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: height * 0.04),
                  ],
                ),
                  ),
                ),
              ),
            ),

            // Full-screen loading overlay while signing in
            if (_isSigning)
              Positioned.fill(
                child: AbsorbPointer(
                  child: Container(
                    color: Colors.black.withOpacity(0.45),
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ----- actions (reused from your original page) -----
  Future<void> _signIn() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      if (!mounted) return;
      showToast(context: context, message: 'No internet connection');
      return;
    }
    if (_isSigning) return;

    setState(() => _isSigning = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final role = _selectedRole;

    if (email.isEmpty) {
      showToast(context: context, message: 'Please enter your email');
      setState(() => _isSigning = false);
      return;
    } else if (!_validateEmail(email)) {
      showToast(context: context, message: 'Please enter a valid email address');
      setState(() => _isSigning = false);
      return;
    }
    if (password.isEmpty) {
      showToast(context: context, message: 'Please enter your password');
      setState(() => _isSigning = false);
      return;
    } else if (!_validatePassword(password)) {
      showToast(context: context, message: 'Password must be at least 6 characters');
      setState(() => _isSigning = false);
      return;
    }

    await _handleRememberMe(email);

    try {
      _logger.i('signIn:attempt email=$email role=$role');
      final result = await _auth.signInWithEmailAndPassword(context, email, password);
      _logger.i('signIn:auth service returned ${result != null ? 'success' : 'null'}');
      if (result != null && result['user'] != null) {
        _logger.i('signIn:verified roles=${(result['roles'] as List<String>).join(',')} — navigating for role=$role');
        final List<String> fetchedRoles = result['roles'] ?? ['customer'];
        if (!fetchedRoles.contains(role)) {
          showToast(context: context, message: 'You do not have permission for this role. Please contact an admin.');
          setState(() => _isSigning = false);
          return;
        }
        showToast(context: context, message: 'User successfully signed in as $role');
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('user_roles', fetchedRoles);
        if (!mounted) return;
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        userProvider.setRoles(fetchedRoles);

        if (!mounted) return;
  // Centralize post-login navigation: let the app Auth handler redirect
  // to the correct role-based home via AppRoutes.home. This prevents
  // double-navigation and keeps routing logic in one place.
  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
      } else {
        showToast(context: context, message: 'Invalid credentials, please try again.');
      }
    } catch (e) {
      if (!mounted) return;
      if (e is FirebaseAuthException) {
        showToast(context: context, message: _friendlyErrorMessage(e));
      } else {
        showToast(context: context, message: 'An unexpected error occurred: $e');
      }
    } finally {
      if (!mounted) return;
      setState(() => _isSigning = false);
    }
  }
}

// --- private password field with neon toggle (modernized) ---
class _PasswordField extends StatefulWidget {
  const _PasswordField({required this.controller});
  final TextEditingController controller;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hintColor = theme.inputDecorationTheme.hintStyle?.color ?? Colors.grey;
    const neonSoft = _LoginPageState._neonSoft;
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onPrimary,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        filled: true,
        hintText: 'Password',
        prefixIcon: Icon(Icons.lock_outline, color: hintColor),
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: neonSoft),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}