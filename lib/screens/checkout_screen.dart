import 'package:flutter/material.dart';
import 'package:pos/screens/paypal_payment_screen.dart';
import 'package:pos/services/paypal_service_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  CheckoutScreenState createState() => CheckoutScreenState();
}

class CheckoutScreenState extends State<CheckoutScreen> {
  final PayPalService payPalService = PayPalService();
  final TextEditingController cashController = TextEditingController();
  double totalAmount = 100.0; // Example total amount
  double change = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Checkout")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Total Amount: \$${totalAmount.toStringAsFixed(2)}"),
            TextField(
              controller: cashController,
              decoration: InputDecoration(labelText: "Cash Received"),
              keyboardType: TextInputType.number,
            ),
            ElevatedButton(
              onPressed: () {
                double cashReceived = double.tryParse(cashController.text) ?? 0.0;
                if (cashReceived == 0.0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please enter a valid amount")),
                  );
                  return;
                }
                if (cashReceived < totalAmount) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Insufficient cash received")),
                  );
                  return;
                }

                change = cashReceived - totalAmount;
                saveTransaction("Cash", totalAmount, change);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Change: \$${change.toStringAsFixed(2)}")),
                );
              },
              child: const Text("Proceed with Cash"),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  String paypalUrl = await payPalService.createOrder(totalAmount);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PaypalPaymentScreen(paymentUrl: paypalUrl),
                    ),
                  );
                } catch (e) {
                  if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: $e")),
                  );
                }
                }
              },
              child: const Text("Proceed with PayPal"),
            ),
          ],
        ),
      ),
    );
  }

  void saveTransaction(String paymentMethod, double amount, double change) {
    FirebaseFirestore.instance.collection('transactions').add({
      'paymentMethod': paymentMethod,
      'amount': amount,
      'change': change,
      'date': DateTime.now(),
    });
  }
}
