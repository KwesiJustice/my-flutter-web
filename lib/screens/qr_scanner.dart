import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:pos/models/inventory_model.dart';
import 'package:pos/models/cart_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/services.dart';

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
  bool _isFlashOn = false;
  final bool _isLoading = false;
  String? _errorMessage;
  final TextEditingController _manualEntryController = TextEditingController();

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
        await _addToCartByUniqueCodeOrId(value);
      }
    }
  }

  /// Looks up an inventory item by uniqueCode or by document ID and adds it to the cart if found.
  Future<void> _addToCartByUniqueCodeOrId(String code) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    // Try by uniqueCode first
    var query = await FirebaseFirestore.instance
        .collection('inventory')
        .where('uniqueCode', isEqualTo: code)
        .limit(1)
        .get();
    if (query.docs.isEmpty) {
      // Try by document ID
    final doc = await FirebaseFirestore.instance.collection('inventory').doc(code).get();
    if (!mounted) return;
    if (doc.exists) {
      final data = doc.data()!;
      final item = InventoryItem(
        id: doc.id,
        name: data['name'],
        price: (data['price'] as num).toDouble(),
        quantity: 1,
        uniqueCode: data['uniqueCode'],
      );
      cartProvider.addProductToCart(CartModel(
        id: item.id,
        name: item.name,
        price: item.price,
        quantity: 1,
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added ${item.name} to cart.')),
      );
      return;
    }
    } else {
      final doc = query.docs.first;
      final data = doc.data();
      final item = InventoryItem(
        id: doc.id,
        name: data['name'],
        price: (data['price'] as num).toDouble(),
        quantity: 1,
        uniqueCode: data['uniqueCode'],
      );
      cartProvider.addProductToCart(CartModel(
        id: item.id,
        name: item.name,
        price: item.price,
        quantity: 1,
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added ${item.name} to cart.')),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Item not found in inventory.')),
    );
  }

  /// Completes the batch scan and navigates to the cart screen.
  void _finishBatchScan() {
    Navigator.of(context).pushReplacementNamed('/cart');
  }

  @override
  void dispose() {
    controller.dispose();
    _manualEntryController.dispose();
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    try {
      await controller.toggleTorch();
      setState(() => _isFlashOn = !_isFlashOn);
    } catch (e) {
      setState(() => _errorMessage = 'Unable to toggle flashlight.');
    }
  }

  Future<void> _flipCamera() async {
    try {
      await controller.switchCamera();
    } catch (e) {
      setState(() => _errorMessage = 'Unable to switch camera.');
    }
  }

  void _manualAdd() async {
    final value = _manualEntryController.text.trim();
    if (value.isNotEmpty && !_scannedCodes.contains(value)) {
      setState(() {
        _scannedCodes.add(value);
        _scanMessage = "${_scannedCodes.length} QR Code(s) Scanned";
      });
      await _addToCartByUniqueCodeOrId(value);
      _manualEntryController.clear();
    }
  }

  void _removeCode(String code) {
    setState(() {
      _scannedCodes.remove(code);
      _scanMessage = "${_scannedCodes.length} QR Code(s) Scanned";
    });
  }

  void _clearAll() {
    setState(() {
      _scannedCodes.clear();
      _scanMessage = "Scan QR Codes (Batch Mode)";
    });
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
            icon: Icon(_isFlashOn ? Icons.flash_on : Icons.flash_off),
            tooltip: _isFlashOn ? 'Turn off flashlight' : 'Turn on flashlight',
            onPressed: _toggleFlash,
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            tooltip: 'Switch camera',
            onPressed: _flipCamera,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear All',
            onPressed: _scannedCodes.isNotEmpty ? _clearAll : null,
          ),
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
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            ),
          SizedBox(
            height: 300,
            child: Stack(
              children: [
                MobileScanner(
                  controller: controller,
                  onDetect: _onDetect,
                ),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator()),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _scanMessage,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _manualEntryController,
                    decoration: const InputDecoration(
                      labelText: 'Enter code manually',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _manualAdd(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _manualAdd,
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              children: _scannedCodes
                  .map((code) => ListTile(
                        leading: const Icon(Icons.qr_code),
                        title: Text(code),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          tooltip: 'Remove',
                          onPressed: () => _removeCode(code),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}