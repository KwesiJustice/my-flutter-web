// import 'dart:io' show File;
// import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'package:gallery_saver/gallery_saver.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:pos/features/user_auth/firebase_auth_implementation/firebase_auth_services.dart';
// import 'package:pos/provider/user_provider.dart';
// import 'package:pos/screens/cart_screen.dart';
// import 'package:pos/screens/product_list_screen.dart';
// import 'package:pos/screens/qr_code_display_screen.dart';
// import 'package:pos/screens/qr_scanner.dart';
// import 'package:pos/screens/unique_code_display_screen.dart';
// import 'package:pos/theme/theme_provider.dart';
// import 'package:pos/utils/web_download_helper.dart';
import 'package:pos/widgets/badge_widget.dart';
import 'package:screenshot/screenshot.dart';
// import 'package:pos/widgets/confetti_widget.dart';
// import 'package:pos/widgets/recent_activity_widget.dart';
// import 'package:printing/printing.dart';
// import 'package:provider/provider.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:screenshot/screenshot.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:shared_preferences/shared_preferences.dart';

/// ProductRegistrationScreen allows admins to register products, generate QR codes, and manage inventory.
///
/// Improvements:
/// - Added onboarding dialog for first-time users.
/// - Improved error handling and user feedback.
/// - Added more comments for maintainability.
/// - Ensured accessibility and responsive design.
///
class ProductRegistrationScreen extends StatefulWidget {
  const ProductRegistrationScreen({super.key});

  @override
  ProductRegistrationScreenState createState() => ProductRegistrationScreenState();
}

