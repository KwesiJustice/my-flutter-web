import 'dart:io';

import 'package:flutter/material.dart';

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
                final imagePath = scannedQRCodes[index];
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Text("QR Code ${index + 1}"),
                      SizedBox(height: 10),
                      FutureBuilder<File>(
                        future: Future.delayed(Duration(seconds: 1), () => File(imagePath)),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return Center(child: Text('Error loading image'));
                          } else if (snapshot.hasData) {
                            return Image.file(
                              snapshot.data!,
                              width: 200, // Adjust size as needed
                              height: 200,
                            );
                          } else {
                            return Center(child: Text('No image available'));
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}