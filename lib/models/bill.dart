   /*

import 'package:pos/models/payment_status.dart';

class Bill {
  final String billId;
  final String billName;
  final String billDescription;
  final double amount;
  final DateTime dueDate;
  PaymentStatus paymentStatus; // e.g., "Pending", "Paid"

  Bill({
    required this.billId,
    required this.billName,
    required this.billDescription,
    required this.amount,
    required this.dueDate,
    required this.paymentStatus,
  });

  // To-Do: Implement a method to mark a bill as paid or pending
  void updatePaymentStatus(PaymentStatus newStatus) {
    paymentStatus = newStatus;
  }

  // Method to create a bill from a Map (useful for data from Firestore)
  factory Bill.fromMap(Map<String, dynamic> data) {
    return Bill(
      billId: data['billId'],
      billName: data['billName'],
      billDescription: data['billDescription'],
      amount: data['amount'].toDouble(),
      dueDate: DateTime.parse(data['dueDate']),
      paymentStatus: data['paymentStatus'],
    );
  }

  // Method to convert Bill to a Map (useful for Firestore)
  Map<String, dynamic> toMap() {
    return {
      'billId': billId,
      'billName': billName,
      'billDescription': billDescription,
      'amount': amount,
      'dueDate': dueDate.toIso8601String(),
      'paymentStatus': paymentStatus,
    };
  }
} */