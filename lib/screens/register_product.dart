import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pos/screens/qr_code_display_screen.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';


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
  List<String> _scannedQRCodes = []; // Store multiple scanned QR codes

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
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid price or quantity format")),
      );
    }
  }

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
          _scannedQRCodes.add(scannedCode); // Add each scanned code to the list
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to scan QR Code: $e")),
      );
    }
  }

  void _navigateToQRCodeDisplayScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRCodeDisplayScreen(scannedQRCodes: _scannedQRCodes),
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
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            TextField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: "Quantity"),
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
          ],
        ),
      ),
    );
  }
}