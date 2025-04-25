import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pos/features/user_auth/firebase_auth_implementation/firebase_auth_services.dart';
import 'package:pos/features/user_auth/presentation/pages/forget_password.dart';
import 'package:pos/features/user_auth/presentation/pages/sign_up_page.dart';
import 'package:pos/features/user_auth/presentation/widgets/form_container_widget.dart';
import 'package:pos/global/toast.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isSigning = false;
  bool _isPasswordVisible = false;
  final FirebaseAuthService _auth = FirebaseAuthService();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Login"),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'images/root.png',
                  height: height / 3,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Login",
                  style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),
                FormContainerWidget(
                  icon: Icons.person,
                  decoration:
                      const InputDecoration(border: OutlineInputBorder(),
                      ),
                  controller: _emailController,
                  hintText: "Email",
                  textInputType: TextInputType.emailAddress,
                  suffixIcon: null,
                  isPasswordField: false,
                  obscureText: false,
                ),
                const SizedBox(height: 10),
                FormContainerWidget(
                  icon: Icons.lock,
                  decoration:
                      const InputDecoration(border: OutlineInputBorder()),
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
                const ForgotPassword(),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: _isSigning ? null : _signIn,
                  child: Container(
                    width: double.infinity,
                    height: 45,
                    decoration: BoxDecoration(
                      color: _isSigning ? Colors.grey : Colors.blue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: _isSigning
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              "Login",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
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

  Future<void> _signIn() async {
    setState(() {
      _isSigning = true;  // Set loading state to true when the user initiates login
    });

    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      showToast(message: "Please fill in all fields");
      setState(() {
        _isSigning = false;  // Reset loading state if fields are empty
      });
      return;
    }

    try {
      // Attempt to sign in using the Firebase service
      User? user = await _auth.signInWithEmailAndPassword(email, password);

      if (user != null) {
        showToast(message: "User successfully signed in");
        if (mounted) {
          Navigator.pushNamed(context, "/home");
        }
      } else {
        showToast(message: "Invalid credentials, please try again.");
      }
    } on FirebaseAuthException catch (e) {
      // Handle Firebase authentication errors and display custom messages
      showToast(message: _getErrorMessage(e.code));
    } catch (e) {
      // Handle any other errors (e.g., network issues)
      showToast(message: "An unexpected error occurred: $e");
    } finally {
      setState(() {
        _isSigning = false;  // Always reset loading state after the sign-in process
      });
    }
  }

  // Function to return custom error messages based on the FirebaseAuthException error code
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