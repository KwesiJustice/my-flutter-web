import 'dart:io';

import 'package:flutter/material.dart';

class QRCodeDisplayScreen extends StatelessWidget {
  final List<String> scannedQRCodes;

  const QRCodeDisplayScreen({super.key, required this.scannedQRCodes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scanned QR Codes")),
      body: ListView.builder(
        itemCount: scannedQRCodes.length,
        itemBuilder: (context, index) {
          final imagePath = scannedQRCodes[index];
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Text("QR Code ${index + 1}"),
                SizedBox(height: 10),
                Image.file(
                  File(imagePath),
                  width: 200, // Adjust size as needed
                  height: 200,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}