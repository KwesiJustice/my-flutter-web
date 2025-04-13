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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Display total amount
              Text(
                "Total Amount: \$${totalAmount.toStringAsFixed(2)}",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              
              // Cash received input
              TextField(
                controller: cashController,
                decoration: InputDecoration(
                  labelText: "Cash Received",
                  border: OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),

              // Proceed with cash button
              ElevatedButton(
                onPressed: () {
                  double cashReceived = double.tryParse(cashController.text) ?? 0.0;
                  if (cashReceived == 0.0) {
                    showMessage("Please enter a valid amount", Colors.red);
                    return;
                  }
                  if (cashReceived < totalAmount) {
                    showMessage("Insufficient cash received", Colors.red);
                    return;
                  }

                  // Calculate change and save transaction
                  change = cashReceived - totalAmount;
                  saveTransaction("Cash", totalAmount, change);
                  showMessage("Change: \$${change.toStringAsFixed(2)}", Colors.green);
                },
                child: const Text("Proceed with Cash"),
              ),
              const SizedBox(height: 20),

              // Proceed with PayPal button
              ElevatedButton(
                onPressed: () async {
                  try {
                    String paypalUrl = await payPalService.createOrder(totalAmount);

                    // Ensure the widget is still mounted before using context
                    if (!mounted) return;
                    
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaypalPaymentScreen(paymentUrl: paypalUrl),
                      ),
                    );
                  } catch (e) {
                    // Ensure the widget is still mounted before using context
                    if (!mounted) return;
                    showMessage("Error: $e", Colors.red);
                  }
                },
                child: const Text("Proceed with PayPal"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Function to show messages to the user
  void showMessage(String message, Color color) {
    // Ensure the widget is still mounted before accessing the context
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  // Save transaction to Firestore
  void saveTransaction(String paymentMethod, double amount, double change) {
    FirebaseFirestore.instance.collection('transactions').add({
      'paymentMethod': paymentMethod,
      'amount': amount,
      'change': change,
      'date': DateTime.now(),
    });
  }
}