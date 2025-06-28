import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pos/screens/cart_screen.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  ProductListScreenState createState() => ProductListScreenState();
}

class ProductListScreenState extends State<ProductListScreen> {
  final List<Map<String, dynamic>> _cart = []; // List to hold cart items
  String _search = '';
  bool _sortAsc = true;
  String _sortBy = 'name';

  // Fetch products from Firestore
  Future<List<Map<String, dynamic>>> _fetchProducts() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('products').get();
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
              Expanded(
                child: TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Price'),
                  keyboardType: TextInputType.number,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: quantityController,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                  keyboardType: TextInputType.number,
                ),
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

  // Delete a product
  Future<void> _deleteProduct(Map<String, dynamic> product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete ${product['name']}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseFirestore.instance.collection('products').doc(product['id']).delete();
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted ${product['name']}')),
      );
    }
  }

  // Export products as CSV
  Future<void> _exportProducts(List<Map<String, dynamic>> products) async {
    final rows = [
      ['Name', 'Price', 'Quantity'],
      ...products.map((p) => [p['name'], p['price'], p['quantity']])
    ];
    final csv = rows.map((row) => row.join(',')).join('\n');
    await Share.share(csv, subject: 'Product List');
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
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Export as CSV',
            onPressed: () async {
              final products = await _fetchProducts();
              _exportProducts(products);
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchProducts(),
        builder: (context, snapshot) {
          // Show a loading indicator while fetching products
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Show error message if the fetch fails
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red),
                  const SizedBox(height: 10),
                  Text(
                    'Failed to load products. Please try again.',
                    style: TextStyle(color: Colors.red),
                  ),
                ],
              ),
            );
          }

          // Show message if no data is found
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No products available'));
          }

          // Proceed with displaying products if data is available
          var products = snapshot.data!;
          // Filter
          products = products.where((p) => p['name'].toLowerCase().contains(_search.toLowerCase())).toList();
          // Sort
          products.sort((a, b) {
            if (_sortBy == 'price') {
              return _sortAsc ? (a['price'] as num).compareTo(b['price'] as num) : (b['price'] as num).compareTo(a['price'] as num);
            } else {
              return _sortAsc ? a['name'].compareTo(b['name']) : b['name'].compareTo(a['name']);
            }
          });

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search by name',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    icon: Icon(_sortBy == 'name' ? (_sortAsc ? Icons.arrow_upward : Icons.arrow_downward) : Icons.sort_by_alpha),
                    label: const Text('Sort by Name'),
                    onPressed: () => setState(() {
                      if (_sortBy == 'name') _sortAsc = !_sortAsc;
                      _sortBy = 'name';
                    }),
                  ),
                  TextButton.icon(
                    icon: Icon(_sortBy == 'price' ? (_sortAsc ? Icons.arrow_upward : Icons.arrow_downward) : Icons.attach_money),
                    label: const Text('Sort by Price'),
                    onPressed: () => setState(() {
                      if (_sortBy == 'price') _sortAsc = !_sortAsc;
                      _sortBy = 'price';
                    }),
                  ),
                ],
              ),
              Expanded(
                child: ListView.builder(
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
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _deleteProduct(product),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy),
                            tooltip: 'Copy ID',
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: product['id']));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Product ID copied to clipboard')),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
