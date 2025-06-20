import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QRCodeDisplayScreen extends StatelessWidget {
  final List<String> scannedQRCodes;

  const QRCodeDisplayScreen({super.key, required this.scannedQRCodes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scanned QR Codes")),
      body: scannedQRCodes.isEmpty
          ? Center(
              child: Text(
                'No QR Codes Scanned',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            )
          : ListView.builder(
              itemCount: scannedQRCodes.length,
              itemBuilder: (context, index) {
                final code = scannedQRCodes[index];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Text("QR Code ${index + 1}"),
                      SizedBox(height: 10),
                      QrImageView(
                        data: code,
                        version: QrVersions.auto,
                        size: 200.0,
                      ),
                      SizedBox(height: 10),
                      Text(code, style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                );
              },
            ),
    );
  }
}