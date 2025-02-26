import 'dart:math';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:path/path.dart' as state;
import 'package:pos/screens/cart_screen.dart';
import 'package:pos/screens/product_list_screen.dart';
import 'package:pos/screens/qr_code_display_screen.dart';
import 'package:pos/screens/unique_code_display_screen.dart';
import 'package:pos/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';

class ProductRegistrationScreen extends StatefulWidget {
  const ProductRegistrationScreen({super.key});

  @override
  ProductRegistrationScreenState createState() =>
      ProductRegistrationScreenState();
}

class ProductRegistrationScreenState extends State<ProductRegistrationScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _uniqueCodeController = TextEditingController();
  final ScreenshotController screenshotController = ScreenshotController();
  String? _generatedQRCode;
  final List<String> _scannedQRCodes = [];
  final List<Map<String, dynamic>> _cartItems = [];
  bool _isProcessing = false;

  // Utility method to build text fields
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    required InputDecoration decoration,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(labelText: labelText),
      keyboardType: keyboardType,
    );
  }

  // Method to generate a unique number
  String _generateUniqueNumber() {
    final random = Random();
    final uniqueNumber = random.nextInt(1000000).toString().padLeft(6, '0');
    return uniqueNumber;
  }

  // Method to register product and generate QR code
  Future<void> _registerProduct() async {
    final name = _nameController.text;
    final priceText = _priceController.text;
    final description = _descriptionController.text;
    final quantityText = _quantityController.text;

    if (name.isEmpty ||
        priceText.isEmpty ||
        description.isEmpty ||
        quantityText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final price = double.parse(priceText);
      final quantity = int.parse(quantityText);
      final uniqueNumber = _generateUniqueNumber();

      final productRef =
          await FirebaseFirestore.instance.collection('products').add({
        'name': name,
        'price': price,
        'description': description,
        'quantity': quantity,
        'uniqueNumber': uniqueNumber,
        'qrCode': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await productRef.update({'qrCode': productRef.id});

      setState(() {
        _generatedQRCode = productRef.id;
        _nameController.clear();
        _priceController.clear();
        _descriptionController.clear();
        _quantityController.clear();
        _isProcessing = false;
      });

      ScaffoldMessenger.of(context.mounted as BuildContext).showSnackBar(
        const SnackBar(content: Text("Product registered successfully!")),
      );
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid price or quantity format")),
        );
      }
    }
  }

  // Method to retrieve product by unique number
  Future<void> _fetchProductByUniqueNumber() async {
    final uniqueCode = _uniqueCodeController.text.trim();
    if (uniqueCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter the unique code")),
      );
      return;
    }

    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('uniqueNumber', isEqualTo: uniqueCode)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final productData = querySnapshot.docs.first.data();
        final productId = querySnapshot.docs.first.id;

        // Check if the product is already in the cart
        final existingCartItemIndex =
            _cartItems.indexWhere((item) => item['id'] == productId);

        setState(() {
          if (existingCartItemIndex != -1) {
            // Increment quantity if the item is already in the cart
            _cartItems[existingCartItemIndex]['quantity']++;
          } else {
            // Add a new item to the cart
            _cartItems.add({
              'id': productId,
              'name': productData['name'],
              'price': productData['price'],
              'description': productData['description'],
              'quantity': 1, // Default quantity for a new cart item
            });
          }
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Product added to cart!")),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("No product found with this code")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error fetching product: $e")),
        );
      }
    }
  }

  // Method to scan QR code
  Future<void> _scanQRCode() async {
    if (!mounted) return; // Ensure widget is still mounted before pushing
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text("Scan QR Code")),
          body: MobileScanner(
            onDetect: (BarcodeCapture capture) async {
              if (capture.barcodes.isNotEmpty) {
                String scannedCode = capture.barcodes.first.rawValue ?? "";

                // Delay pop to prevent multiple detections
                await Future.delayed(Duration(milliseconds: 500));

                if (!mounted) return; // Check before using context
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    Navigator.pop(context); // Close scanner after scan
                  }
                });

                // Fetch product details from Firestore
                final productDoc = await FirebaseFirestore.instance
                    .collection('products')
                    .doc(scannedCode)
                    .get();

                if (productDoc.exists) {
                  final productData = productDoc.data()!;
                  final existingCartItemIndex = _cartItems
                      .indexWhere((item) => item['id'] == scannedCode);

                  if (mounted) {
                    setState(() {
                      if (existingCartItemIndex != -1) {
                        _cartItems[existingCartItemIndex]['quantity']++;
                      } else {
                        _cartItems.add({
                          'id': scannedCode,
                          'name': productData['name'],
                          'price': productData['price'],
                          'description': productData['description'],
                          'quantity': 1,
                        });
                      }
                    });

                    ScaffoldMessenger.of(state.context as BuildContext)
                        .showSnackBar(
                      SnackBar(
                          content:
                              Text("${productData['name']} added to cart!")),
                    );
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(state.context as BuildContext)
                        .showSnackBar(
                      SnackBar(content: Text("Product not found!")),
                    );
                  }
                }
              }
            },
          ),
        ),
      ),
    );
  }

  // Method to capture screenshot of QR code
  Future<void> _captureQRCodeScreenshot() async {
    if (_generatedQRCode != null) {
      final directory = await getApplicationDocumentsDirectory();
      final imagePath = '${directory.path}/${_generatedQRCode!}.png';

      try {
        await screenshotController.captureAndSave(
          directory.path,
          fileName: '${_generatedQRCode!}.png',
        );
        setState(() {
          _scannedQRCodes
              .add(imagePath); // Store the path of the saved QR code image
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("QR Code saved at $imagePath")),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to save QR Code: $e")),
          );
        }
      }
    }
  }

  void _navigateToQRCodeDisplayScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            QRCodeDisplayScreen(scannedQRCodes: _scannedQRCodes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return SafeArea(
      child: Card.outlined(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Scaffold(
            appBar: AppBar(
              title: const Text("Register Product"),
              actions: [
                IconButton(
                  icon: Icon(
                      themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode),
                  onPressed: () {
                    themeProvider.toggleTheme();
                  },
                ),
              ],
            ),
            body: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: double.minPositive),
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _buildTextField(
                              decoration: InputDecoration(border: OutlineInputBorder()),
                              controller: _nameController,
                              labelText: "Product Name"),
                          _buildTextField(
                            decoration: InputDecoration(border: OutlineInputBorder()),
                            controller: _priceController,
                            labelText: "Price",
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                              decoration: InputDecoration(border: OutlineInputBorder()),
                              controller: _descriptionController,
                              labelText: "Description"),
                          _buildTextField(
                            decoration: InputDecoration(border: OutlineInputBorder()),
                            controller: _quantityController,
                            labelText: "Quantity",
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16.0),
                          ElevatedButton(
                            onPressed: _isProcessing
                                ? null
                                : _registerProduct, // Disable button while processing
                            child: _isProcessing
                                ? const CircularProgressIndicator() // Show a loading indicator while processing
                                : const Text("Register Product and Generate QR Code"),
                          ),
                          const SizedBox(height: 24.0),
                          _buildTextField(
                            decoration: InputDecoration(border: OutlineInputBorder()),
                            controller: _uniqueCodeController,
                            labelText: "Enter Unique Code to Add to Cart",
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _fetchProductByUniqueNumber,
                            child: const Text("Fetch and Add to Cart"),
                          ),
                          const SizedBox(height: 24.0),
                          if (_generatedQRCode != null)
                            Screenshot(
                              controller: screenshotController,
                              child: Column(
                                children: [
                                  const Text("QR Code for Product ID:"),
                                  QrImageView(
                                    data: _generatedQRCode!,
                                    version: QrVersions.auto,
                                    size: 200.0,
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: _captureQRCodeScreenshot,
                                    child: const Text("Save QR Code"),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _scanQRCode,
                            child: const Text("Scan QR Code"),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _navigateToQRCodeDisplayScreen,
                            child: const Text("Show Scanned QR Codes"),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => ProductListScreen()),
                              );
                            },
                            child: const Text("List of All Products"),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const UniqueNumberDisplayScreen(),
                                ),
                              );
                            },
                            child: const Text("Show Unique Numbers"),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => CartScreen(
                                          cartItems: _cartItems,
                                          cart: [],
                                        )),
                              );
                            },
                            child: const Text("Go to Cart"),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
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
}
