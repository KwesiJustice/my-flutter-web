import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ProductRegistrationScreen extends StatefulWidget {
  const ProductRegistrationScreen({super.key});

  @override
  _ProductRegistrationScreenState createState() => _ProductRegistrationScreenState();
}

class _ProductRegistrationScreenState extends State<ProductRegistrationScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  String? _generatedQRCode;

  Future<void> _registerProduct() async {
    final name = _nameController.text;
    final price = double.parse(_priceController.text);

    // Add product to Firestore
    final productRef = await FirebaseFirestore.instance.collection('products').add({
      'name': name,
      'price': price,
    });

    setState(() {
      _generatedQRCode = productRef.id;  // QR code will display product ID
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register Product")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
            ElevatedButton(
              onPressed: _registerProduct,
              child: const Text("Register Product and Generate QR Code"),
            ),
          //  if (_generatedQRCode != null)
              // QrImage(
              //   data: _generatedQRCode!,
              //   version: QrVersions.auto,
              //   size: 200.0,
              // ),
          ],
        ),
      ),
    );
  }
}
