import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pos/screens/cart_screen.dart';
import 'package:flutter/services.dart'; // Import for Clipboard

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  ProductListScreenState createState() => ProductListScreenState();
}

class ProductListScreenState extends State<ProductListScreen> {
  final List<Map<String, dynamic>> _cart = []; // List to hold cart items

  // Fetch products from Firestore
  Stream<List<Map<String, dynamic>>> _fetchProducts() {
    return FirebaseFirestore.instance.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          'name': doc['name'],
          'price': doc['price'],
          'quantity': doc['quantity'],
          'uniqueNumber': doc.data().containsKey('uniqueNumber') ? doc['uniqueNumber'] : 'N/A',
        };
      }).toList();
    });
  }

  // Add a product to the cart
  void _addToCart(Map<String, dynamic> product) {
    setState(() {
      // Check if the product is already in the cart
      bool isProductInCart = _cart.any((item) => item['id'] == product['id']);
      if (isProductInCart) {
        // If product is already in the cart, just update the quantity
        for (var item in _cart) {
          if (item['id'] == product['id']) {
            item['quantity'] += 1;
          }
        }
      } else {
        // If product is not in the cart, add it
        _cart.add({
          'id': product['id'],
          'name': product['name'],
          'price': product['price'],
          'quantity': 1, // Default quantity
        });
      }
    });
  }

  // Edit a product's details
  Future<void> _editProduct(Map<String, dynamic> product) async {
    TextEditingController nameController =
        TextEditingController(text: product['name']);
    TextEditingController priceController =
        TextEditingController(text: product['price'].toString());
    TextEditingController quantityController =
        TextEditingController(text: product['quantity'].toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Product"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Update Firestore with new values
                double price =
                    double.tryParse(priceController.text) ?? product['price'];
                int quantity = int.tryParse(quantityController.text) ??
                    product['quantity'];
                String name = nameController.text;

                await FirebaseFirestore.instance
                    .collection('products')
                    .doc(product['id'])
                    .update({
                  'name': name,
                  'price': price,
                  'quantity': quantity,
                });

                setState(() {
                  product['name'] = name;
                  product['price'] = price;
                  product['quantity'] = quantity;
                });

                Navigator.of(context.mounted as BuildContext).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              // Navigate to CartScreen when shopping cart icon is tapped
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => CartScreen(
                          cartItems: _cart,
                          cart: [],
                        )),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _fetchProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No products available'));
          }

          final products = snapshot.data!;

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                title: Text(product['name']),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Price: \$${product['price']}'),
                    SelectableText('Unique Code: ${product['uniqueNumber']}'), // Make it selectable
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _editProduct(product),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: () => _addToCart(product),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: product['uniqueNumber']));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Copied: ${product['uniqueNumber']}")),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
