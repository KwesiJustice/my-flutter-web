import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:pos/models/inventory_model.dart';
import 'package:pos/models/cart_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// QRScannerScreen allows batch scanning of multiple QR codes in succession.
class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  QRScannerScreenState createState() => QRScannerScreenState();
}

class QRScannerScreenState extends State<QRScannerScreen> {
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
    formats: [BarcodeFormat.qrCode],
    autoStart: true,
  );

  final Set<String> _scannedCodes = {};
  String _scanMessage = "Scan QR Codes (Batch Mode)";

  /// Handles detection of QR codes and adds them to the batch list.
  void _onDetect(BarcodeCapture capture) async {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && !_scannedCodes.contains(value)) {
        setState(() {
          _scannedCodes.add(value);
          _scanMessage = "${_scannedCodes.length} QR Code(s) Scanned";
        });
        // Try to find the item in Firestore by uniqueCode and add to cart
        await _addToCartByUniqueCode(value);
      }
    }
  }

  /// Looks up an inventory item by uniqueCode and adds it to the cart if found.
  Future<void> _addToCartByUniqueCode(String uniqueCode) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final query = await FirebaseFirestore.instance
        .collection('inventory')
        .where('uniqueCode', isEqualTo: uniqueCode)
        .limit(1)
        .get();
    debugPrint('Scanned QR: $uniqueCode, Query found: ${query.docs.length}');
    if (query.docs.isNotEmpty) {
      final doc = query.docs.first;
      final data = doc.data();
      final item = InventoryItem(
        id: doc.id, // Use Firestore document ID
        name: data['name'],
        price: (data['price'] as num).toDouble(),
        quantity: 1, // Default to 1 for cart
        uniqueCode: data['uniqueCode'],
      );
      cartProvider.addProductToCart(CartModel(
        id: item.id, // Use Firestore document ID for cart
        name: item.name,
        price: item.price,
        quantity: 1,
      ));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added ${item.name} to cart.')),
      );
    } else {
      debugPrint('No inventory found for QR: $uniqueCode');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item not found in inventory.')),
      );
    }
  }

  /// Completes the batch scan and navigates to the cart screen.
  void _finishBatchScan() {
    Navigator.of(context).pushReplacementNamed('/cart');
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_scannedCodes.isNotEmpty) {
      // Automatically navigate to cart when at least one code is scanned
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _finishBatchScan();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Batch Scanner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            tooltip: 'Finish Batch Scan',
            onPressed: _scannedCodes.isNotEmpty ? _finishBatchScan : null,
          ),
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: 300,
            child: MobileScanner(
              controller: controller,
              onDetect: _onDetect,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _scanMessage,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              children: _scannedCodes
                  .map((code) => ListTile(
                        leading: const Icon(Icons.qr_code),
                        title: Text(code),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}