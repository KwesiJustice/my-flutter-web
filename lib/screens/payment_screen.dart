import 'package:flutter/material.dart';
import 'package:pos/models/payment_model.dart';
import 'package:provider/provider.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
      ),
      body: Consumer<PaymentModel>(
        builder: (context, payment, child) {
          return Form(
            child: Column(
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Payment Method'),
                  initialValue: payment.paymentMethod,
                  onChanged: (value) {
                    payment.setPaymentMethod(value);
                  },
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Card Number'),
                  initialValue: payment.cardNumber,
                  onChanged: (value) {
                    payment.setCardNumber(value);
                  },
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Expiration Date'),
                  initialValue: payment.expirationDate,
                  onChanged: (value) {
                    payment.setExpirationDate(value);
                  },
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'CVV'),
                  initialValue: payment.cvv,
                  onChanged: (value) {
                    payment.setCvv(value);
                  },
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Amount'),
                  initialValue: payment.amount.toString(),
                  onChanged: (value) {
                    payment.setAmount(double.parse(value));
                  },
                ),
                ElevatedButton(
                  onPressed: () async {
                    await payment.processPayment();
                    // Navigate to payment success screen
                  },
                  child: const Text('Pay'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}