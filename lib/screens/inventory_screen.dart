import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/models/inventory_model.dart';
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


  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Inventory Management'),
        ),
        body: Consumer<Inventory>(
          builder: (context, inventory, child) {
            return Card(
              margin: const EdgeInsets.all(8.0),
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
                  TextField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Enter Item Description',
                    ),
                  ),
                  const SizedBox(height: 80,),
                  ElevatedButton(
                    onPressed: () async {
                      if (_nameController.text.trim().isNotEmpty &&
                          _quantityController.text.trim().isNotEmpty &&
                          _priceController.text.trim().isNotEmpty &&
                          _descriptionController.text.trim().isNotEmpty) {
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
                          _descriptionController.clear();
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
                    
                    child: const Center(
                      child:
                     Text('Add Item')),
                    
                  ),
                   
                   const SizedBox(width: 50,),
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
                            width: 75, // Adjust the width as needed
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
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
