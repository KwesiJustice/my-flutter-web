import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CartScreen({super.key, required this.cartItems, required List cart});

  @override
  CartScreenState createState() => CartScreenState();
}

class CartScreenState extends State<CartScreen> {
  late List<Map<String, dynamic>> _cartItems;
  String? _selectedPaymentMethod;
  double _totalAmount = 0.0;
  double? amountReceived;
  double? balance;

  @override
  void initState() {
    super.initState();
    _cartItems = List.from(widget.cartItems);
    _calculateTotal();
  }

  void _updateItemQuantity(Map<String, dynamic> item, int quantityChange) {
    setState(() {
      if (item['quantity'] + quantityChange > 0) {
        item['quantity'] += quantityChange;
        _calculateTotal();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Quantity cannot be less than 1")),
        );
      }
    });
  }

  void _removeItemFromCart(Map<String, dynamic> item) {
    setState(() {
      _cartItems.remove(item);
      _calculateTotal();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${item['name']} removed from cart")),
    );
  }

  void _calculateTotal() {
    double total = 0.0;
    for (var item in _cartItems) {
      total += item['price'] * item['quantity'];
    }
    setState(() {
      _totalAmount = total;
    });
  }

Future<void> _checkout() async {
  if (_selectedPaymentMethod == null) {
    // Prompt user to select a payment method
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please select a payment method")),
    );
    return;
  }

  // Start the payment processing flow
  try {
    // If the payment method is cash, handle cash payment flow
    if (_selectedPaymentMethod == "Cash") {
      bool isConfirmed = await _handleCashPayment();
      if (isConfirmed) {
        // Process payment if confirmed
        await _processPayment("Cash");
        // Generate and print the receipt
        await _generateReceipt();
        // Clear the cart after payment
        _clearCart();
      }
    } else {
      // Process other payment methods (e.g., Credit, Mobile Money)
      await _processPayment(_selectedPaymentMethod!);
      // Generate and print the receipt
      await _generateReceipt();
      // Clear the cart after payment
      _clearCart();
    }
  } catch (e) {
    // Handle any errors that occur during the checkout process
    if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment processing failed: $e")),
    );
    }
  }
}

void _clearCart() {
  setState(() {
    _cartItems.clear();
  });
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Cart cleared after payment")),
  );
}



  Future<bool> _handleCashPayment() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            return StatefulBuilder(
              builder: (context, setState) {
                return AlertDialog(
                  title: const Text("Cash Payment"),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                          "Total amount to be paid: \$${_totalAmount.toStringAsFixed(2)}"),
                      const SizedBox(height: 16),
                      TextField(
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Enter amount received",
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setState(() {
                            amountReceived = double.tryParse(value);
                            balance = (amountReceived ?? 0) - _totalAmount;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      if (balance != null)
                        Text(
                          balance! >= 0
                              ? "Change to return: \$${balance!.toStringAsFixed(2)}"
                              : "Insufficient amount received.",
                          style: TextStyle(
                            color: balance! >= 0 ? Colors.green : Colors.red,
                          ),
                        ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (balance != null && balance! >= 0) {
                          Navigator.of(context).pop(true);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text("Amount received is insufficient")),
                          );
                        }
                      },
                      child: const Text("Confirm"),
                    ),
                  ],
                );
              },
            );
          },
        ) ??
        false;
  }

  Future<void> _processPayment(String paymentMethod) async {
    try {
      // Use a Firestore transaction to update inventory quantities atomically
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // Store the transaction record
        final transactionRef = FirebaseFirestore.instance.collection('transactions').doc();
        transaction.set(transactionRef, {
          'paymentMethod': paymentMethod,
          'totalAmount': _totalAmount,
          'amountReceived': amountReceived ?? 0.0,
          'balance': balance ?? 0.0,
          'items': _cartItems
              .map((item) => {
                    'name': item['name'],
                    'quantity': item['quantity'],
                    'price': item['price'],
                  })
              .toList(),
          'timestamp': FieldValue.serverTimestamp(),
        });

        // Update inventory for each item
        for (var item in _cartItems) {
          final productRef = FirebaseFirestore.instance.collection('products').doc(item['id']);
          final productSnapshot = await transaction.get(productRef);
          if (!productSnapshot.exists) {
            throw Exception('Product not found: ${item['name']}');
          }
          final currentQty = productSnapshot['quantity'] as int;
          final newQty = currentQty - (item['quantity'] as int);
          if (newQty < 0) {
            throw Exception('Insufficient stock for ${item['name']}');
          }
          transaction.update(productRef, {'quantity': newQty});
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("$paymentMethod payment completed successfully!")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to process payment: $e")),
        );
      }
    }
  }

  Future<void> _saveCartForLater() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String cartJson = json.encode(_cartItems);
  await prefs.setString('savedCart', cartJson);
  setState(() {
    _cartItems.clear();       // ✅ This clears the cart
    _calculateTotal();        // ✅ This updates the total to reflect the empty cart
  });
  if (mounted) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Cart saved for later and cleared")),
  );
  }
}


