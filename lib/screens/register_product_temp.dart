import 'dart:math';
import 'dart:io' show File;
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pos/screens/cart_screen.dart';
import 'package:pos/screens/product_list_screen.dart';
import 'package:pos/screens/qr_code_display_screen.dart';
import 'package:pos/screens/qr_scanner.dart';
import 'package:pos/screens/unique_code_display_screen.dart';
import 'package:pos/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:printing/printing.dart';
import 'package:gallery_saver/gallery_saver.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
// Only import dart:html on web
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pos/widgets/confetti_widget.dart';
import 'package:pos/widgets/badge_widget.dart';
import 'package:pos/widgets/recent_activity_widget.dart';
import 'package:pos/widgets/streak_widget.dart';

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
  bool _showConfetti = false;
  final int _streakCount = 1; // Example: should be loaded from persistent storage
  int _productsRegistered = 0;
  List<Map<String, dynamic>> _recentProducts = [];

  // Utility method to build text fields
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    required InputDecoration decoration,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
      labelText: labelText,
      border: const OutlineInputBorder(),
      prefixIcon: Icon(icon),
      ),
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
    final name = _nameController.text.trim();
    final priceText = _priceController.text.trim();
    final description = _descriptionController.text.trim();
    final quantityText = _quantityController.text.trim();

    if (name.isEmpty || priceText.isEmpty || description.isEmpty || quantityText.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("All fields are required")),
        );
      }
      return;
    }

    double? price;
    int? quantity;

    try {
      price = double.parse(priceText);
      quantity = int.parse(quantityText);
      if (price <= 0 || quantity <= 0) {
        throw FormatException("Price and quantity must be greater than 0");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enter a valid price and quantity")),
        );
      }
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final uniqueNumber = _generateUniqueNumber();
      final productRef = await FirebaseFirestore.instance.collection('products').add({
        'name': name,
        'price': price,
        'description': description,
        'quantity': quantity,
        'uniqueNumber': uniqueNumber,
        'qrCode': 'qrCode',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await productRef.update({'qrCode': productRef.id});

      setState(() {
        _generatedQRCode = productRef.id;
        _nameController.clear();
        _priceController.clear();
        _descriptionController.clear();
        _quantityController.clear();
        _showConfetti = true;
        _productsRegistered++;
        _recentProducts.insert(0, {
          'id': productRef.id,
          'name': name,
        });
        if (_recentProducts.length > 3) _recentProducts = _recentProducts.sublist(0, 3);
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _showConfetti = false);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Product registered successfully!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to register product: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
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
    final scannedCode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const QRScannerScreen()),
    );

    if (scannedCode == null || scannedCode.isEmpty) {
      debugPrint('No QR code scanned or scan cancelled.');
      return;
    }
    debugPrint('Scanned QR code: $scannedCode');

    try {
      // Query by uniqueNumber instead of document ID
      final querySnapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('uniqueNumber', isEqualTo: scannedCode)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        debugPrint('No product found for uniqueNumber: $scannedCode');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Product not found!")),
          );
        }
        return;
      }

      final productData = querySnapshot.docs.first.data();
      final productId = querySnapshot.docs.first.id;
      final existingIndex =
          _cartItems.indexWhere((item) => item['id'] == productId);

      setState(() {
        if (!_scannedQRCodes.contains(productId)) {
          _scannedQRCodes.add(productId);
        }
        if (existingIndex != -1) {
          _cartItems[existingIndex]['quantity']++;
          debugPrint('Incremented quantity for product $productId in cart.');
        } else {
          _cartItems.add({
            'id': productId,
            'name': productData['name'],
            'price': productData['price'],
            'description': productData['description'],
            'quantity': 1,
          });
          debugPrint('Added product $productId to cart.');
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${productData['name']} added to cart!")),
        );
      }
    } catch (e, stack) {
      debugPrint('Error during QR scan add-to-cart: $e\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  // Method to capture screenshot of QR code
  Future<void> _captureQRCodeScreenshot() async {
    if (_generatedQRCode == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No QR Code generated to save.")),
        );
      }
      return;
    }
    try {
      if (kIsWeb) {
        // Web: capture and trigger download
        final imageBytes = await screenshotController.capture();
        if (imageBytes == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Failed to capture QR Code image.")),
            );
          }
          return;
        }
        final blob = html.Blob([imageBytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        // Fix anchor lint
        html.AnchorElement(href: url)
          ..setAttribute('download', '${_generatedQRCode!}.png')
          ..click();
        html.Url.revokeObjectUrl(url);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("QR Code downloaded.")),
          );
        }
        setState(() {
          _scannedQRCodes.add(_generatedQRCode!);
        });
        return;
      }
      // ...existing code for mobile/desktop...
      final directory = await getApplicationDocumentsDirectory();
      final imageFilePath = await screenshotController.captureAndSave(
        directory.path,
        fileName: '${_generatedQRCode!}.png',
      );
      if (imageFilePath == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to capture QR Code image.")),
          );
        }
        return;
      }
      // Try saving to gallery
      try {
        final saved = await GallerySaver.saveImage(imageFilePath);
        if (saved == true) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("QR Code saved to gallery and at $imageFilePath.")),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("QR Code saved at $imageFilePath but not in gallery.")),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Saved to app storage but failed to save to gallery: $e")),
          );
        }
      }
      setState(() {
        _scannedQRCodes.add(_generatedQRCode!);
      });
    } catch (e, stack) {
      debugPrint('Error saving QR: $e\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to save QR Code: $e")),
        );
      }
    }
  }

  Future<void> _printQRCode() async {
    if (_generatedQRCode != null) {
      final image = await screenshotController.capture();
      if (image != null) {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async {
          final doc = pw.Document();
          final imageWidget = pw.MemoryImage(image);
          doc.addPage(
            pw.Page(
              build: (pw.Context context) {
                return pw.Center(
                  child: pw.Image(imageWidget),
                );
              },
            ),
          );
          return doc.save();
        },
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Printing QR Code...")),
        );
      }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to capture QR Code for printing.")),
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
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Register Product"),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'logout') {
                await FirebaseAuth.instance.signOut();
                if (mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                }
              } else if (value == 'display') {
                _navigateToQRCodeDisplayScreen();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'display',
                child: Text('Show Scanned QR Codes'),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Text('Logout'),
              ),
            ],
          ),
          IconButton(
            icon: Icon(
                themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode),
            onPressed: () {
              themeProvider.toggleTheme();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Card(
            shape: RoundedRectangleBorder(
              side: BorderSide(color: Colors.grey.shade300, width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  spacing: 10,
                  children: [
                    if (user != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Welcome, ${user.email ?? 'User'}!',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ),
                    const SizedBox(height: 8),
                    StreakWidget(streakCount: _streakCount),
                    const SizedBox(height: 8),
                    if (_productsRegistered == 1)
                      BadgeWidget(label: 'First Product!', icon: Icons.emoji_events),
                    if (_productsRegistered == 10)
                      BadgeWidget(label: '10 Products Registered!', icon: Icons.star),
                    const SizedBox(height: 8),
                    RecentActivityWidget(recentItems: _recentProducts),
                    const SizedBox(height: 8),
                    _buildTextField(
                      decoration: const InputDecoration(border: OutlineInputBorder(),
                      enabledBorder: OutlineInputBorder(),
                      ),
                      controller: _nameController,
                      labelText: "Product Name",
                      keyboardType: TextInputType.text,
                      icon: Icons.app_registration_outlined,
                      ),
                  _buildTextField(
                    decoration: const InputDecoration(border: OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(),
                    ),
                    controller: _priceController,
                    labelText: "Price",
                    keyboardType: TextInputType.number, 
                    icon: Icons.attach_money,
                  ),
                  _buildTextField(
                      decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      enabledBorder: OutlineInputBorder(),
                      ),
                      controller: _descriptionController,
                      labelText: "Description",
                      icon: Icons.description,
                      keyboardType: TextInputType.text),
                  _buildTextField(
                    decoration: const InputDecoration(border: OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(),
                    ),
                    controller: _quantityController,
                    labelText: "Quantity",
                    keyboardType: TextInputType.number, 
                    icon: Icons.production_quantity_limits,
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
                    decoration: const InputDecoration(border: OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(),
                    ),
                    controller: _uniqueCodeController,
                    labelText: "Enter Unique Code to Add to Cart", 
                    icon: Icons.numbers_outlined,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _fetchProductByUniqueNumber,
                    child: const Text("Fetch and Add to Cart"),
                  ),
                  const SizedBox(height: 24.0),
                  if (_generatedQRCode != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          "QR Code for Product ID:",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Screenshot(
                          controller: screenshotController,
                          child: QrImageView(
                            data: _generatedQRCode!,
                            version: QrVersions.auto,
                            size: 200.0,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _captureQRCodeScreenshot,
                              icon: const Icon(Icons.save),
                              label: const Text("Save QR Code"),
                            ),
                            ElevatedButton.icon(
                              onPressed: _printQRCode,
                              icon: const Icon(Icons.print),
                              label: const Text("Print QR Code"),
                            ),
                            ElevatedButton.icon(
                              onPressed: () async {
                                final image = await screenshotController.capture();
                                if (image != null) {
                                  if (!kIsWeb) {
                                    final tempDir = await getTemporaryDirectory();
                                    final file = await File('${tempDir.path}/${_generatedQRCode!}.png').writeAsBytes(image);
                                    await Share.shareXFiles([XFile(file.path)], text: 'QR Code for product');
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Sharing is not supported on web. Please download instead.")),
                                    );
                                  }
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Failed to capture QR Code for sharing.")),
                                  );
                                }
                              },
                              icon: const Icon(Icons.share),
                              label: const Text("Share QR Code"),
                            ),
                          ],
                        ),
                      ],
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
                            cart: _cartItems, // Pass the actual cart items here
                          ),
                        ),
                      );
                    },
                    child: const Text("Go to Cart"),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
          // _showConfetti
          //   ? Positioned(
          //       left: 0,
          //       right: 0,
          //       top: 0,
          //       bottom: 0,
          //       child: IgnorePointer(
          //         child: SimpleConfetti(play: _showConfetti),
          //       ),
          //     )
          //   : SizedBox.shrink(),
       ) ], // closes Stack children
      ), // closes Stack
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _scanQRCode,
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Quick Scan'),
        tooltip: 'Scan a product QR code',
      ),
    ); // closes Scaffold
  }
}
