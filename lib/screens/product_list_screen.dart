import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/cart_model.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:pos/screens/cart_screen.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  ProductListScreenState createState() => ProductListScreenState();
}

class ProductListScreenState extends State<ProductListScreen> {
  // Debounce for search
  final Duration _debounceDuration = const Duration(milliseconds: 400);
  Timer? _debounce;
  // Removed local _cart, use CartProvider instead
  List<Map<String, dynamic>> _allProducts = [];
  String _search = '';
  bool _sortAsc = true;
  String _sortBy = 'name';
  bool _isLoading = true;
  String? _error;

  // For undo delete
  Map<String, dynamic>? _lastDeletedProduct;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _fetchProducts({String? search}) async {
    setState(() { _isLoading = true; _error = null; });
    try {
      Query query = FirebaseFirestore.instance.collection('products');
      if (search != null && search.isNotEmpty) {
        query = query
          .orderBy('name')
          .startAt([search])
          .endAt(['$search\uf8ff']);
      }
      final snapshot = await query.get();
      setState(() {
        _allProducts = snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>?;
          final priceRaw = data?['price'];
          final quantityRaw = data?['quantity'];
          double price = 0.0;
          int quantity = 0;
          if (priceRaw is int) {
            price = priceRaw.toDouble();
          } else if (priceRaw is double) {
            price = priceRaw;
          }
          if (quantityRaw is int) {
            quantity = quantityRaw;
          }
          return {
            'id': doc.id,
            'name': data?['name'] ?? '',
            'price': price,
            'quantity': quantity,
          };
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _isLoading = false; });
    }
  }

