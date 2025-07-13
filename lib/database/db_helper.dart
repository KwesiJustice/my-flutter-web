import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

/// Exception thrown when a database operation fails.
class DatabaseException implements Exception {
  DatabaseException(this.message);
  final String message;
  @override
  String toString() => 'DatabaseException: $message';
}

/// Transaction model class to structure transaction details
@immutable
class Transaction {

  const Transaction({
    required this.transactionId,
    required this.paymentMethod,
    required this.amount,
    required this.timestamp,
    required this.products,
  });

  /// Creates a transaction from a Firestore map.
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      transactionId: map['transactionId'] as String,
      paymentMethod: map['paymentMethod'] as String,
      amount: (map['amount'] as num).toDouble(),
      timestamp: (map['timestamp'] is Timestamp)
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.parse(map['timestamp'].toString()),
      products: List<Map<String, dynamic>>.from(
        (map['products'] as List).map((e) => Map<String, dynamic>.from(e)),
      ),
    );
  }
  final String transactionId;
  final String paymentMethod;
  final double amount;
  final DateTime timestamp;
  final List<Map<String, dynamic>> products;

  /// Returns a copy of this transaction with the given fields replaced.
  Transaction copyWith({
    String? transactionId,
    String? paymentMethod,
    double? amount,
    DateTime? timestamp,
    List<Map<String, dynamic>>? products,
  }) {
    return Transaction(
      transactionId: transactionId ?? this.transactionId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      amount: amount ?? this.amount,
      timestamp: timestamp ?? this.timestamp,
      products: products ?? this.products,
    );
  }

  /// Converts the transaction to a map for Firestore.
  Map<String, dynamic> toMap() {
    return {
      'transactionId': transactionId,
      'paymentMethod': paymentMethod,
      'amount': amount,
      'timestamp': Timestamp.fromDate(timestamp),
      'products': products,
    };
  }

  /// Validates the transaction fields.
  static bool validate(Transaction t) {
    return t.transactionId.isNotEmpty &&
        t.paymentMethod.isNotEmpty &&
        t.amount >= 0 &&
        t.products.isNotEmpty;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Transaction &&
          runtimeType == other.runtimeType &&
          transactionId == other.transactionId &&
          paymentMethod == other.paymentMethod &&
          amount == other.amount &&
          timestamp == other.timestamp &&
          const DeepCollectionEquality().equals(products, other.products);

  @override
  int get hashCode => Object.hash(
        transactionId,
        paymentMethod,
        amount,
        timestamp,
        const DeepCollectionEquality().hash(products),
      );

  @override
  String toString() =>
      'Transaction(transactionId: $transactionId, paymentMethod: $paymentMethod, amount: $amount, timestamp: $timestamp, products: $products)';
}

/// Service class for Firestore database operations.
class DatabaseService {
  DatabaseService({required this.uid});
  final String uid;

  // Firestore collection references
  final CollectionReference pranaCollection =
      FirebaseFirestore.instance.collection('Prana');
  final CollectionReference transactionsCollection =
      FirebaseFirestore.instance.collection('transactions');

  /// Update product data (only updates specific fields)
  Future<void> updateProductData(String name, int price, int quantity) async {
    try {
      await pranaCollection.doc(uid).update({
        'name': name,
        'price': price,
        'quantity': quantity,
      });
      if (kDebugMode) {
        print('Product updated successfully.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating product: $e');
      }
      throw DatabaseException('Failed to update product: $e');
    }
  }

  /// Add a new product
  Future<void> addProduct(Map<String, dynamic> productData) async {
    try {
      await pranaCollection.add(productData);
      if (kDebugMode) {
        print('Product added successfully.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error adding product: $e');
      }
      rethrow;
    }
  }

  /// Delete a product by document ID
  Future<void> deleteProduct(String docId) async {
    try {
      await pranaCollection.doc(docId).delete();
      if (kDebugMode) {
        print('Product deleted successfully.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting product: $e');
      }
      rethrow;
    }
  }

