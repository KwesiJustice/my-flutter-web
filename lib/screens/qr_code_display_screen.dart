import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class QRCodeDisplayScreen extends StatelessWidget {
  const QRCodeDisplayScreen({super.key, required List scannedQRCodes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Saved QR Codes")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          var products = snapshot.data!.docs;

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              var product = products[index];
              return ListTile(
                title: Text(product['name']),
                subtitle: Text("Unique Code: ${product['uniqueCode']}"),
                trailing: Image.network(product['qrCodeUrl']), // Display QR Code
              );
            },
          );
        },
      ),
    );
  }
}