  // Add a product to the cart using CartProvider
  void _addToCart(Map<String, dynamic> product) {
    if ((product['quantity'] ?? 0) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product is out of stock!')),
      );
      return;
    }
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
    final nameController = TextEditingController(text: product['name']);
    final priceController = TextEditingController(text: product['price'].toString());
    final quantityController = TextEditingController(text: product['quantity'].toString());
    bool isLoading = false;
    String? errorMsg;
    bool disposed = false;
    await showDialog(
      context: context,
      barrierDismissible: !isLoading,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit Product'),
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
                  if (isLoading) const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: CircularProgressIndicator(),
                  ),
                  if (errorMsg != null) Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(errorMsg!, style: const TextStyle(color: Colors.red)),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () {
                    disposed = true;
                    nameController.dispose();
                    priceController.dispose();
                    quantityController.dispose();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isLoading ? null : () async {
                    final name = nameController.text.trim();
                    final price = double.tryParse(priceController.text);
                    final quantity = int.tryParse(quantityController.text);
                    if (name.isEmpty) {
                      setState(() { errorMsg = 'Name cannot be empty.'; });
                      return;
                    }
                    if (price == null || price < 0) {
                      setState(() { errorMsg = 'Price must be a positive number.'; });
                      return;
                    }
                    if (quantity == null || quantity < 0) {
                      setState(() { errorMsg = 'Quantity must be a non-negative integer.'; });
                      return;
                    }
                    setState(() { isLoading = true; errorMsg = null; });
                    try {
                      await FirebaseFirestore.instance
                          .collection('products')
                          .doc(product['id'])
                          .update({
                        'name': name,
                        'price': price,
                        'quantity': quantity,
                      });
                      disposed = true;
                      nameController.dispose();
                      priceController.dispose();
                      quantityController.dispose();
                      Navigator.of(context).pop();
                      await _fetchProducts();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Product updated successfully!')),
                      );
                    } catch (e) {
                      setState(() { errorMsg = 'Failed to update: $e'; isLoading = false; });
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    if (!disposed) {
      nameController.dispose();
      priceController.dispose();
      quantityController.dispose();
    }
  }

  // Delete a product
  Future<void> _deleteProduct(Map<String, dynamic> product) async {
    bool isLoading = false;
    String? errorMsg;
    await showDialog<bool>(
      context: context,
      barrierDismissible: !isLoading,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Delete Product'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Are you sure you want to delete ${product['name']}?'),
              if (isLoading) const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: CircularProgressIndicator(),
              ),
              if (errorMsg != null) Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(errorMsg!, style: const TextStyle(color: Colors.red)),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: isLoading ? null : () => Navigator.pop(context, false),
                child: const Text('Cancel')),
            ElevatedButton(
                onPressed: isLoading ? null : () async {
                  setState(() { isLoading = true; errorMsg = null; });
                  try {
                    // Save for undo
                    _lastDeletedProduct = Map<String, dynamic>.from(product);
                    await FirebaseFirestore.instance.collection('products').doc(product['id']).delete();
                    Navigator.of(context).pop(true);
                    await _fetchProducts();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Deleted ${product['name']}'),
                          action: SnackBarAction(
                            label: 'Undo',
                            onPressed: () async {
                              final p = _lastDeletedProduct;
                              if (p != null) {
                                await FirebaseFirestore.instance.collection('products').doc(p['id']).set({
                                  'name': p['name'],
                                  'price': p['price'],
                                  'quantity': p['quantity'],
                                });
                                await _fetchProducts();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Product restored!')),
                                );
                              }
                            },
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    setState(() { errorMsg = 'Failed to delete: $e'; isLoading = false; });
                  }
                },
                child: const Text('Delete')),
          ],
        ),
      ),
    );
  }

  // Export products as CSV
  Future<void> _exportProducts(List<Map<String, dynamic>> products) async {
    final rows = [
      ['Name', 'Price', 'Quantity'],
      ...products.map((p) => [p['name'], p['price'], p['quantity']])
    ];
    final csv = rows.map((row) => row.join(',')).join('\n');
    try {
      await Share.share(
        csv,
        subject: 'Product List',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product list exported!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to export: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final isAdmin = userProvider.isAdmin;
    // Removed unused variables isCashier and isCustomer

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
          Semantics(
            label: 'View cart',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.shopping_cart),
              tooltip: 'View cart',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const CartScreen()),
                );
              },
            ),
          ),
          Semantics(
            label: 'Export product list as CSV',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Export as CSV',
              onPressed: isAdmin ? () async {
                // Export filtered products, not all
                _exportProducts(products);
              } : null,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, color: Colors.red),
                      const SizedBox(height: 10),
                      const Text(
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
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 600;
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  decoration: InputDecoration(
                                    labelText: 'Search by name',
                                    prefixIcon: const Icon(Icons.search),
                                    border: const OutlineInputBorder(),
                                    suffixIcon: _search.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(Icons.clear),
                                            tooltip: 'Clear search',
                                            onPressed: () {
                                              setState(() => _search = '');
                                              _fetchProducts(search: '');
                                            },
                                          )
                                        : null,
                                  ),
                                  onChanged: (v) {
                                    setState(() => _search = v);
                                    _debounce?.cancel();
                                    _debounce = Timer(_debounceDuration, () {
                                      _fetchProducts(search: v);
                                    });
                                  },
                                ),
                              ),
                            ],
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
                          child: products.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.inbox, size: 48, color: Colors.grey),
                                      const SizedBox(height: 12),
                                      Text(
                                        _search.isNotEmpty
                                            ? 'No products match your search.'
                                            : 'No products available.',
                                        style: const TextStyle(color: Colors.grey, fontSize: 16),
                                      ),
                                    ],
                                  ),
                                )
                              : (isWide
                                  ? GridView.builder(
                                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        childAspectRatio: 3.5,
                                        crossAxisSpacing: 8,
                                        mainAxisSpacing: 8,
                                      ),
                                      itemCount: products.length,
                                      itemBuilder: (context, index) {
                                        final product = products[index];
                                        final outOfStock = (product['quantity'] ?? 0) <= 0;
                                        return Semantics(
                                          label: 'Product: ${product['name']}, Price: ${product['price']}',
                                          child: Card(
                                            child: ListTile(
                                              title: Text(product['name']),
                                              subtitle: Text('Price: ${NumberFormat.simpleCurrency().format(product['price'])}'),
                                              trailing: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (isAdmin)
                                                    Semantics(
                                                      label: 'Edit product',
                                                      button: true,
                                                      child: IconButton(
                                                        icon: const Icon(Icons.edit),
                                                        tooltip: 'Edit product',
                                                        onPressed: () => _editProduct(product),
                                                      ),
                                                    ),
                                                  Semantics(
                                                    label: outOfStock ? 'Out of stock' : 'Add to cart',
                                                    button: true,
                                                    child: IconButton(
                                                      icon: const Icon(Icons.add_shopping_cart),
                                                      tooltip: outOfStock ? 'Out of stock' : 'Add to cart',
                                                      onPressed: outOfStock ? null : () => _addToCart(product),
                                                    ),
                                                  ),
                                                  if (isAdmin)
                                                    Semantics(
                                                      label: 'Delete product',
                                                      button: true,
                                                      child: IconButton(
                                                        icon: const Icon(Icons.delete),
                                                        tooltip: 'Delete product',
                                                        onPressed: () => _deleteProduct(product),
                                                      ),
                                                    ),
                                                  Semantics(
                                                    label: 'Copy product ID',
                                                    button: true,
                                                    child: IconButton(
                                                      icon: const Icon(Icons.copy),
                                                      tooltip: 'Copy ID',
                                                      onPressed: () {
                                                        Clipboard.setData(ClipboardData(text: product['id']));
                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                          const SnackBar(content: Text('Product ID copied to clipboard')),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                  : ListView.builder(
                                      itemCount: products.length,
                                      itemBuilder: (context, index) {
                                        final product = products[index];
                                        final outOfStock = (product['quantity'] ?? 0) <= 0;
                                        return Semantics(
                                          label: 'Product: ${product['name']}, Price: ${product['price']}',
                                          child: ListTile(
                                            title: Text(product['name']),
                                            subtitle: Text('Price: ${NumberFormat.simpleCurrency().format(product['price'])}'),
                                            trailing: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (isAdmin)
                                                  Semantics(
                                                    label: 'Edit product',
                                                    button: true,
                                                    child: IconButton(
                                                      icon: const Icon(Icons.edit),
                                                      tooltip: 'Edit product',
                                                      onPressed: () => _editProduct(product),
                                                    ),
                                                  ),
                                                Semantics(
                                                  label: outOfStock ? 'Out of stock' : 'Add to cart',
                                                  button: true,
                                                  child: IconButton(
                                                    icon: const Icon(Icons.add_shopping_cart),
                                                    tooltip: outOfStock ? 'Out of stock' : 'Add to cart',
                                                    onPressed: outOfStock ? null : () => _addToCart(product),
                                                  ),
                                                ),
                                                if (isAdmin)
                                                  Semantics(
                                                    label: 'Delete product',
                                                    button: true,
                                                    child: IconButton(
                                                      icon: const Icon(Icons.delete),
                                                      tooltip: 'Delete product',
                                                      onPressed: () => _deleteProduct(product),
                                                    ),
                                                  ),
                                                Semantics(
                                                  label: 'Copy product ID',
                                                  button: true,
                                                  child: IconButton(
                                                    icon: const Icon(Icons.copy),
                                                    tooltip: 'Copy ID',
                                                    onPressed: () {
                                                      Clipboard.setData(ClipboardData(text: product['id']));
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        const SnackBar(content: Text('Product ID copied to clipboard')),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                )
                        ),
                      ],
                    );
                  },
                ),
    );
  }
}
