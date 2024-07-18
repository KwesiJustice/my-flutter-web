 /*
import 'package:flutter/material.dart';
import 'package:pos/models/bill.dart';
import 'package:pos/models/payment_service.dart';

class PaymentScreen extends StatefulWidget {
  final Bill bill;

  const PaymentScreen({super.key, required this.bill});

  @override
  // ignore: library_private_types_in_public_api
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final PaymentService _paymentService = PaymentService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Screen'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'Bill: ${widget.bill.billName}',
              style: const TextStyle(fontSize: 24),
            ),
            Text(
              'Amount: ${widget.bill.amount}',
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await _paymentService.processPayment(widget.bill);
                // Navigate to success screen or display payment status
              },
              child: const Text('Make Payment'),
            ),
          ],
        ),
      ),
    );
  }
}*/