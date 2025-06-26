// This file was previously named with an invalid Dart filename.
// All code is now in a valid Dart file. Please update any imports referencing the old file.

// This file is now deprecated. All code has been moved to register_product_temp.dart. Please use that file instead.

// If you are seeing this file, update your imports to use:
// import 'package:pos/screens/register_product_temp.dart';

// Deprecated: Remove unused imports and fields

import 'package:flutter/material.dart';

class ProductRegistrationScreen extends StatelessWidget {
  const ProductRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Register Product"),
      ),
      body: const Center(
        child: Text("This screen is deprecated. Please use the new product registration screen."),
      ),
    );
  }
}
