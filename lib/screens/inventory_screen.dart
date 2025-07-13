import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/models/inventory_model.dart';
import 'package:pos/provider/user_provider.dart';
import 'package:provider/provider.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  InventoryScreenState createState() => InventoryScreenState();
}

class InventoryScreenState extends State<InventoryScreen> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  int? _editingIndex;
  bool _isProcessing = false;
  String _searchQuery = '';

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _startEdit(int index, InventoryItem item) {
    setState(() {
      _editingIndex = index;
      _nameController.text = item.name;
      _quantityController.text = item.quantity.toString();
      _priceController.text = item.price.toString();
      _descriptionController.text = item.description ?? '';
    });
  }

  void _clearFields() {
    _nameController.clear();
    _quantityController.clear();
    _priceController.clear();
    _descriptionController.clear();
    setState(() { _editingIndex = null; });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final isAdmin = userProvider.isAdmin;
    final isCashier = userProvider.isCashier;
    if (!isAdmin && !isCashier) {
      return Scaffold(
        appBar: AppBar(title: const Text('Inventory Management')),
        body: const Center(child: Text('You do not have permission to access this page.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Management'),
      ),
      body: Consumer<Inventory>(
        builder: (context, inventory, child) {
          final filteredItems = _searchQuery.isEmpty
              ? inventory.items
              : inventory.items.where((item) => item.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
          return Card(
            margin: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                ),
                if (isAdmin) ...[
                  // Admins can add/edit/delete
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Enter Item Name',
                    ),
                  ),
                  TextField(
                    controller: _quantityController,
                    decoration: const InputDecoration(
                      labelText: 'Enter Quantity',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                  TextField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                      labelText: 'Enter Price',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                  ),
                  TextField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Enter Item Description',
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_isProcessing)
                    const CircularProgressIndicator(),
                  ElevatedButton(
                    onPressed: _isProcessing
                        ? null
                        : () async {
                            if (_nameController.text.trim().isNotEmpty &&
                                _quantityController.text.trim().isNotEmpty &&
                                _priceController.text.trim().isNotEmpty &&
                                _descriptionController.text.trim().isNotEmpty) {
                              setState(() { _isProcessing = true; });
                              try {
                                final int quantity = int.parse(_quantityController.text);
                                if (quantity <= 0) {
                                  throw Exception('Quantity must be greater than zero');
                                }
                                final double price = double.parse(_priceController.text);
                                if (price <= 0) {
                                  throw Exception('Price must be greater than zero');
                                }
                                if (_editingIndex == null) {
                                  if (inventory.items.any((element) => element.name == _nameController.text.trim())) {
                                    throw Exception('Item with the same name already exists');
                                  }
                                  final InventoryItem item = InventoryItem(
                                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                                    name: _nameController.text.trim(),
                                    quantity: quantity,
                                    price: price,
                                    description: _descriptionController.text.trim(),
                                  );
                                  inventory.addItem(item);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Item added successfully')),
                                  );
                                } else {
                                  final InventoryItem item = inventory.items[_editingIndex!];
                                  item.name = _nameController.text.trim();
                                  item.quantity = quantity;
                                  item.price = price;
                                  item.description = _descriptionController.text.trim();
                                  inventory.updateItem(item);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Item updated successfully')),
                                  );
                                }
                                _clearFields();
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e')),
                                );
                              } finally {
                                setState(() { _isProcessing = false; });
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please fill in all fields')),
                              );
                            }
                          },
                    child: Text(_editingIndex == null ? 'Add Item' : 'Save Changes'),
                  ),
                  const SizedBox(height: 20),
                ],
                Expanded(
                  child: ListView.separated(
                    itemCount: filteredItems.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final InventoryItem item = filteredItems[index];
                      return InventoryItemRow(
                        item: item,
                        onEdit: isAdmin
                            ? (() {
                                _startEdit(filteredItems.indexOf(item), item);
                              })
                            : null,
                        onDelete: isAdmin
                            ? (() {
                                final removedItem = item;
                                final removedIndex = inventory.items.indexOf(item);
                                inventory.removeItem(item);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Item deleted'),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      onPressed: () {
                                        inventory.items.insert(removedIndex, removedItem);
                                        inventory.updateItem(removedItem);
                                      },
                                    ),
                                  ),
                                );
                              })
                            : null,
                        onIncrement: isAdmin
                            ? (() {
                                item.incrementQuantity(1);
                                inventory.updateItem(item);
                              })
                            : null,
                        onDecrement: isAdmin
                            ? (() {
                                if (item.quantity > 1) {
                                  item.decrementQuantity(1);
                                  inventory.updateItem(item);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Quantity cannot be zero(0)')),
                                  );
                                }
                              })
                            : null,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class InventoryItemRow extends StatelessWidget {
  const InventoryItemRow({
    super.key,
    required this.item,
    this.onEdit,
    this.onDelete,
    this.onIncrement,
    this.onDecrement,
  });
  final InventoryItem item;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        item.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        'Quantity: ${item.quantity}, Price: ${item.price}${item.description != null && item.description!.isNotEmpty ? '\n${item.description}' : ''}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: SizedBox(
        width: 120,
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: onEdit,
              tooltip: 'Edit',
              color: onEdit != null ? null : Colors.grey,
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: onIncrement,
              tooltip: 'Increase Quantity',
              color: onIncrement != null ? null : Colors.grey,
            ),
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: onDecrement,
              tooltip: 'Decrease Quantity',
              color: onDecrement != null ? null : Colors.grey,
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: onDelete,
              tooltip: 'Delete',
              color: onDelete != null ? null : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

class DecimalTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;
    if (newText.contains(',')) {
      newText = newText.replaceAll(',', '.');
    }
    return TextEditingValue(
      text: newText,
      selection: newValue.selection,
    );
  }
}
