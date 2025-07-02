import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// ForgotPassword widget provides a UI for users to request a password reset via email.
class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final TextEditingController emailController = TextEditingController();
  final FirebaseAuth auth = FirebaseAuth.instance;
  bool _isLoading = false;
  bool _emailSent = false;
  String? _errorText;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  bool _validateEmail(String email) {
    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}");
    return emailRegex.hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 35),
      child: Align(
        alignment: Alignment.centerRight,
        child: InkWell(
          onTap: () {
            _showForgotPasswordDialog(context);
          },
          child: const Text(
            "Forgot Password?",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.blue,
            ),
            semanticsLabel: 'Forgot your password? Tap to reset.',
          ),
        ),
      ),
    );
  }

  /// Shows a dialog for the user to enter their email and request a password reset.
  void _showForgotPasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).dialogTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 24),
                        const Text(
                          "Forgot Your Password",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.close),
                          tooltip: 'Close dialog',
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (!_emailSent) ...[
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofocus: true,
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: "Enter your Email",
                          hintText: "e.g. abc@gmail.com",
                          errorText: _errorText,
                        ),
                        onSubmitted: (_) => _sendReset(context, setState),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _isLoading ? null : () => _sendReset(context, setState),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  "Send",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ] else ...[
                      const Icon(Icons.check_circle, color: Colors.green, size: 48),
                      const SizedBox(height: 12),
                      const Text(
                        "A reset password link has been sent to your email. Please check your inbox and follow the instructions to create a new password.",
                        style: TextStyle(fontSize: 14, color: Colors.black87),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            setState(() {
                              _emailSent = false;
                              emailController.clear();
                            });
                          },
                          child: const Text('Back to Login'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    const Text(
                      "You'll receive an email with a link to reset your password. Follow the instructions in the email to create a new password.",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _sendReset(BuildContext context, void Function(void Function()) setState) async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _errorText = "Please enter your email address.");
      return;
    }
    if (!_validateEmail(email)) {
      setState(() => _errorText = "Please enter a valid email address.");
      return;
    }
    setState(() {
      _isLoading = true;
      _errorText = null;
    });
    try {
      await auth.sendPasswordResetEmail(email: email);
      setState(() {
        _emailSent = true;
      });
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = 'No user found for that email.';
          break;
        case 'invalid-email':
          message = 'The email address is not valid.';
          break;
        case 'too-many-requests':
          message = 'Too many requests. Please try again later.';
          break;
        default:
          message = 'An error occurred. Please try again.';
      }
      setState(() => _errorText = message);
    } catch (error) {
      setState(() => _errorText = 'An error occurred. Please try again.');
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