Future<void> _loadSavedCart() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? savedCart = prefs.getString('savedCart');
  if (savedCart != null) {
    List<Map<String, dynamic>> cart = List<Map<String, dynamic>>.from(
      json.decode(savedCart).map((item) => Map<String, dynamic>.from(item)),
    );
    setState(() {
      _cartItems = cart;
      _calculateTotal();
    });
    if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Saved cart loaded")),
    );
    }
  }
}

  Future<void> _generateReceipt() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Receipt",
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 16),
              pw.Text("Date: ${DateTime.now()}"),
              pw.Text("Payment Method: $_selectedPaymentMethod"),
              pw.Divider(),
              pw.Text("Items:",
                  style: pw.TextStyle(
                      fontSize: 18, fontWeight: pw.FontWeight.bold)),
              ..._cartItems.map((item) {
                return pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("${item['name']}"),
                    pw.Text("x${item['quantity']}"),
                    pw.Text(
                        "\$${(item['price'] * item['quantity']).toStringAsFixed(2)}"),
                  ],
                );
              }),
              pw.Divider(),
              pw.Text("Total: \$${_totalAmount.toStringAsFixed(2)}",
                  style: pw.TextStyle(
                      fontSize: 18, fontWeight: pw.FontWeight.bold)),
              if (_selectedPaymentMethod == "Cash") ...[
                pw.SizedBox(height: 8),
                pw.Text(
                    "Amount Received: \$${amountReceived?.toStringAsFixed(2) ?? '0.00'}"),
                pw.Text("Change: \$${balance?.toStringAsFixed(2) ?? '0.00'}"),
              ],
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save());
  }

TextEditingController searchController = TextEditingController();
List<Map<String, dynamic>> filteredItems = [];

void searchItems() {
  setState(() {
    filteredItems = _cartItems
        .where((item) => item['name']
            .toLowerCase()
            .contains(searchController.text.toLowerCase()))
        .toList();
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Cart")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Items in Cart:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: _cartItems.length,
                itemBuilder: (context, index) {
                  final item = _cartItems[index];
                  return ListTile(
                    title: Text(item['name']),
                    subtitle: Text(
                      "Price: \$${item['price']}  |  Qty: ${item['quantity']}\nDescription: ${item['description'] ?? ''}",
                      style: const TextStyle(height: 1.4),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: "Decrease Quantity",
                          icon: const Icon(Icons.remove, color: Colors.red),
                          onPressed: () => _updateItemQuantity(item, -1),
                        ),
                        Text(item['quantity'].toString(), style: const TextStyle(fontSize: 16)),
                        IconButton(
                          tooltip: "Increase Quantity",
                          icon: const Icon(Icons.add, color: Colors.green),
                          onPressed: () => _updateItemQuantity(item, 1),
                        ),
                        IconButton(
                          tooltip: "Remove Item",
                          icon: const Icon(Icons.delete, color: Colors.black),
                          onPressed: () => _removeItemFromCart(item),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            Text("Total Amount: \$$_totalAmount",
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Text("Select Payment Method:"),
            RadioListTile<String>(
              title: const Text("Cash"),
              value: "Cash",
              groupValue: _selectedPaymentMethod,
              onChanged: (value) =>
                  setState(() => _selectedPaymentMethod = value),
            ),
            RadioListTile<String>(
              title: const Text("Other"),
              value: "Other",
              groupValue: _selectedPaymentMethod,
              onChanged: (value) =>
                  setState(() => _selectedPaymentMethod = value),
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _checkout,
                    child: const Text("Proceed to Payment"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveCartForLater,
                    child: const Text("Save Cart for Later"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _loadSavedCart,
                    child: const Text("Load Saved Cart"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
