import 'package:flutter/material.dart';
import 'package:pos/features/user_auth/presentation/pages/login_page.dart';

class SplashScreen extends StatefulWidget {
  final Widget? child;
  const SplashScreen({super.key, this.child});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isLogoLoaded = false;
  bool _isBackgroundVisible = false;

  @override
  void initState() {
    super.initState();

    // Step 1: Show logo only for 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _isLogoLoaded = true; // Logo has finished displaying
      });

      // Step 2: Now display the background after logo disappears
      Future.delayed(Duration(milliseconds: 300), () {
        setState(() {
          _isBackgroundVisible = true;
        });
      });
    });

    // Step 3: Proceed to next screen
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => widget.child ?? const LoginPage()),
          (route) => false,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Show background only after logo phase is done and background is visible
          if (_isLogoLoaded && _isBackgroundVisible)
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: 1.0,
                duration: const Duration(seconds: 2),
                child: Image.asset(
                  'assets/images/splash_background.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          // Show logo only during logo phase
          if (!_isLogoLoaded)
            Center(
              child: Hero(
                tag: 'logo',
                child: Image.asset(
                  'assets/images/logo.png',
                  width: MediaQuery.of(context).size.width / 2,
                ),
              ),
            ),
          // Show splash UI (without logo) only after background is visible
          if (_isLogoLoaded && _isBackgroundVisible)
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Welcome To POS",
                    style: TextStyle(
                      color: Colors.blueAccent,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blueAccent),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}