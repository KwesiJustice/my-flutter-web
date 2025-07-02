import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProductScreen extends StatefulWidget {
  final String productId;

  const EditProductScreen({super.key, required this.productId});

  @override
  EditProductScreenState createState() => EditProductScreenState();
}

class EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProductData();
  }

  Future<void> _loadProductData() async {
    setState(() => _isLoading = true);
    try {
      final doc = await FirebaseFirestore.instance
          .collection('products')
          .doc(widget.productId)
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        _priceController.text = data['price'].toString();
        _quantityController.text = data['quantity'].toString();
      }
    } catch (e) {
      _showMessage("Failed to load product: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Update product in Firestore
  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) return;
    final price = double.parse(_priceController.text);
    final quantity = int.parse(_quantityController.text);
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(widget.productId)
          .update({
        'price': price,
        'quantity': quantity,
      });
      if (!mounted) return;
      _showMessage("Product updated successfully", success: true);
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _showMessage("Failed to update product: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Show Snackbar messages
  void _showMessage(String message, {bool success = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Product")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: "New Price"),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Enter price';
                        final v = double.tryParse(value);
                        if (v == null || v <= 0) return 'Enter a valid price';
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(labelText: "New Quantity"),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Enter quantity';
                        final v = int.tryParse(value);
                        if (v == null || v <= 0) return 'Enter a valid quantity';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _isLoading ? null : () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Confirm Update'),
                            content: const Text('Are you sure you want to update this product?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Update'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) _updateProduct();
                      },
                      child: const Text("Update Product"),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}