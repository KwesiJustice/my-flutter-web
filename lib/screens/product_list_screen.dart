import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pos/screens/cart_screen.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:pos/models/cart_model.dart';
import 'package:pos/provider/user_provider.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  ProductListScreenState createState() => ProductListScreenState();
}

class ProductListScreenState extends State<ProductListScreen> {
  // Removed local _cart, use CartProvider instead
  List<Map<String, dynamic>> _allProducts = [];
  String _search = '';
  bool _sortAsc = true;
  String _sortBy = 'name';
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts({String? search}) async {
    setState(() { _isLoading = true; _error = null; });
    try {
      Query query = FirebaseFirestore.instance.collection('products');
      if (search != null && search.isNotEmpty) {
        query = query
          .orderBy('name')
          .startAt([search])
          .endAt(["$search\uf8ff"]);
      }
      final snapshot = await query.get();
      setState(() {
        _allProducts = snapshot.docs.map((doc) => {
          'id': doc.id,
          'name': doc['name'],
          'price': doc['price'],
          'quantity': doc['quantity'],
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  // Add a product to the cart using CartProvider
  void _addToCart(Map<String, dynamic> product) {
    Provider.of<CartProvider>(context, listen: false).addProductToCart(
      CartModel(
        id: product['id'],
        name: product['name'],
        price: (product['price'] as num).toDouble(),
        quantity: 1,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added \'${product['name']}\' to cart')),
    );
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
      if (!mounted) return;
      setState(() {});
      if (!mounted) return;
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

  bool _isAdmin(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    return userProvider.roles.contains('admin');
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _isAdmin(context);
    // Only filter _allProducts, do not reload from Firestore on every keystroke
    final products = _allProducts
        .where((p) => p['name'].toLowerCase().contains(_search.toLowerCase()))
        .toList();
    products.sort((a, b) {
      if (_sortBy == 'price') {
        return _sortAsc ? (a['price'] as num).compareTo(b['price'] as num) : (b['price'] as num).compareTo(a['price'] as num);
      } else {
        return _sortAsc ? a['name'].compareTo(b['name']) : b['name'].compareTo(a['name']);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const CartScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Export as CSV',
            onPressed: () async {
              _exportProducts(_allProducts);
            },
          ),
        ],
      ),
      body: isAdmin
          ? _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error, color: Colors.red),
                          const SizedBox(height: 10),
                          Text(
                            'Failed to load products. Please try again.',
                            style: TextStyle(color: Colors.red),
                          ),
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(_error!, style: const TextStyle(color: Colors.red)),
                            ),
                          ElevatedButton(
                            onPressed: _fetchProducts,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextField(
                            decoration: const InputDecoration(
                              labelText: 'Search by name',
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (v) {
                              setState(() => _search = v);
                              _fetchProducts(search: v);
                            },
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
                                      onPressed: () => _editProduct(product),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add_shopping_cart),
                                      onPressed: () => _addToCart(product),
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
                    )
          : const Center(child: Text('You do not have permission to access this page.')),
    );
  }
}
