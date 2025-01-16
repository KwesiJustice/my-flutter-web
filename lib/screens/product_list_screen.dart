import 'package:barcode/barcode.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:pos/screens/cart_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ProductListScreenState createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final List<Map<String, dynamic>> _cart = []; // List to hold cart items

  // Generate a barcode and save it to Firestore with document ID mapping
  Future<void> _generateAndSaveBarcode(String productId) async {
    final Barcode barcode = Barcode.code128();
    final String barcodeData = productId; // Use product ID as barcode data

    // Generate barcode as SVG
    final String barcodeSvg = barcode.toSvg(
      barcodeData,
      width: 200,
      height: 80,
    );

    // Save barcode SVG as string in Firestore
    await FirebaseFirestore.instance
        .collection('products')
        .doc(productId)
        .update({'barcode': barcodeSvg});
  }

  // Fetch products from Firestore
  Future<List<Map<String, dynamic>>> _fetchProducts() async {
    final snapshot = await FirebaseFirestore.instance.collection('products').get();
        for (var doc in snapshot.docs) {
      final data = doc.data();
      // Check if product already has a barcode
      if (!data.containsKey('barcode') || data['barcode'] == null) {
        // Generate and save barcode if not present
        await _generateAndSaveBarcode(doc.id);
      }
    }
    return snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        'name': doc['name'],
        'price': doc['price'],
        'quantity': doc['quantity'],
        
      };
    }).toList();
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

  // Scan QR code and add the corresponding product to the cart
  Future<void> _scanQRCode() async {
    try {
      String qrCode = await FlutterBarcodeScanner.scanBarcode(
        '#ff6666', 'Cancel', true, ScanMode.QR);

      if (qrCode != '-1') {
        // Fetch product based on scanned QR code
        DocumentSnapshot productSnapshot = await FirebaseFirestore.instance
            .collection('products')
            .doc(qrCode)
            .get();

        if (productSnapshot.exists) {
          var productData = productSnapshot.data() as Map<String, dynamic>;
          _addToCart({
            'id': productSnapshot.id,
            'name': productData['name'],
            'price': productData['price'],
            'quantity': 1, // Start with quantity 1 if adding new product
          });
        } else {
          if (kDebugMode) {
            print("Product not found.");
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error scanning QR code: $e');
      }
    }
  }

  // Edit a product's details
  Future<void> _editProduct(Map<String, dynamic> product) async {
    TextEditingController nameController = TextEditingController(text: product['name']);
    TextEditingController priceController = TextEditingController(text: product['price'].toString());
    TextEditingController quantityController = TextEditingController(text: product['quantity'].toString());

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
                double price = double.tryParse(priceController.text) ?? product['price'];
                int quantity = int.tryParse(quantityController.text) ?? product['quantity'];
                String name = nameController.text;

                await FirebaseFirestore.instance.collection('products').doc(product['id']).update({
                  'name': name,
                  'price': price,
                  'quantity': quantity,
                });

                setState(() {
                  product['name'] = name;
                  product['price'] = price;
                  product['quantity'] = quantity;
                });
                 
                Navigator.of(context).pop();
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
                MaterialPageRoute(builder: (context) => CartScreen(cartItems: _cart, cart: [],)),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchProducts(),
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
                subtitle: Text('Price: \$${product['price']}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _editProduct(product), // Edit button
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: () => _addToCart(product), // Add to cart
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _scanQRCode,
        tooltip: 'Scan Product QR Code',
        child: Icon(Icons.qr_code_scanner),
      ),
    );
  }
}