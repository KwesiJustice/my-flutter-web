import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:pos/models/cart_model.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool isScanning = false;
  bool isFlashOn = false;
  bool isFrontCamera = false;
  bool isLoading = true;
  String? errorMessage;
  final List<String> scanHistory = [];
  TextEditingController _idSearchController = TextEditingController();
  bool _isSearchingById = false;

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    setState(() => isLoading = false);
    controller.scannedDataStream.listen((scanData) async {
      if (!isScanning && scanData.code != null) {
        setState(() {
          isScanning = true;
          scanHistory.insert(0, scanData.code!);
        });
        HapticFeedback.mediumImpact();
        // Fetch product and add to global cart
        try {
          final querySnapshot = await FirebaseFirestore.instance
              .collection('products')
              .where('uniqueNumber', isEqualTo: scanData.code)
              .limit(1)
              .get();
          if (querySnapshot.docs.isNotEmpty) {
            final productData = querySnapshot.docs.first.data();
            final productId = querySnapshot.docs.first.id;
            final cartProvider = Provider.of<CartProvider>(context, listen: false);
            cartProvider.addProductToCart(CartModel(
              id: productId,
              name: productData['name'],
              price: (productData['price'] as num).toDouble(),
              quantity: 1,
            ));
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Product "${productData['name']}" added to cart from QR scan.')),
              );
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No product found for this QR code.')),
              );
            }
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error scanning QR: $e')),
            );
          }
        }
        await controller.pauseCamera();
        await Future.delayed(const Duration(milliseconds: 400));
        if (mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop(scanData.code);
        }
      }
    });
  }

  Future<void> _toggleFlash() async {
    if (controller != null) {
      await controller!.toggleFlash();
      final flashStatus = await controller!.getFlashStatus();
      setState(() => isFlashOn = flashStatus ?? false);
    }
  }

  Future<void> _flipCamera() async {
    if (controller != null) {
      await controller!.flipCamera();
      final cameraInfo = await controller!.getCameraInfo();
      setState(() => isFrontCamera = cameraInfo == CameraFacing.front);
    }
  }

  Future<void> _pauseCamera() async {
    await controller?.pauseCamera();
  }

  Future<void> _resumeCamera() async {
    await controller?.resumeCamera();
  }

  Future<void> _searchById() async {
    final id = _idSearchController.text.trim();
    if (id.isEmpty) return;
    setState(() { _isSearchingById = true; });
    try {
      final doc = await FirebaseFirestore.instance.collection('products').doc(id).get();
      if (doc.exists) {
        final productData = doc.data()!;
        final cartProvider = Provider.of<CartProvider>(context, listen: false);
        cartProvider.addProductToCart(CartModel(
          id: doc.id,
          name: productData['name'],
          price: (productData['price'] as num).toDouble(),
          quantity: 1,
        ));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added \'${productData['name']}\' to cart')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product not found for this ID')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error searching by ID: $e')),
      );
    } finally {
      setState(() { _isSearchingById = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Product QR Code")),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Semantics(
                  label: 'QR code scanner view',
                  child: QRView(
                    key: qrKey,
                    onQRViewCreated: _onQRViewCreated,
                    overlay: QrScannerOverlayShape(
                      borderColor: Theme.of(context).colorScheme.primary,
                      borderRadius: 10,
                      borderLength: 30,
                      borderWidth: 10,
                      cutOutSize: MediaQuery.of(context).size.width * 0.8,
                    ),
                    onPermissionSet: (ctrl, p) {
                      if (!p) {
                        setState(() {
                          errorMessage = 'Camera permission denied.';
                          isLoading = false;
                        });
                      }
                    },
                  ),
                ),
                if (isLoading)
                  const Center(child: CircularProgressIndicator()),
                if (errorMessage != null)
                  Center(
                    child: Container(
                      color: Colors.black87,
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        errorMessage!,
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Column(
                    children: [
                      Semantics(
                        label: isFlashOn ? 'Turn off flashlight' : 'Turn on flashlight',
                        button: true,
                        child: IconButton(
                          icon: Icon(isFlashOn ? Icons.flash_on : Icons.flash_off, color: Colors.white),
                          tooltip: isFlashOn ? 'Turn off flashlight' : 'Turn on flashlight',
                          onPressed: _toggleFlash,
                        ),
                      ),
                      Semantics(
                        label: 'Switch camera',
                        button: true,
                        child: IconButton(
                          icon: Icon(Icons.cameraswitch, color: Colors.white),
                          tooltip: 'Switch camera',
                          onPressed: _flipCamera,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 16,
                  left: 16,
                  child: Row(
                    children: [
                      Semantics(
                        label: 'Pause camera',
                        button: true,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.pause),
                          label: const Text('Pause'),
                          onPressed: _pauseCamera,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        label: 'Resume camera',
                        button: true,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Resume'),
                          onPressed: _resumeCamera,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _idSearchController,
                    decoration: const InputDecoration(
                      labelText: 'Search by Product ID',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _searchById(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isSearchingById ? null : _searchById,
                  child: _isSearchingById
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Search'),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: isScanning
                      ? const Text("QR Code scanned. Redirecting...", semanticsLabel: 'QR Code scanned. Redirecting...')
                      : const Text("Scan a product QR code", semanticsLabel: 'Scan a product QR code'),
                ),
                if (scanHistory.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Semantics(
                      label: 'Scan history',
                      child: SizedBox(
                        height: 60,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: scanHistory.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final code = scanHistory[index];
                            return Semantics(
                              label: 'Scanned code: $code',
                              child: Chip(
                                label: Text(code, style: const TextStyle(fontSize: 12)),
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () => setState(() => scanHistory.removeAt(index)),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
