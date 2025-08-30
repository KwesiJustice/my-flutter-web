// 🚀 Inventory Screen — 2025 Hybrid Rewrite
// Vibes: Material 3 + custom design polish
// Features: Product Grid, Add/Edit/Delete, Realtime Firestore, Prefix Search

import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:pos/theme/theme_provider.dart';
import 'package:provider/provider.dart';

class RegisterProductTempScreen extends StatefulWidget {
  const RegisterProductTempScreen({super.key});

  @override
  State<RegisterProductTempScreen> createState() =>
      _RegisterProductTempScreenState();
}

class _RegisterProductTempScreenState
    extends State<RegisterProductTempScreen> {
  // filter + sort
  String _filter = 'all';
  String _sort = 'newest';

  // add/edit form state
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _qtyController = TextEditingController();
  XFile? _pickedImage;
  bool _isSubmitting = false;
  String? _editingProductId;
  String? _editingImageUrl;

  final _picker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  bool _isAdmin(BuildContext context) =>
      Provider.of<UserProvider>(context, listen: false).roles.contains('admin');

  void _showSnack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? Colors.red : null,
      ),
    );
  }

  Future<void> _pickImage() async {
    final picked =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) setState(() => _pickedImage = picked);
  }

  Future<String?> _uploadImage(String docId) async {
    if (_pickedImage == null) return _editingImageUrl;
    final storageRef =
        FirebaseStorage.instance.ref().child('product_images/$docId');

    // delete old image if exists
    if (_editingImageUrl != null && _editingImageUrl!.isNotEmpty) {
      try {
        await FirebaseStorage.instance.refFromURL(_editingImageUrl!).delete();
      } catch (_) {}
    }

    if (kIsWeb) {
      final bytes = await _pickedImage!.readAsBytes();
      final snapshot =
          await storageRef.putData(Uint8List.fromList(bytes)).whenComplete(() {});
      return await snapshot.ref.getDownloadURL();
    } else {
      final snapshot =
          await storageRef.putFile(File(_pickedImage!.path)).whenComplete(() {});
      return await snapshot.ref.getDownloadURL();
    }
  }

  Future<void> _showProductSheet({Map<String, dynamic>? product}) async {
    // reset / prefill form
    _editingProductId = product?['id'];
    _editingImageUrl = product?['imageUrl'];
    _nameController.text = product?['name'] ?? '';
    _priceController.text = product?['price']?.toString() ?? '';
    _qtyController.text = product?['quantity']?.toString() ?? '';
    _pickedImage = null;

    await showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding:
            MediaQuery.of(ctx).viewInsets.add(const EdgeInsets.all(16.0)),
        child: Form(
          key: _formKey,
          child: Wrap(
            runSpacing: 16,
            children: [
              Center(
                child: Text(
                  _editingProductId == null
                      ? 'Add New Product'
                      : 'Edit Product',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Product name'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter name' : null,
              ),
              TextFormField(
                controller: _priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Price'),
                validator: (v) =>
                    double.tryParse(v ?? '') == null ? 'Enter valid price' : null,
              ),
              TextFormField(
                controller: _qtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stock qty'),
                validator: (v) =>
                    int.tryParse(v ?? '') == null ? 'Enter valid qty' : null,
              ),
              Row(
                children: [
                  Expanded(
                    child: _pickedImage == null
                        ? OutlinedButton.icon(
                            onPressed: _pickImage,
                            icon: const Icon(Icons.image),
                            label: const Text('Pick image'),
                          )
                        : InkWell(
                            onTap: _pickImage,
                            child: SizedBox(
                              height: 100,
                              child: kIsWeb
                                  ? Image.network(_pickedImage!.path)
                                  : Image.file(File(_pickedImage!.path)),
                            ),
                          ),
                  ),
                  const SizedBox(width: 16),
                  FilledButton(
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            if (!_formKey.currentState!.validate()) return;
                            await _saveProduct();
                            if (mounted) Navigator.pop(context);
                          },
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Save'),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProduct() async {
    setState(() => _isSubmitting = true);
    try {
      if (_editingProductId == null) {
        // new
        final doc = await FirebaseFirestore.instance
            .collection('products')
            .add({
          'name': _nameController.text.trim(),
          'price': double.parse(_priceController.text.trim()),
          'quantity': int.parse(_qtyController.text.trim()),
          'createdAt': FieldValue.serverTimestamp(),
        });
        final url = await _uploadImage(doc.id);
        if (url != null) await doc.update({'imageUrl': url});
      } else {
        // update
        final docRef = FirebaseFirestore.instance
            .collection('products')
            .doc(_editingProductId);
        final url = await _uploadImage(_editingProductId!);
        await docRef.update({
          'name': _nameController.text.trim(),
          'price': double.parse(_priceController.text.trim()),
          'quantity': int.parse(_qtyController.text.trim()),
          'imageUrl': url,
        });
      }
      _showSnack('Product saved');
    } catch (e) {
      _showSnack('Error: $e', error: true);
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteProduct(String id, String? url) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: const Text('Delete Product?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await FirebaseFirestore.instance.collection('products').doc(id).delete();
      if (url != null && url.isNotEmpty) {
        try {
          await FirebaseStorage.instance.refFromURL(url).delete();
        } catch (_) {}
      }
      _showSnack('Product deleted');
    }
  }

  List<Map<String, dynamic>> _applyFilterAndSort(
      Iterable<QueryDocumentSnapshot> docs) {
    final products = docs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      return {
        'id': d.id,
        'name': data['name'] ?? '',
        'price': (data['price'] as num?)?.toDouble() ?? 0.0,
        'quantity': (data['quantity'] as num?)?.toInt() ?? 0,
        'imageUrl': data['imageUrl'],
        'createdAt': data['createdAt'],
      };
    }).toList();

    // filter
    var filtered = products;
    if (_filter == 'in_stock') {
      filtered = products.where((p) => (p['quantity'] as int) > 0).toList();
    } else if (_filter == 'out_of_stock') {
      filtered = products.where((p) => (p['quantity'] as int) <= 0).toList();
    }

    // sort
    if (_sort == 'newest') {
      filtered.sort((a, b) {
        final aTime = (a['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
        final bTime = (b['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });
    } else if (_sort == 'price_asc') {
      filtered.sort((a, b) =>
          (a['price'] as double).compareTo(b['price'] as double));
    } else if (_sort == 'price_desc') {
      filtered.sort((a, b) =>
          (b['price'] as double).compareTo(a['price'] as double));
    } else if (_sort == 'name_asc') {
      filtered.sort((a, b) =>
          (a['name'] as String).compareTo(b['name'] as String));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0E0E1C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E0E1C),
        elevation: 0,
        title: const Text(
          'INVENTORY',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 2.5,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () => showSearch(
                context: context, delegate: _ProductSearchDelegate(_isAdmin)),
          ),
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: Colors.white,
            ),
            onPressed: themeProvider.toggleTheme,
          ),
        ],
      ),
      body: Column(
        children: [
          // filter + sort row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
            child: Row(
              children: [
                // Custom pill-style filter chips
                _InventoryFilterChip(
                  label: 'All',
                  selected: _filter == 'all',
                  onTap: () => setState(() => _filter = 'all'),
                  selectedColor: const Color(0xFF2563EB),
                  unselectedBorder: Colors.transparent,
                  selectedTextColor: Colors.white,
                  unselectedTextColor: Colors.white,
                ),
                const SizedBox(width: 8),
                _InventoryFilterChip(
                  label: 'In Stock',
                  selected: _filter == 'in_stock',
                  onTap: () => setState(() => _filter = 'in_stock'),
                  selectedColor: Colors.transparent,
                  unselectedBorder: Colors.white24,
                  selectedTextColor: Colors.white,
                  unselectedTextColor: Colors.white70,
                ),
                const SizedBox(width: 8),
                _InventoryFilterChip(
                  label: 'Out of Stock',
                  selected: _filter == 'out_of_stock',
                  onTap: () => setState(() => _filter = 'out_of_stock'),
                  selectedColor: Colors.transparent,
                  unselectedBorder: Colors.white24,
                  selectedTextColor: Colors.white,
                  unselectedTextColor: Colors.white70,
                ),
                const Spacer(),
                // Replace sort menu with filter icon button
                IconButton(
                  icon: const Icon(Icons.tune, color: Color(0xFF7C3AED), size: 28),
                  onPressed: () async {
                    // Show sort/filter bottom sheet
                    final v = await showModalBottomSheet<String>(
                      context: context,
                      backgroundColor: const Color(0xFF181834),
                      shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                      builder: (ctx) => Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sort by',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ...[
                              {'label': 'Newest', 'value': 'newest'},
                              {'label': 'Price Low → High', 'value': 'price_asc'},
                              {'label': 'Price High → Low', 'value': 'price_desc'},
                              {'label': 'Name A → Z', 'value': 'name_asc'},
                            ].map((item) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: _sort == item['value']
                                      ? const Icon(Icons.check, color: Color(0xFF06D6DF))
                                      : const SizedBox(width: 24),
                                  title: Text(
                                    item['label']!,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: _sort == item['value'] ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  onTap: () => Navigator.pop(ctx, item['value']),
                                )),
                          ],
                        ),
                      ),
                    );
                    if (v != null && v != _sort) setState(() => _sort = v);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('products').snapshots(),
              builder: (ctx, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = _applyFilterAndSort(snap.data!.docs);
                if (items.isEmpty) {
                  return const Center(
                    child: Text('No products yet', style: TextStyle(color: Colors.white54)),
                  );
                }
                // Add one extra for "Add New Product" card if admin
                final itemCount = _isAdmin(context) ? items.length + 1 : items.length;
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: itemCount,
                  itemBuilder: (ctx, i) {
                    if (_isAdmin(context) && i == itemCount - 1) {
                      // Add New Product dotted border card
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (ctx) => const RegisterProductTempScreen(),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white30,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.cyanAccent,
                                      width: 2,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(14),
                                  child: const Icon(Icons.add, color: Colors.cyanAccent, size: 36),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Add New Product',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    final p = items[i];
                    final inStock = (p['quantity'] as int) > 0;
                    return Card(
                      color: const Color(0xFF181834),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _showSnack('Tapped ${p['name']}'),
                        child: Stack(
                          children: [
                            // Product image with bottom gradient overlay
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: p['imageUrl'] != null
                                          ? Image.network(
                                              p['imageUrl'],
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(Icons.image, color: Colors.white38, size: 48),
                                            )
                                          : const Icon(Icons.image, color: Colors.white24, size: 48),
                                    ),
                                    // Black gradient at bottom
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      height: 90,
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black87,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Glowing stock dot in top-right
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: inStock ? Colors.greenAccent.withOpacity(0.7) : Colors.redAccent.withOpacity(0.6),
                                      blurRadius: 12,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: inStock ? Colors.green : Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                            // Admin menu (top-right, offset for dot)
                            if (_isAdmin(context))
                              Positioned(
                                top: 8,
                                right: 36,
                                child: PopupMenuButton<String>(
                                  color: const Color(0xFF23234A),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showProductSheet(product: p);
                                    } else if (value == 'delete') {
                                      _deleteProduct(p['id'], p['imageUrl']);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit')),
                                    PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete')),
                                  ],
                                  icon: const Icon(Icons.more_vert, color: Colors.white70),
                                ),
                              ),
                            // Product details in bottom-left overlay
                            Positioned(
                              left: 12,
                              bottom: 14,
                              right: 12,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    p['name'],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "\$${p['price']}",
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    "${p['quantity']} in stock",
                                    style: const TextStyle(
                                      color: Colors.white38,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _isAdmin(context)
          ? Container(
              margin: const EdgeInsets.only(bottom: 16, right: 8),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (ctx) => const RegisterProductTempScreen(),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyanAccent.withOpacity(0.7),
                        blurRadius: 24,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const CircleAvatar(
                    radius: 32,
                    backgroundColor: Color(0xFF06D6DF),
                    child: Icon(Icons.add, color: Colors.white, size: 32),
                  ),
                ),
              ),
            )
          : null,
      bottomNavigationBar: _InventoryNavBar(),
    );
  }
}

// 🔍 Firestore Search Delegate
class _ProductSearchDelegate extends SearchDelegate {
  _ProductSearchDelegate(this.isAdmin);
  final bool Function(BuildContext) isAdmin;

  @override
  List<Widget>? buildActions(BuildContext context) =>
      [IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear))];

  @override
  Widget? buildLeading(BuildContext context) =>
      IconButton(onPressed: () => close(context, ''), icon: const Icon(Icons.arrow_back));

  @override
  Widget buildResults(BuildContext context) {
    if (query.isEmpty) return const Center(child: Text('Type to search...'));
    final q = query.trim();
    final theme = Theme.of(context);
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('products')
          .where('name', isGreaterThanOrEqualTo: q)
          .where('name', isLessThan: '$q\uf8ff')
          .snapshots(),
      builder: (ctx, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snap.data!.docs;
        if (docs.isEmpty) return const Center(child: Text('No matches'));
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.8,
          ),
          itemCount: docs.length,
          itemBuilder: (ctx, i) {
            final d = docs[i];
            final data = d.data() as Map<String, dynamic>;
            final inStock = (data['quantity'] as int? ?? 0) > 0;
            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {},
                child: Column(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: data['imageUrl'] != null
                                ? Image.network(
                                    data['imageUrl'],
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.image),
                                  )
                                : const Icon(Icons.image, size: 48),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 6,
                                  backgroundColor: inStock
                                      ? Colors.green
                                      : Colors.red,
                                ),
                                if (isAdmin(context))
                                  PopupMenuButton<String>(
                                    onSelected: (val) {
                                      if (val == 'edit') {
                                        // Not wired for editing in search delegate
                                      } else if (val == 'delete') {
                                        FirebaseFirestore.instance
                                            .collection('products')
                                            .doc(d.id)
                                            .delete();
                                      }
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Edit')),
                                      PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Delete')),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['name'] ?? '',
                            style: theme.textTheme.bodyLarge!
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "\$${data['price']}",
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            "${data['quantity']} in stock",
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) => const SizedBox.shrink();
}
// Pill-style filter chip
class _InventoryFilterChip extends StatelessWidget {
  const _InventoryFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.selectedColor,
    required this.unselectedBorder,
    required this.selectedTextColor,
    required this.unselectedTextColor,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;
  final Color unselectedBorder;
  final Color selectedTextColor;
  final Color unselectedTextColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? selectedColor : Colors.transparent,
          border: Border.all(
            color: selected ? Colors.transparent : unselectedBorder,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(32),
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            color: selected ? selectedTextColor : unselectedTextColor,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            letterSpacing: 1.1,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}

// Bottom navigation bar
class _InventoryNavBar extends StatefulWidget {
  @override
  State<_InventoryNavBar> createState() => _InventoryNavBarState();
}

class _InventoryNavBarState extends State<_InventoryNavBar> {
  int _selected = 0;
  @override
  Widget build(BuildContext context) {
    const List<Map<String, Object>> navItems = [
      {'icon': Icons.inventory_2_rounded, 'label': 'Inventory'},
      {'icon': Icons.qr_code_scanner, 'label': 'Scan'},
      {'icon': Icons.shopping_cart, 'label': 'Cart'},
      {'icon': Icons.settings, 'label': 'Settings'},
    ];
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF181834),
        border: Border(top: BorderSide(color: Color(0xFF23234A))),
      ),
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(navItems.length, (i) {
          final selected = i == _selected;
          return GestureDetector(
            onTap: () {
              setState(() => _selected = i);
              // Navigation logic
              switch (i) {
                case 0:
                  Navigator.pushReplacementNamed(context, '/inventory');
                  break;
                case 1:
                  Navigator.pushReplacementNamed(context, '/scan');
                  break;
                case 2:
                  Navigator.pushReplacementNamed(context, '/cart');
                  break;
                case 3:
                  Navigator.pushReplacementNamed(context, '/settings');
                  break;
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: selected
                  ? BoxDecoration(
                      color: const Color(0xFF06D6DF).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF06D6DF).withOpacity(0.45),
                          blurRadius: 14,
                          spreadRadius: 1,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    navItems[i]['icon'] as IconData,
                    color: selected ? const Color(0xFF06D6DF) : Colors.white38,
                    size: 27,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    navItems[i]['label'] as String,
                    style: TextStyle(
                      color: selected ? const Color(0xFF06D6DF) : Colors.white38,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 12.5,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}