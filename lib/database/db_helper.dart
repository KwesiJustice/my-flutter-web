import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

// Transaction model class to structure transaction details
class Transaction {
  final String transactionId;
  final String paymentMethod;
  final double amount;
  final DateTime timestamp;
  final List<Map<String, dynamic>> products;

  Transaction({
    required this.transactionId,
    required this.paymentMethod,
    required this.amount,
    required this.timestamp,
    required this.products,
  });

  Map<String, dynamic> toMap() {
    return {
      'transactionId': transactionId,
      'paymentMethod': paymentMethod,
      'amount': amount,
      'timestamp': timestamp,
      'products': products,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      transactionId: map['transactionId'],
      paymentMethod: map['paymentMethod'],
      amount: map['amount'],
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      products: List<Map<String, dynamic>>.from(map['products']),
    );
  }
}

class DatabaseService {
  final String uid;
  DatabaseService({required this.uid});

  // Firestore collection references
  final CollectionReference pranaCollection =
      FirebaseFirestore.instance.collection('Prana');
  final CollectionReference transactionsCollection =
      FirebaseFirestore.instance.collection('transactions');

  // Update product data (only updates specific fields)
  Future updateProductData(String name, int price, int quantity) async {
    try {
      await pranaCollection.doc(uid).update({
        'name': name,
        'price': price,
        'quantity': quantity,
      });
      if (kDebugMode) {
        print("Product updated successfully.");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error updating product: $e");
      }
    }
  }

  // Store transaction details in Firestore
  Future<void> storeTransaction(Transaction transaction) async {
    try {
      // Storing transaction data to Firestore with a unique transaction ID
      await transactionsCollection
          .doc(transaction.transactionId)
          .set(transaction.toMap());
      if (kDebugMode) {
        print("Transaction stored successfully.");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error storing transaction: $e");
      }
    }
  }
}
