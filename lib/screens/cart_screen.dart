import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_paypal_checkout/flutter_paypal_checkout.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:pos/screens/paypal_payment_screen.dart';
import 'package:printing/printing.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CartScreen({super.key, required this.cartItems, required List cart});

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late List<Map<String, dynamic>> _cartItems;
  String? _selectedPaymentMethod;
  double _totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _cartItems = List.from(widget.cartItems);
    _calculateTotal();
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

  void _updateItemQuantity(Map<String, dynamic> item, int quantityChange) {
    setState(() {
      if (item['quantity'] + quantityChange >= 0) {
        item['quantity'] += quantityChange;
        _calculateTotal();
      }
    });
  }

  void _removeItemFromCart(Map<String, dynamic> item) {
    setState(() {
      _cartItems.remove(item);
      _calculateTotal();
    });
  }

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
        await _processPayment("Cash");
        _generateReceipt();
      }
    } else if (_selectedPaymentMethod == "PayPal") {
      _processPayPalPayment();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Payment successful with $_selectedPaymentMethod!")),
      );
      Navigator.pop(context);
    }
  }

  Future<bool> _confirmCashPayment() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Confirm Cash Payment"),
            content: Text(
                "Total amount: \$${_totalAmount.toStringAsFixed(2)}. Proceed with cash payment?"),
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
        ) ??
        false;
  }

  Future<void> _processPayment(String paymentMethod) async {
    try {
      await FirebaseFirestore.instance.collection('transactions').add({
        'paymentMethod': paymentMethod,
        'totalAmount': _totalAmount,
        'items': _cartItems
            .map((item) => {
                  'name': item['name'],
                  'quantity': item['quantity'],
                  'price': item['price'],
                })
            .toList(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      for (var item in _cartItems) {
        final productRef =
            FirebaseFirestore.instance.collection('products').doc(item['id']);
        await productRef.update({
          'quantity': FieldValue.increment(-item['quantity']),
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("$paymentMethod payment completed successfully!")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to process payment: $e")),
      );
    }
  }

  void _processPayPalPayment() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaypalPaymentScreen(
          paymentUrl:
              "https://www.sandbox.paypal.com/cgi-bin/webscr?cmd=_xclick&business=your-paypal-email&amount=$_totalAmount&currency_code=USD&item_name=Payment for items in cart",
        ),
      ),
    );

    if (result != null) {
      if (kDebugMode) {
        print("PayPal Result: $result");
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
              pw.ListView.builder(
                itemCount: _cartItems.length,
                itemBuilder: (context, index) {
                  final item = _cartItems[index];
                  return pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("${item['name']}"),
                      pw.Text("x${item['quantity']}"),
                      pw.Text(
                          "\$${(item['price'] * item['quantity']).toStringAsFixed(2)}"),
                    ],
                  );
                },
              ),
              pw.Divider(),
              pw.Text("Total: \$${_totalAmount.toStringAsFixed(2)}",
                  style: pw.TextStyle(fontSize: 18)),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save());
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
                    subtitle:
                        Text("Price: \$${item['price']} x ${item['quantity']}"),
                    trailing: Text(
                        "\$${(item['price'] * item['quantity']).toStringAsFixed(2)}"),
                  );
                },
              ),
            ),
            Divider(),
            Text("Total Amount: \$$_totalAmount",
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Text("Select Payment Method:"),
            RadioListTile<String>(
                title: Text("Cash"),
                value: "Cash",
                groupValue: _selectedPaymentMethod,
                onChanged: (value) =>
                    setState(() => _selectedPaymentMethod = value)),
            RadioListTile<String>(
                title: Text("PayPal"),
                value: "PayPal",
                groupValue: _selectedPaymentMethod,
                onChanged: (value) =>
                    setState(() => _selectedPaymentMethod = value)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _checkout,
              child: Text("Proceed to Payment"),
            ),
          ],
        ),
      ),
    );
  }
}
