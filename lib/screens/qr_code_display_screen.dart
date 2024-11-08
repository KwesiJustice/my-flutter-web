import 'package:flutter/material.dart';

class QRCodeDisplayScreen extends StatelessWidget {
  final List<String> scannedQRCodes;

  const QRCodeDisplayScreen({super.key, required this.scannedQRCodes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scanned QR Codes"),
      ),
      body: ListView.builder(
        itemCount: scannedQRCodes.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(scannedQRCodes[index]),
          );
        },
      ),
    );
  }
}