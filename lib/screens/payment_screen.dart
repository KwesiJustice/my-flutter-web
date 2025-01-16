import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pos/services/paypal_service.dart';

class PaymentScreen extends StatelessWidget {
  final PayPalService paypalService = PayPalService();

  PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController amountController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Pay with PayPal')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: amountController,
              decoration: const InputDecoration(labelText: 'Enter Amount'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                double amount = double.tryParse(amountController.text) ?? 0.0;
                if (amount > 0) {
                  var payment = await paypalService.createPayment(amount);
                  if (payment != null) {
                    // Extract the approval URL
                    String approvalUrl = payment["links"]
                        .firstWhere((link) => link["rel"] == "approval_url")["href"];
                    
                    // Open the approval URL in a web view or browser
                    if (kDebugMode) {
                      print("Payment Approval URL: $approvalUrl");
                    }
                  } else {
                    if (kDebugMode) {
                      print("Payment creation failed.");
                    }
                  }
                } else {
                  if (kDebugMode) {
                    print("Enter a valid amount.");
                  }
                }
              },
              child: const Text('Pay with PayPal'),
            ),
          ],
        ),
      ),
    );
  }
}