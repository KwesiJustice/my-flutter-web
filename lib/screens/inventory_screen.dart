import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/models/inventory_model.dart';
import 'package:provider/provider.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  _InventoryScreenState createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Management'),
      ),
      body: Consumer<Inventory>(
        builder: (context, inventory, child) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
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
                ElevatedButton(
                  onPressed: () async {
                    if (_nameController.text.trim().isNotEmpty &&
                        _quantityController.text.trim().isNotEmpty &&
                        _priceController.text.trim().isNotEmpty) {
                      try {
                        int quantity = int.parse(_quantityController.text);
                        if (quantity <= 0) {
                          throw Exception('Quantity must be greater than zero');
                        }
                        double price = double.parse(_priceController.text);
                        if (price <= 0) {
                          throw Exception('Price must be greater than zero');
                        }
                        InventoryItem item = InventoryItem(
                          id: inventory.items.length + 1, // Ensure unique ID
                          name: _nameController.text.trim(),
                          quantity: quantity,
                          price: price,
                        );
                        if (inventory.items.any((element) => element.name == item.name)) {
                          throw Exception('Item with the same name already exists');
                        }
                        inventory.addItem(item);
                        _nameController.clear();
                        _quantityController.clear();
                        _priceController.clear();
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error: $e'),
                          ),
                        );
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill in all fields'),
                        ),
                      );
                    }
                  },
                  child: const Text('Add Item'),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: inventory.items.length,
                    itemBuilder: (context, index) {
                      InventoryItem item = inventory.items[index];
                      return ListTile(
                        title: Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          'Quantity: ${item.quantity}, Price: ${item.price}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: SizedBox(
                          width: 100, // Adjust the width as needed
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () async {
                                  item.incrementQuantity(1);
                                  inventory.updateItem(item);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: () async {
                                  if (item.quantity > 1) {
                                    item.decrementQuantity(1);
                                    inventory.updateItem(item);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Quantity cannot be zero(0)'),
                                      ),
                                    );
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () async {
                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        title: const Text('Delete Item'),
                                        content: Text('Are you sure you want to delete ${item.name}?'),
                                        actions: [
                                          TextButton(
                                            child: const Text('Cancel'),
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                            },
                                          ),
                                          TextButton(
                                            child: const Text('Delete'),
                                            onPressed: () async {
                                              if (inventory.items.contains(item)) {
                                                inventory.removeItem(item);
                                              }
                                              Navigator.of(context).pop();
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      )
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