class ProductRegistrationScreenState extends State<ProductRegistrationScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _uniqueCodeController = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _priceFocus = FocusNode();
  final FocusNode _quantityFocus = FocusNode();
  final FocusNode _descriptionFocus = FocusNode();
  final FocusNode _uniqueCodeFocus = FocusNode();
  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _uniqueCodeController.dispose();
    _nameFocus.dispose();
    _priceFocus.dispose();
    _quantityFocus.dispose();
    _descriptionFocus.dispose();
    _uniqueCodeFocus.dispose();
    super.dispose();
  }
  final ScreenshotController screenshotController = ScreenshotController();
  // String? _generatedQRCode; // Removed unused field
  // final List<String> _scannedQRCodes = [];
  // final List<Map<String, dynamic>> _cartItems = [];
  bool _isProcessing = false;
  bool _showConfetti = false;
  int _productsRegistered = 0;
  List<Map<String, dynamic>> _recentProducts = [];
  int _streak = 1;
  bool _onboardingShown = false;

  // Show onboarding dialog for first-time users
  @override
  void initState() {
    super.initState();
    _showOnboardingIfNeeded();
  }

  Future<void> _showOnboardingIfNeeded() async {
    if (!_onboardingShown) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Welcome!'),
            content: const Text('Register products here. Fill in the details and tap Register Product.'),
            actions: [
              TextButton(
                onPressed: () {
                  setState(() => _onboardingShown = true);
                  Navigator.of(context).pop();
                },
                child: const Text('Got it!'),
              ),
            ],
          ),
        );
      }
    }
  }

  // Add product to recent products and update streak
  void _addToRecentProducts(Map<String, dynamic> product) {
    setState(() {
      _recentProducts.insert(0, product);
      if (_recentProducts.length > 5) {
        _recentProducts = _recentProducts.sublist(0, 5);
      }
      _productsRegistered++;
      _streak++;
      _showConfetti = true;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showConfetti = false);
    });
  }

  // Use a Form and TextFormField for validation
  final _formKey = GlobalKey<FormState>();

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    required FocusNode focusNode,
    FocusNode? nextFocus,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool enabled = true,
    bool autofocus = false,
    String? tooltip,
  }) {
    return Tooltip(
      message: tooltip ?? labelText,
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        focusNode: focusNode,
        autofocus: autofocus,
        decoration: InputDecoration(
          labelText: labelText,
          border: const OutlineInputBorder(),
          prefixIcon: Icon(icon),
        ),
        keyboardType: keyboardType,
        validator: validator,
        textInputAction: nextFocus != null ? TextInputAction.next : TextInputAction.done,
        onFieldSubmitted: (_) {
          if (nextFocus != null) {
            FocusScope.of(context).requestFocus(nextFocus);
          } else {
            FocusScope.of(context).unfocus();
          }
        },
      ),
    );
  }

  // Example: Add validation logic for product registration
  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Product name is required.';
    }
    return null;
  }
  String? _validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Price is required.';
    }
    final price = double.tryParse(value);
    if (price == null || price < 0) {
      return 'Enter a valid positive price.';
    }
    return null;
  }
  String? _validateQuantity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Quantity is required.';
    }
    final qty = int.tryParse(value);
    if (qty == null || qty < 0) {
      return 'Enter a valid non-negative quantity.';
    }
    return null;
  }
  String? _validateUniqueCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Unique code is required.';
    }
    if (value.length < 4) {
      return 'Unique code must be at least 4 characters.';
    }
    return null;
  }

  // Error handling for product registration using Form validation
  Future<void> _registerProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isProcessing = true);
    try {
      final uniqueCode = _uniqueCodeController.text.trim();
      // Check for duplicate unique code
      final query = await FirebaseFirestore.instance
          .collection('products')
          .where('uniqueCode', isEqualTo: uniqueCode)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A product with this unique code already exists.')),
        );
        setState(() => _isProcessing = false);
        return;
      }
      final product = {
        'name': _nameController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
        'quantity': int.parse(_quantityController.text.trim()),
        'description': _descriptionController.text.trim(),
        'uniqueCode': uniqueCode,
        'createdAt': FieldValue.serverTimestamp(),
      };
      await FirebaseFirestore.instance.collection('products').add(product);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product registered successfully!')),
      );
      _addToRecentProducts(product);
      _formKey.currentState!.reset();
      _nameController.clear();
      _priceController.clear();
      _quantityController.clear();
      _descriptionController.clear();
      _uniqueCodeController.clear();
    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Firestore error: ${e.message}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to register product: $e')),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }
  // Example build method for the registration form
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Product')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_showConfetti)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Icon(Icons.celebration, color: Colors.orange, size: 36),
                  ),
                _buildTextFormField(
                  controller: _nameController,
                  labelText: 'Product Name',
                  icon: Icons.label,
                  focusNode: _nameFocus,
                  nextFocus: _priceFocus,
                  validator: _validateName,
                  autofocus: true,
                  tooltip: 'Enter the product name',
                ),
                const SizedBox(height: 12),
                _buildTextFormField(
                  controller: _priceController,
                  labelText: 'Price',
                  icon: Icons.attach_money,
                  focusNode: _priceFocus,
                  nextFocus: _quantityFocus,
                  keyboardType: TextInputType.number,
                  validator: _validatePrice,
                  tooltip: 'Enter the product price',
                ),
                const SizedBox(height: 12),
                _buildTextFormField(
                  controller: _quantityController,
                  labelText: 'Quantity',
                  icon: Icons.confirmation_number,
                  focusNode: _quantityFocus,
                  nextFocus: _uniqueCodeFocus,
                  keyboardType: TextInputType.number,
                  validator: _validateQuantity,
                  tooltip: 'Enter the product quantity',
                ),
                const SizedBox(height: 12),
                _buildTextFormField(
                  controller: _uniqueCodeController,
                  labelText: 'Unique Code',
                  icon: Icons.qr_code,
                  focusNode: _uniqueCodeFocus,
                  nextFocus: _descriptionFocus,
                  validator: _validateUniqueCode,
                  tooltip: 'Enter a unique code for the product',
                ),
                const SizedBox(height: 12),
                _buildTextFormField(
                  controller: _descriptionController,
                  labelText: 'Description',
                  icon: Icons.description,
                  focusNode: _descriptionFocus,
                  validator: null,
                  tooltip: 'Enter a description (optional)',
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: _isProcessing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Register Product'),
                    onPressed: _isProcessing ? null : _registerProduct,
                  ),
                ),
                const SizedBox(height: 24),
                // Show recent products
                if (_recentProducts.isNotEmpty)
                  _RecentProductsList(products: _recentProducts),
                // Show registration streak
                Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: _BadgeRow(streak: _streak, total: _productsRegistered),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}

// Extracted widget for recent products list
class _RecentProductsList extends StatelessWidget {
  final List<Map<String, dynamic>> products;
  const _RecentProductsList({required this.products});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recently Registered:', style: TextStyle(fontWeight: FontWeight.bold)),
        ...products.map((p) => ListTile(
              title: Text(p['name'].toString()),
              subtitle: Text('Price: ${p['price']} | Qty: ${p['quantity']} | Code: ${p['uniqueCode']}'),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                tooltip: 'Copy product info',
                onPressed: () {
                  final info = 'Name: ${p['name']}, Price: ${p['price']}, Qty: ${p['quantity']}, Code: ${p['uniqueCode']}';
                  Clipboard.setData(ClipboardData(text: info));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Product info copied!')),
                  );
                },
              ),
            )),
      ],
    );
  }
}

// Extracted widget for badge row
class _BadgeRow extends StatelessWidget {
  final int streak;
  final int total;
  const _BadgeRow({required this.streak, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BadgeWidget(
          label: 'Streak: $streak',
          icon: Icons.local_fire_department,
        ),
        const SizedBox(width: 16),
        BadgeWidget(
          label: 'Total: $total',
          icon: Icons.star,
        ),
      ],
    );
  }
  // ...existing code...
}
