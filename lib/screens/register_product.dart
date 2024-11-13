import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pos/screens/cart_screen.dart';
import 'package:pos/screens/product_list_screen.dart';
import 'package:pos/screens/qr_code_display_screen.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:path_provider/path_provider.dart';

class ProductRegistrationScreen extends StatefulWidget {
  const ProductRegistrationScreen({super.key});

  @override
  _ProductRegistrationScreenState createState() => _ProductRegistrationScreenState();
}

class _ProductRegistrationScreenState extends State<ProductRegistrationScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final ScreenshotController screenshotController = ScreenshotController();
  String? _generatedQRCode;
  List<String> _scannedQRCodes = [];

  // Utility method to build text fields
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(labelText: labelText),
      keyboardType: keyboardType,
    );
  }

  // Method to register product and generate QR code
  Future<void> _registerProduct() async {
    final name = _nameController.text;
    final priceText = _priceController.text;
    final description = _descriptionController.text;
    final quantityText = _quantityController.text;

    if (name.isEmpty || priceText.isEmpty || description.isEmpty || quantityText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    try {
      final price = double.parse(priceText);
      final quantity = int.parse(quantityText);

      final productRef = await FirebaseFirestore.instance.collection('products').add({
        'name': name,
        'price': price,
        'description': description,
        'quantity': quantity,
        'createdAt': FieldValue.serverTimestamp(),
      });

      setState(() {
        _generatedQRCode = productRef.id;
        _nameController.clear();
        _priceController.clear();
        _descriptionController.clear();
        _quantityController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Product registered successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid price or quantity format")),
      );
    }
  }

  // Method to scan QR code
  Future<void> _scanQRCode() async {
    try {
      String scannedCode = await FlutterBarcodeScanner.scanBarcode(
        '#ff6666', // Custom color for the scanner overlay
        'Cancel', // Button text for cancelling scan
        true, // Show flash icon
        ScanMode.QR,
      );

      if (scannedCode != '-1') {
        setState(() {
          _scannedQRCodes.add(scannedCode);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to scan QR Code: $e")),
      );
    }
  }

  // Method to capture screenshot of QR code
 List<String> _savedQRCodePaths = [];

Future<void> _captureQRCodeScreenshot() async {
  if (_generatedQRCode != null) {
    final directory = await getApplicationDocumentsDirectory();
    final imagePath = '${directory.path}/${_generatedQRCode!}.png';
    await screenshotController.captureAndSave(
      directory.path,
      fileName: '${_generatedQRCode!}.png',
    );
    setState(() {
      _savedQRCodePaths.add(imagePath);  // Store the path of the saved QR code image
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("QR Code saved at $imagePath")),
    );
  }
}

  void _navigateToQRCodeDisplayScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRCodeDisplayScreen(scannedQRCodes: _savedQRCodePaths),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register Product")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildTextField(controller: _nameController, labelText: "Product Name"),
            _buildTextField(
              controller: _priceController,
              labelText: "Price",
              keyboardType: TextInputType.number,
            ),
            _buildTextField(controller: _descriptionController, labelText: "Description"),
            _buildTextField(
              controller: _quantityController,
              labelText: "Quantity",
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _registerProduct,
              child: const Text("Register Product and Generate QR Code"),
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
              child: const Text("Scan"),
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
      MaterialPageRoute(builder: (context) => ProductListScreen()),
    );
  },
  child: const Text("List of All Products"),
),
  const SizedBox(height: 20),
            // Button to navigate to CartScreen
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CartScreen(cartItems: [], cart: [],)),
                );
              },
              child: const Text("Go to Cart"),
            ),
          ],
        ),
      ),
    );
  }
}