  /// Get all products
  Future<List<Map<String, dynamic>>> getAllProducts() async {
    try {
      final snapshot = await pranaCollection.get();
      return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching products: $e');
      }
      rethrow;
    }
  }

  /// Batch update products
  Future<void> batchUpdateProducts(List<Map<String, dynamic>> products) async {
    final batch = FirebaseFirestore.instance.batch();
    try {
      for (var product in products) {
        if (!product.containsKey('id')) continue;
        final docRef = pranaCollection.doc(product['id']);
        batch.update(docRef, product);
      }
      await batch.commit();
      if (kDebugMode) {
        print('Batch update successful.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error in batch update: $e');
      }
      rethrow;
    }
  }

  /// Store transaction details in Firestore
  Future<void> storeTransaction(Transaction transaction) async {
    if (!Transaction.validate(transaction)) {
      throw DatabaseException('Invalid transaction data.');
    }
    try {
      await transactionsCollection
          .doc(transaction.transactionId)
          .set(transaction.toMap());
      if (kDebugMode) {
        print('Transaction stored successfully.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error storing transaction: $e');
      }
      throw DatabaseException('Failed to store transaction: $e');
    }
  }

  /// Fetch a transaction by ID
  Future<Transaction?> fetchTransaction(String transactionId) async {
    try {
      final doc = await transactionsCollection.doc(transactionId).get();
      if (doc.exists) {
        return Transaction.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching transaction: $e');
      }
      throw DatabaseException('Failed to fetch transaction: $e');
    }
  }

  /// Fetch all transactions (optionally limit or filter)
  Future<List<Transaction>> fetchAllTransactions({int? limit}) async {
    try {
      final QuerySnapshot snapshot = limit != null
          ? await transactionsCollection.limit(limit).get()
          : await transactionsCollection.get();
      return snapshot.docs
          .map((doc) => Transaction.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching all transactions: $e');
      }
      throw DatabaseException('Failed to fetch all transactions: $e');
    }
  }

  /// Update a transaction by ID
  Future<void> updateTransaction(String transactionId, Map<String, dynamic> data) async {
    try {
      await transactionsCollection.doc(transactionId).update(data);
      if (kDebugMode) {
        print('Transaction updated successfully.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating transaction: $e');
      }
      throw DatabaseException('Failed to update transaction: $e');
    }
  }

  /// Delete a transaction by ID
  Future<void> deleteTransaction(String transactionId) async {
    try {
      await transactionsCollection.doc(transactionId).delete();
      if (kDebugMode) {
        print('Transaction deleted successfully.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting transaction: $e');
      }
      throw DatabaseException('Failed to delete transaction: $e');
    }
  }

  /// Batch insert transactions
  Future<void> batchInsertTransactions(List<Transaction> transactions) async {
    final WriteBatch batch = FirebaseFirestore.instance.batch();
    for (final t in transactions) {
      if (!Transaction.validate(t)) {
        throw DatabaseException('Invalid transaction in batch.');
      }
      final docRef = transactionsCollection.doc(t.transactionId);
      batch.set(docRef, t.toMap());
    }
    try {
      await batch.commit();
      if (kDebugMode) {
        print('Batch insert successful.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error in batch insert: $e');
      }
      throw DatabaseException('Failed batch insert: $e');
    }
  }

  /// Batch delete transactions by IDs
  Future<void> batchDeleteTransactions(List<String> transactionIds) async {
    final WriteBatch batch = FirebaseFirestore.instance.batch();
    for (final id in transactionIds) {
      final docRef = transactionsCollection.doc(id);
      batch.delete(docRef);
    }
    try {
      await batch.commit();
      if (kDebugMode) {
        print('Batch delete successful.');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error in batch delete: $e');
      }
      throw DatabaseException('Failed batch delete: $e');
    }
  }
}
