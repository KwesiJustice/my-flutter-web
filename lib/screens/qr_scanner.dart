import 'package:flutter/material.dart';

class QRScannerScreen extends StatelessWidget {
  const QRScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Scanner'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            // Handle scanned data
          },
          child: const Text('Start QR scan'),
        ),
      ),
    );
  }
}
