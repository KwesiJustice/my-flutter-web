import 'dart:io';
import 'package:flutter/material.dart';

class QRCodeDisplayScreen extends StatelessWidget {
  final List<String> scannedQRCodes;

  const QRCodeDisplayScreen({super.key, required this.scannedQRCodes});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text("Saved QR Codes")),
        body: ListView.builder(
          itemCount: scannedQRCodes.length,
          itemBuilder: (context, index) {
            return Column(
              children: [
                Image.file(File(scannedQRCodes[index])), // Display the image
                const SizedBox(height: 10),
              ],
            );
          },
        ),
      ),
    );
  }
}