import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pos/models/inventory_model.dart';

class InventoryController extends ChangeNotifier {

  InventoryController() {
    fetchItems();
  }
  List<InventoryItem> items = [];
  bool loading = false;

  /// Fetches inventory items from Firestore and updates the local list.
  Future<void> fetchItems() async {
    loading = true;
    notifyListeners();
    try {
      final result = await FirebaseFirestore.instance.collection('inventory').get();
      items = result.docs.map((doc) {
        final data = doc.data();
        return InventoryItem(
          id: data['id'],
          name: data['name'],
          price: (data['price'] as num).toDouble(),
          quantity: data['quantity'],
          uniqueCode: data['uniqueCode'],
        );
      }).toList();
      notifyListeners();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Adds a new inventory item to Firestore, including its unique code.
  /// NOTE: Always show user feedback in the UI after calling this method.
  Future<void> addItem(InventoryItem item) async {
    await FirebaseFirestore.instance.collection('inventory').add({
      'id': item.id,
      'name': item.name,
      'price': item.price,
      'quantity': item.quantity,
      'uniqueCode': item.uniqueCode,
    });
    await fetchItems();
  }

  /// Updates an existing inventory item in Firestore.
  /// NOTE: Always show user feedback in the UI after calling this method.
  Future<void> updateItem(String docId, InventoryItem item) async {
    await FirebaseFirestore.instance.collection('inventory').doc(docId).update({
      'id': item.id,
      'name': item.name,
      'price': item.price,
      'quantity': item.quantity,
      'uniqueCode': item.uniqueCode,
    });
    await fetchItems();
  }

  /// Deletes an inventory item from Firestore.
  /// NOTE: Always show user feedback in the UI after calling this method.
  Future<void> deleteItem(String docId) async {
    await FirebaseFirestore.instance.collection('inventory').doc(docId).delete();
    await fetchItems();
  }
}


