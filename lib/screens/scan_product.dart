import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'dart:io' show Platform;

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  QRScannerScreenState createState() => QRScannerScreenState();
}

class QRScannerScreenState extends State<QRScannerScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  String scannedData = "";

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid || Platform.isIOS) {
      controller!.pauseCamera();
      controller!.resumeCamera();
    }
  }

  @override
  void initState() {
    super.initState();
    // Check if it's web and initialize the appropriate method
    if (kIsWeb) {
      // For Web QR scanning, using a JS-based library or web-compatible scanner
      _initializeWebScanner();
    }
  }

  @override
  void dispose() {
    if (controller != null) {
      controller?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan QR Code")),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: kIsWeb
                ? _buildWebScanner()
                : QRView(
                    key: qrKey,
                    onQRViewCreated: _onQRViewCreated,
                  ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: Text(
                scannedData.isEmpty ? "Scan a QR Code" : "Scanned: $scannedData",
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Handle QR scanning for the Web using a web-compatible approach
  Widget _buildWebScanner() {
    return WebQrScanner(
      onScan: (String data) {
        setState(() {
          scannedData = data;
        });
      },
    );
  }

  // Initialize the mobile QR scanner
  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      setState(() {
        scannedData = scanData.code!;
      });
    });
  }

  // Handle web scanner initialization (using a custom web scanner widget)
  void _initializeWebScanner() {
    // Custom logic for web-based QR code scanning
    // This could involve integrating JS-based QR scanning libraries
    // Example: Use JavaScript interop to initialize web QR scanner
  }
}

class WebQrScanner extends StatelessWidget {
  final Function(String) onScan;

  WebQrScanner({required this.onScan});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: () {
          // This button will trigger the web QR scanner (you'll need JS integration)
          onScan("Simulated scanned data from web!");
        },
        child: Text("Simulate QR Scan (Web)"),
      ),
    );
  }
}