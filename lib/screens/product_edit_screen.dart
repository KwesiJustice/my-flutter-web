import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProductScreen extends StatefulWidget {
  final String productId;

  const EditProductScreen({super.key, required this.productId});

  @override
  EditProductScreenState createState() => EditProductScreenState();
}

class EditProductScreenState extends State<EditProductScreen> {
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();

  // Update product in Firestore
  Future<void> _updateProduct() async {
    final priceText = _priceController.text;
    final quantityText = _quantityController.text;

    // Validate inputs
    if (priceText.isEmpty || quantityText.isEmpty) {
      _showMessage("Price and quantity cannot be empty");
      return;
    }

    final price = double.tryParse(priceText);
    final quantity = int.tryParse(quantityText);

    if (price == null || quantity == null) {
      _showMessage("Please enter valid numbers for price and quantity");
      return;
    }

    // Show loading indicator
    _showLoadingDialog();

    try {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(widget.productId)
          .update({
        'price': price,
        'quantity': quantity,
      });

      // Success
      if (mounted) {Navigator.pop(context); }// Dismiss the loading dialog
      _showMessage("Product updated successfully", success: true);
    if (mounted) { Navigator.pop(context); }
     // Navigate back to the previous screen
    } catch (e) {
      // Error
      if (mounted) {Navigator.pop(context); }// Dismiss the loading dialog
      _showMessage("Failed to update product: $e");
    }
  }

  // Show Snackbar messages
  void _showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  // Show loading dialog
  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Product")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "New Price"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: "New Quantity"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _updateProduct,
              child: const Text("Update Product"),
            ),
          ],
        ),
      ),
    );
  }
}