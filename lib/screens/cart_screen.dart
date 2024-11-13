import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems; // List of cart items
  const CartScreen({super.key, required this.cartItems, required List cart});

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late List<Map<String, dynamic>> _cartItems; // Declare _cartItems here
  String? _selectedPaymentMethod;
  double _totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _cartItems = List.from(widget.cartItems); // Initialize _cartItems with the passed items
    _calculateTotal(); // Calculate the total amount
  }

  // Calculate the total amount in the cart
  void _calculateTotal() {
    double total = 0.0;
    for (var item in _cartItems) { // Use _cartItems here
      total += item['price'] * item['quantity'];
    }
    setState(() {
      _totalAmount = total;
    });
  }

  // Add or subtract quantity of the item
  void _updateItemQuantity(Map<String, dynamic> item, int quantityChange) {
    setState(() {
      if (item['quantity'] + quantityChange >= 0) {
        item['quantity'] += quantityChange; // Update quantity
        _calculateTotal(); // Recalculate total amount
      }
    });
  }

  // Remove item from cart
  void _removeItemFromCart(Map<String, dynamic> item) {
    setState(() {
      _cartItems.remove(item); // Remove from _cartItems
      _calculateTotal(); // Recalculate total amount
    });
  }

  // Checkout method to handle the cash payment and generate receipt
  Future<void> _checkout() async {
    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select a payment method")),
      );
      return;
    }

    if (_selectedPaymentMethod == "Cash") {
      bool isConfirmed = await _confirmCashPayment();

      if (isConfirmed) {
        await _processCashPayment();
        _generateReceipt(); // Generate receipt after processing payment
      }
    } else {
      // Process other payment methods here
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment successful with $_selectedPaymentMethod!")),
      );
      Navigator.pop(context); // Go back to the previous screen
    }
  }

  // Confirm the cash payment
  Future<bool> _confirmCashPayment() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Confirm Cash Payment"),
        content: Text("Total amount: \$${_totalAmount.toStringAsFixed(2)}. Proceed with cash payment?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text("Confirm"),
          ),
        ],
      ),
    ) ?? false;
  }

  // Process the cash payment by deducting from inventory and saving transaction
  Future<void> _processCashPayment() async {
    try {
      // Save transaction details to Firestore
      await FirebaseFirestore.instance.collection('transactions').add({
        'paymentMethod': 'Cash',
        'totalAmount': _totalAmount,
        'items': _cartItems.map((item) => {
          'name': item['name'],
          'quantity': item['quantity'],
          'price': item['price'],
        }).toList(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Update inventory quantities for each item in the cart
      for (var item in _cartItems) {
        final productRef = FirebaseFirestore.instance.collection('products').doc(item['id']);
        await productRef.update({
          'quantity': FieldValue.increment(-item['quantity']),
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Cash payment completed successfully!")),
      );

      // Clear the cart or navigate to a confirmation screen
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to process payment: $e")),
      );
    }
  }

  // Generate a PDF receipt
  Future<void> _generateReceipt() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Receipt", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 16),
              pw.Text("Date: ${DateTime.now()}"),
              pw.Text("Payment Method: $_selectedPaymentMethod"),
              pw.Divider(),
              pw.Text("Items:", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.ListView.builder(
                itemCount: _cartItems.length, // Use _cartItems here
                itemBuilder: (context, index) {
                  final item = _cartItems[index];
                  return pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("${item['name']}"),
                      pw.Text("x${item['quantity']}"),
                      pw.Text("\$${(item['price'] * item['quantity']).toStringAsFixed(2)}"),
                    ],
                  );
                },
              ),
              pw.Divider(),
              pw.Text("Total: \$${_totalAmount.toStringAsFixed(2)}", style: pw.TextStyle(fontSize: 18)),
            ],
          );
        },
      ),
    );

    // Display or print the receipt
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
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
            const Text("Items in Cart:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: _cartItems.length, // Use _cartItems here
                itemBuilder: (context, index) {
                  final item = _cartItems[index];
                  return ListTile(
                    title: Text(item['name']),
                    subtitle: Text("Price: \$${item['price']} x ${item['quantity']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () => _updateItemQuantity(item, -1), // Decrease quantity
                        ),
                        Text('${item['quantity']}'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => _updateItemQuantity(item, 1), // Increase quantity
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _removeItemFromCart(item), // Remove item
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Divider(),
            Text("Total Amount: \$$_totalAmount", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // Payment Method Selection
            const Text("Select Payment Method:", style: TextStyle(fontSize: 16)),
            RadioListTile<String>(
              title: const Text("Cash"),
              value: "Cash",
              groupValue: _selectedPaymentMethod,
              onChanged: (value) => setState(() => _selectedPaymentMethod = value),
            ),
            RadioListTile<String>(
              title: const Text("Credit Card"),
              value: "Credit Card",
              groupValue: _selectedPaymentMethod,
              onChanged: (value) => setState(() => _selectedPaymentMethod = value),
            ),
            RadioListTile<String>(
              title: const Text("Mobile Money"),
              value: "Mobile Money",
              groupValue: _selectedPaymentMethod,
              onChanged: (value) => setState(() => _selectedPaymentMethod = value),
            ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _checkout,
              child: const Text("Checkout"),
            ),
          ],
        ),
      ),
    );
  }
}