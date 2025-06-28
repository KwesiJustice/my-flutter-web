/*

import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:pos/models/bill.dart';
import 'package:pos/models/payment_status.dart';

class PaymentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> processPayment(Bill bill) async {
    try {
      // Simulate payment processing (replace with actual payment gateway API call)
      await Future.delayed(const Duration(seconds: 2));

      // Update bill payment status to 'paid'
      bill.updatePaymentStatus(PaymentStatus.paid);

      // Update bill in Firestore
      await _firestore.collection('bills').doc(bill.billId).update({
        'paymentStatus': bill.paymentStatus.index,
      });
    } catch (e) {
      // Handle payment processing error
      // ignore: avoid_print
      print("Error processing payment: ${e.toString()}");
    }
  }
} */