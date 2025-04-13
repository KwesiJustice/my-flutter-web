import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  QRScannerScreenState createState() => QRScannerScreenState();
}

final MobileScannerController controller = MobileScannerController(
  // Required options for the scanner
  detectionSpeed: DetectionSpeed.noDuplicates,
  facing: CameraFacing.back,
  torchEnabled: false,
  formats: [BarcodeFormat.qrCode],
  autoStart: true,
);

StreamSubscription<Object?>? subscription;

class QRScannerScreenState extends State<QRScannerScreen> {
  String _scannedCode = "No QR Code Scanned";
  bool _isScanning = false;
  String _scanMessage = "Scan a QR Code to continue";

  // Method to handle barcode detection
  void _onDetect(BarcodeCapture capture) async {
    final barcode = capture.barcodes.first;
    if (barcode.rawValue != null) {
      setState(() {
        _scannedCode = barcode.rawValue!;
        _scanMessage = "QR Code Detected";
        _isScanning = true;
      });

      // Stop the camera after detecting the first code
      await controller.stop();
      await Future.delayed(const Duration(milliseconds: 500));

      // Navigate back with the scanned QR code
      if (mounted && _scannedCode.isNotEmpty) {
        Navigator.of(context).pop(_scannedCode);
      }
    } else {
      setState(() {
        _scanMessage = "Failed to scan QR Code";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Scanner'),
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
          Text(
            _scannedCode,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          if (_isScanning)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20.0),
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}