import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:pos/features/user_auth/presentation/pages/login_page.dart';
import 'package:pos/features/user_auth/presentation/pages/phone_auth.dart';
import 'package:pos/features/user_auth/presentation/widgets/form_container_widget.dart';
import 'package:pos/global/toast.dart';
import 'package:pos/models/user_role.dart';
import 'package:provider/provider.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool isSigningUp = false;
  bool _rememberMe = false;
  String _selectedRole = UserRole.customer.name;
  final TextEditingController _adminCodeController = TextEditingController();

  Future<String> fetchAdminInviteCode() async {
    final remoteConfig = FirebaseRemoteConfig.instance;
    await remoteConfig.setDefaults({'admin_invite_code': 'changeme'});
    await remoteConfig.fetchAndActivate();
    return remoteConfig.getString('admin_invite_code');
  }

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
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
    _adminCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Sign Up"),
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
                Image.asset(
                  'images/get.png',
                  height: height / 3,
                  width: MediaQuery.of(context).size.width,
                  fit: BoxFit.cover,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Sign Up",
                  style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),
                _buildTextField(
                  controller: _usernameController,
                  hintText: "Username",
                  icon: Icons.person,
                  isPasswordField: false,
                ),
                const SizedBox(height: 10),
                _buildTextField(
                  controller: _emailController,
                  hintText: "Email",
                  icon: Icons.email,
                  isPasswordField: false,
                ),
                const SizedBox(height: 10),
                _buildTextField(
                  controller: _passwordController,
                  hintText: "Password",
                  icon: Icons.lock,
                  isPasswordField: true,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text("Register as: ", style: TextStyle(fontWeight: FontWeight.bold)),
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
                  onTap: isSigningUp ? null : _signUp,
                  child: Container(
                    width: double.infinity,
                    height: 45,
                    decoration: BoxDecoration(
                      color: isSigningUp ? Colors.grey : Colors.blue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: isSigningUp
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Sign Up",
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
                    icon: Image.asset(
                      'assets/images/WhatsApp Image 2025-06-27 at 21.32.17 Medium.png',
                      height: 24,
                      width: 24,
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
                    const Text("Already have an account?"),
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
                        "Login",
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
                    const Text("Sign in with phone number "),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (context) =>
                                  const PhoneAuthentication()),
                        );
                      },
                      child: const Text(
                        "Phone Authentication",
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
    );
  }

  // A method to build reusable form input fields
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required bool isPasswordField,
  }) {
    return FormContainerWidget(
      icon: icon,
      decoration: const InputDecoration(border: OutlineInputBorder()),
      controller: controller,
      hintText: hintText,
      textInputType: isPasswordField
          ? TextInputType.text
          : TextInputType.emailAddress,
      suffixIcon: null,
      isPasswordField: isPasswordField,
      obscureText: isPasswordField,
    );
  }

  void _signUp() async {
    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _usernameController.text.isEmpty) {
      showToast(message: "Please fill out all fields");
      return;
    }

    setState(() {
      isSigningUp = true;
    });

    String email = _emailController.text.trim();
    String password = _passwordController.text;
    String username = _usernameController.text.trim();

    String role = _selectedRole;
    // If registering as admin, require invite code
    if (role == UserRole.admin.name) {
      final remoteCode = await fetchAdminInviteCode();
      if (_adminCodeController.text.trim() != remoteCode) {
        showToast(message: "Invalid admin invite code");
        setState(() { isSigningUp = false; });
        return;
      }
    }

    await _handleRememberMe(email);


    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        // Store user details in Firestore with selected role as an array
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'username': username,
          'email': email,
          'roles': [role],
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Fetch roles from Firestore and update UserProvider
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        List<String> roles = [role];
        if (userDoc.exists && userDoc.data() != null && userDoc.data()!.containsKey('roles')) {
          final docRoles = userDoc['roles'];
          if (docRoles is List) {
            roles = List<String>.from(docRoles);
          }
        }
        // Save roles in shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('user_roles', roles);
        // Update UserProvider
        if (mounted) {
          try {
            // Import provider only when needed
            // ignore: use_build_context_synchronously
            // ignore: use_build_context_synchronously
            // ignore: unnecessary_import
            // Provider must be imported at the top of the file
            // Use Provider.of<UserProvider>(...) to update roles
            final userProvider = Provider.of<UserProvider>(context, listen: false);
            userProvider.setRoles(roles);
          } catch (_) {}
          showToast(message: "User successfully created as $role");
          Navigator.pushReplacementNamed(context, "/home");
        }
      } else {
        showToast(message: "An error occurred. Please try again.");
      }
    } catch (e) {
      showToast(message: "Error: $e");
    }

    setState(() {
      isSigningUp = false;
    });
  }

  Future<void> _signUpWithGoogle() async {
    setState(() {
      isSigningUp = true;
    });
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => isSigningUp = false);
        return; // User cancelled
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      final User? user = userCredential.user;
      if (user != null) {
        // Check if user exists in Firestore
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (!userDoc.exists) {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'username': user.displayName ?? '',
            'email': user.email,
            'role': 'customer',
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
        if (mounted) {
          showToast(message: "Signed up with Google");
          Navigator.pushReplacementNamed(context, "/home");
        }
      } else {
        showToast(message: "Google sign-in failed. Please try again.");
      }
    } on FirebaseAuthException catch (e) {
      showToast(message: "Google sign-in error: ${e.message}");
    } catch (e) {
      showToast(message: "Google sign-in error: $e");
    } finally {
      setState(() {
        isSigningUp = false;
      });
    }
  }
}